#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# The public signup: start_account (form) -> account_notification (check your email) ->
# account_confirmation (the link in the email) -> signup_complete.
#
# Security details follow nwWeb's AccountController:
#   - rate limits per IP and per email address on the form that sends the email
#   - an address that already has an account looks like a new signup (same page, same time),
#     so the form cannot be used to find out which addresses have accounts
#   - every reason a confirmation link is refused gets the same message
#
class SignupController < ApplicationController

  include AccountEmailSupport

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

  LINK_WRAP_TEXT = "If the link you clicked in your email is interrupted by a hard line wrap, you may need to copy the pieces to create a link all in one line."

  # The reasons a confirmation link is refused (no such account, wrong code, locked out, expired,
  # already confirmed) all get this one message, so the page cannot be used to find out which emails
  # have accounts. The model records the actual reason in the log.
  #
  LINK_NOT_VALID = "This confirmation link is not valid, or it has expired. #{LINK_WRAP_TEXT} You can start the signup again."

  layout :set_layout
  before_action :initialize_page

  rate_limit to: SIGNUP_IP_LIMIT, within: SIGNUP_IP_MINUTES.minutes, only: :start_account,
    if: -> { request.post? }, name: 'signup-ip',
    with: -> { rate_limited_response }

  rate_limit to: SIGNUP_ADDRESS_LIMIT, within: SIGNUP_ADDRESS_MINUTES.minutes, only: :start_account,
    if: -> { request.post? && params[:new_acct_email].present? }, name: 'signup-address',
    by: -> { PrivilegedUser.normalize_email(params[:new_acct_email]).to_s },
    with: -> { rate_limited_response }


  def initialize
    @signup_has_error = false
    @signup_error_msg = ""
    @signup_valid = true
    super
  end


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  # Use this to submit form data with an email address and the two passsword fields.
  # Requires form fields `new_acct_email`, `pswd1`, `pswd2`, `terms_accepted`
  #
  def start_account

    @current_page.header = 'hdr_home'

    #------------------------------------------------------
    # Handle Submit
    #

    if request.post? && button_clicked?('btnStartSignup')
      create_new_account
    end
  end



  def account_notification
    # Just renders the view.
    # This just needs to convey that an email for confirmation has been sent.
    @current_page.header = 'hdr_home'
  end



  # This method should be invoked through a GET URL from an email message to confirm that the
  # person has access to the email address being used for the account.
  #
  # Requires params `acct` (the email address), `code` (the confirmation code)
  #
  def account_confirmation

    @current_page.header = 'hdr_home'

    if params[:acct].blank? || params[:code].blank?
      set_error_msg("The confirmation link has incomplete information. #{LINK_WRAP_TEXT}")
      # Falls through to redisplay the view, but with an error message.
      return
    end

    @account = PrivilegedUser.find_by(:login_email => PrivilegedUser.normalize_email(params[:acct]))

    # signup_code_accepted? checks the lockout first, then pending/expired, then the code, and counts
    # a wrong code toward the lockout.
    #
    if !@account || !@account.signup_code_accepted?(params[:code])
      set_error_msg(LINK_NOT_VALID)
      # Falls through to redisplay the view, but with an error message.
      return
    end

    if !@account.valid?
      compile_error_msgs(@account)
      return
    end

    if @account.complete_signup
      clear_error_msgs
      redirect_to(signup_complete_path)
      return
    end

    compile_error_msgs(@account)
  end



  def signup_complete
    # Just renders the view.
  end


  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


  def create_new_account

    account_settings = {}
    account_settings.store(:login_email, params[:new_acct_email])
    account_settings.store(:pswd1, params[:pswd1])
    account_settings.store(:pswd2, params[:pswd2])
    account_settings.store(:user_type, SIGNUP_USER_TYPE)
    account_settings.store(:terms_accepted, params[:terms_accepted] || 0)

    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    @account = PrivilegedUser.begin_signup(account_settings)

    # Don't call valid?/invalid? here. Running validation again brings back the "email taken" error
    # that begin_signup hides.
    #
    if @account.errors.any?
      # Falls through to redisplay the view, but with the error messages.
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
        render :account_notification
        return
      end

      if @account.persisted?
        @account.create_default_privileges # (the gem already created the profile)

        #
        # Send Confirmation Request Email
        #

        @signup_email = @account.login_email
        @signup_ack_code = @account.signup_ack_code_for_email # the plain code; only its digest is stored

        if ALLOW_MAILERS
          begin
            AccountMailer.with(
              signup_email: @signup_email,
              signup_ack_code: @signup_ack_code,
              site_domain: email_site_domain
            ).confirm_account.deliver_now
          rescue StandardError => e
            # The account stays unconfirmed, so signing up again with the same address replaces it.
            log_mail_failure(e)
            @account.errors.add(:login_email, MAIL_NOT_SENT)
            return # falls through to redisplay the view, but with the error message.
          end
        end

        render :account_notification
      end
    end
  end



  # What a visitor sees when a signup limit above is exceeded. It is the same whichever limit was
  # hit, and it does not say whether the email address has an account.
  #
  def rate_limited_response

    $global_log.basic("rate limited : #{action_name} from #{request.remote_ip}")

    @current_page.header = 'hdr_home'
    render :rate_limited, :status => :too_many_requests
  end



  def set_error_msg(msg)
    @signup_has_error = true
    @signup_error_msg = msg
    flash.now[:signup_has_error] = @signup_has_error
    flash.now[:signup_error_msg] = @signup_error_msg
  end



  def compile_error_msgs(account)
    $global_log.basic("compiling error msgs : #{account.errors.full_messages.join(', ')}")
    set_error_msg(account.errors.map(&:message).join(" "))
  end



  def clear_error_msgs
    flash[:signup_has_error] = false
    flash[:signup_error_msg] = ""
  end



  def set_layout

    if self.action_name == 'something_unique'
      return 'layout_name'
    end

    return 'demo'
  end

end
