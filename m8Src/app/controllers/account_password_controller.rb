#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# "Forgot my password", at /acct/password.
#
#   forgot (GET)     shows the form for the account's email address
#   submit (POST)    starts the reset and sends an email with a link ("check your email")
#   choose (GET)     the link in the email: checks it, and shows the new password form
#   save (POST)      that form: checks the link again, and saves the new password
#   complete (GET)   the password is changed
#
# Security details:
#   - rate limits per IP and per email address on the form that sends the email
#   - the "check your email" page, and how long it takes, are the same whether or not the address
#     has an account, so the form cannot be used to find out which addresses do
#   - every reason a reset link is refused gets the same message
#
class AccountPasswordController < ApplicationController

  include AccountSupport

  # Limits on the reset form, which causes an email to be sent. One is per IP address.
  # The other is per email address, so one person's inbox can not be flooded from many IP addresses.
  #
  RESET_IP_LIMIT = 5
  RESET_IP_MINUTES = 3
  RESET_ADDRESS_LIMIT = 2
  RESET_ADDRESS_MINUTES = 10

  # A reset request takes at least this many seconds. Sending the email takes about that long, and an
  # address with no account sends nothing, so it waits out the difference. Otherwise how long the
  # page takes would show which addresses have accounts.
  #
  MIN_RESET_SECONDS = 2

  # The reasons a reset link is refused (no such account, wrong code, locked out, expired, nothing waiting)
  # all get this one message, so the page cannot be used to find out which emails have accounts.
  # The model records the actual reason in the log.
  #
  RESET_LINK_NOT_VALID = "This reset link is not valid, or it has expired. If the link in your email is interrupted by a line wrap, copy it to get it all on one line. You can request a new reset."

  layout :set_layout
  before_action :prep_account_page

  rate_limit to: RESET_IP_LIMIT, within: RESET_IP_MINUTES.minutes, only: :submit,
    name: 'reset-ip', with: -> { rate_limited_response }

  rate_limit to: RESET_ADDRESS_LIMIT, within: RESET_ADDRESS_MINUTES.minutes, only: :submit,
    if: -> { params[:reset_acct_email].present? }, name: 'reset-address',
    by: -> { PrivilegedUser.normalize_email(params[:reset_acct_email]).to_s },
    with: -> { rate_limited_response }


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  # GET /acct/password
  #
  def forgot
    # Just renders the form.
  end



  # POST /acct/password
  # Requires form field `reset_acct_email`
  #
  # Shows the form again with its message, or the "check your email" page.
  #
  def submit

    @reset_email = PrivilegedUser.normalize_email(params[:reset_acct_email]).to_s

    if @reset_email.blank?
      show_reset_error("Please enter the email address of your account.")
      render :forgot
      return
    end

    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    with_minimum_response_time(started_at, MIN_RESET_SECONDS) do

      # The page that follows is the same whether or not the email address has an account, so the
      # form cannot be used to find out which addresses do. `@reset_code` is nil when it has none.
      #
      @reset_code = PrivilegedUser.activate_pswd_reset(@reset_email)

      if @reset_code.present? && !send_reset_email
        show_reset_error(MAIL_NOT_SENT)
        render :forgot
        return
      end

      render :email_sent
    end
  end



  # GET /acct/password/reset (the link in the email)
  # Requires params `acct` (the email address), `code` (the reset code)
  #
  # Opening the link changes nothing. It shows the new password form, or the error.
  #
  def choose

    @reset_has_error = false
    @reset_error_msg = ""

    @reset_account = PrivilegedUser.find_account_for_pswd_reset(params[:acct])

    if !@reset_account || !@reset_account.reset_code_accepted?(params[:code])
      show_reset_error(RESET_LINK_NOT_VALID)
      return
    end
  end



  # POST /acct/password/reset (the new password form)
  # Requires params `acct`, `code` (carried by the form from the link), `pswd1`, `pswd2`
  #
  # The model checks the code again before it saves the new password.
  #
  def save

    @reset_has_error = false
    @reset_error_msg = ""

    @reset_account = PrivilegedUser.find_account_for_pswd_reset(params[:acct])

    if !@reset_account || params[:code].blank?
      show_reset_error(RESET_LINK_NOT_VALID)
      render :choose
      return
    end

    if @reset_account.reset_pswd(params[:code], params[:pswd1], params[:pswd2])
      redirect_to acct_password_complete_path
      return
    end

    # A password that is not acceptable shows the form again with its messages. A problem
    # with the reset code itself does not.
    #
    if @reset_account.errors[:reset_ack_code].any?
      show_reset_error(RESET_LINK_NOT_VALID)
    end

    render :choose
  end



  # GET /acct/password/complete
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


  def show_reset_error(message)

    @reset_has_error = true
    @reset_error_msg = message
  end



  # Sends the reset email. Returns false if it could not be sent (the reason is logged).
  #
  def send_reset_email

    if !ALLOW_MAILERS
      return true
    end

    begin
      AccountMailer.with(
        account_email: @reset_email,
        reset_code: @reset_code,
        site_domain: email_site_domain
      ).password_reset.deliver_now
    rescue StandardError => e
      log_mail_failure(e)
      return false
    end

    return true
  end



  def prep_account_page

    @current_page.title = 'Password Reset'
    @current_page.header = 'hdr_main_menu'
    @current_page.footer = 'ftr_default'
  end



  def rate_limited_back_path
    return acct_password_path
  end



  def rate_limited_back_label
    return 'Back to password reset'
  end



  def set_layout

    if self.action_name == 'something_unique' # example of how to make exceptions
      return 'layout_name'
    end

    return 'demo'
  end

end
