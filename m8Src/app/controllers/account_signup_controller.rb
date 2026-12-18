#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# The public signup, at /acct/signup.
#
#   start (GET)      shows the signup form
#   submit (POST)    saves an unconfirmed account and sends the confirmation email ("check your email")
#   verify (GET)     the link in the email: checks it, and shows a "Confirm my account" button
#   confirm (POST)   that button: checks the link again, and completes the signup
#   complete (GET)   the signup is confirmed
#
# Security details:
#   - rate limits per IP and per email address on the form that sends the email
#   - an address that already has an account looks like a new signup (same page, same time),
#     so the form cannot be used to find out which addresses have accounts
#   - the Terms of Use box is checked before anything is looked up or saved
#   - every reason a confirmation link is refused gets the same message
#   - opening the email link changes nothing (email security scanners open links before the person
#     does); only the POST of its button completes the signup
#
class AccountSignupController < ApplicationController

  include AccountSupport

  # Limits on the signup form, which causes a confirmation email to be sent. One is per IP address.
  # The other is per email address, so one person's inbox can not be flooded from many IP addresses.
  # (The address limit allows a few tries because a signup can be retried after password rule errors.)
  #
  SIGNUP_IP_LIMIT = 5
  SIGNUP_IP_MINUTES = 3
  SIGNUP_ADDRESS_LIMIT = 3
  SIGNUP_ADDRESS_MINUTES = 10

  # A signup request takes at least this many seconds (an existing address sends nothing; a new one
  # sends the email).
  #
  MIN_SIGNUP_SECONDS = 2

  # The account type given to a public signup. It must be defined in config/initializers/application.rb.
  #
  SIGNUP_USER_TYPE = 'Customer'

  # The reasons a confirmation link is refused (no such account, wrong code, locked out, expired,
  # already confirmed) all get this one message, so the page cannot be used to find out which emails
  # have accounts. The model records the actual reason in the log.
  #
  SIGNUP_LINK_NOT_VALID = "This confirmation link is not valid, or it has expired. If the link in your email is interrupted by a line wrap, copy it to get it all on one line. You can start the signup again."
  SIGNUP_LINK_INCOMPLETE = "The confirmation link has incomplete information. If the link in your email is interrupted by a line wrap, copy it to get it all on one line."

  # Shown on the signup form when the Terms of Use box was not checked.
  #
  TERMS_NOT_ACCEPTED = "Please read the Terms of Use, and check this box."

  layout :set_layout
  before_action :prep_account_page

  rate_limit to: SIGNUP_IP_LIMIT, within: SIGNUP_IP_MINUTES.minutes, only: :submit,
    name: 'signup-ip', with: -> { rate_limited_response }

  rate_limit to: SIGNUP_ADDRESS_LIMIT, within: SIGNUP_ADDRESS_MINUTES.minutes, only: :submit,
    if: -> { params[:new_acct_email].present? }, name: 'signup-address',
    by: -> { PrivilegedUser.normalize_email(params[:new_acct_email]).to_s },
    with: -> { rate_limited_response }


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  # GET /acct/signup
  #
  def start

    # Someone already logged in has no use for the signup form.
    if @current_user.login_is_valid?
      redirect_to home_path
      return
    end
  end



  # POST /acct/signup
  # Requires form fields `new_acct_email`, `pswd1`, `pswd2`, `terms_accepted`
  #
  # Shows the form again with its messages, or the "check your email" page.
  #
  def submit

    # The Terms of Use must be accepted before anything is looked up or saved. The other fields
    # are checked once the box is checked.
    #
    if params[:terms_accepted] != '1'
      @account = PrivilegedUser.new
      @account.errors.add(:terms_accepted, TERMS_NOT_ACCEPTED)
      render :start
      return
    end

    account_settings = {}
    account_settings.store(:login_email, params[:new_acct_email])
    account_settings.store(:pswd1, params[:pswd1])
    account_settings.store(:pswd2, params[:pswd2])
    account_settings.store(:user_type, SIGNUP_USER_TYPE)
    account_settings.store(:terms_accepted, '1')

    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    @account = PrivilegedUser.begin_signup(account_settings)

    # Don't call valid?/invalid? here. Running validation again brings back the "email taken" error
    # that begin_signup hides.
    #
    if @account.errors.any?
      render :start
      return
    end

    # From here, a new account sends an email and an existing one does not. Both take the same time.
    #
    with_minimum_response_time(started_at, MIN_SIGNUP_SECONDS) do

      # The email address already has an account. This looks exactly like a successful signup, so the
      # form cannot be used to find out which email addresses have accounts. Nothing is created or sent.
      #
      if @account.signup_email_taken?
        @signup_email = @account.login_email
        render :email_sent
        return
      end

      @account.create_default_privileges # (the gem already created the profile)

      @signup_email = @account.login_email
      @signup_ack_code = @account.signup_ack_code_for_email # the plain code; only its digest is stored

      if !send_confirmation_email
        # The account stays unconfirmed, so signing up again with the same address replaces it.
        @account.errors.add(:login_email, MAIL_NOT_SENT)
        render :start
        return
      end

      render :email_sent
    end
  end



  # GET /acct/signup/confirm (the link in the email)
  # Requires params `acct` (the email address), `code` (the confirmation code)
  #
  # Opening the link changes nothing. It shows the "Confirm my account" button, or the error.
  #
  def verify

    signup_link_accepted?
  end



  # POST /acct/signup/confirm (the "Confirm my account" button)
  # Requires params `acct`, `code`, carried by the form from the link
  #
  def confirm

    if !signup_link_accepted?
      render :verify
      return
    end

    if @account.complete_signup
      redirect_to acct_signup_complete_path
      return
    end

    show_signup_link_error(@account.errors.map(&:message).join(" "))
    render :verify
  end



  # GET /acct/signup/complete
  #
  def complete
    # Just renders the view.
  end


  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


  # Checks the link's email address and code, for both verify and confirm. Sets `@account`, or
  # sets `@signup_has_error` and `@signup_error_msg` and returns false.
  #
  def signup_link_accepted?

    @signup_has_error = false
    @signup_error_msg = ""

    if params[:acct].blank? || params[:code].blank?
      show_signup_link_error(SIGNUP_LINK_INCOMPLETE)
      return false
    end

    @account = PrivilegedUser.find_by(:login_email => PrivilegedUser.normalize_email(params[:acct]))

    if !@account
      show_signup_link_error(SIGNUP_LINK_NOT_VALID)
      return false
    end

    # signup_code_accepted? checks the lockout first, then pending/expired, then the code, and counts
    # a wrong code toward the lockout. The reasons a link is refused are the same message for everyone,
    # so the page cannot be used to find out which emails have accounts.
    #
    if !@account.signup_code_accepted?(params[:code])
      $global_log.basic("signup link refused : #{@account.errors.full_messages.join(', ')}")
      show_signup_link_error(SIGNUP_LINK_NOT_VALID)
      return false
    end

    if !@account.valid?
      show_signup_link_error(@account.errors.map(&:message).join(" "))
      return false
    end

    return true
  end



  def show_signup_link_error(message)

    @signup_has_error = true
    @signup_error_msg = message
  end



  # Sends the confirmation email. Returns false if it could not be sent (the reason is logged).
  #
  def send_confirmation_email

    if !ALLOW_MAILERS
      return true
    end

    begin
      AccountMailer.with(
        signup_email: @signup_email,
        signup_ack_code: @signup_ack_code,
        site_domain: email_site_domain
      ).confirm_account.deliver_now
    rescue StandardError => e
      log_mail_failure(e)
      return false
    end

    return true
  end



  def prep_account_page

    @current_page.title = 'Account Signup'
    @current_page.header = 'hdr_main_menu'
    @current_page.footer = 'ftr_default'
  end



  def rate_limited_back_path
    return acct_signup_path
  end



  def rate_limited_back_label
    return 'Back to signup'
  end



  def set_layout

    if self.action_name == 'something_unique' # example of how to make exceptions
      return 'layout_name'
    end

    return 'demo'
  end

end
