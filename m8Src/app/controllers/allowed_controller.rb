#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

class AllowedController < ApplicationController

  include AccountEmailSupport

  # Limits on the password reset request, which causes an email to be sent. One is per IP address.
  # The other is per email address, so one person's inbox can not be flooded from many IP addresses.
  #
  RESET_IP_LIMIT = 5
  RESET_IP_MINUTES = 3
  RESET_ADDRESS_LIMIT = 2
  RESET_ADDRESS_MINUTES = 10

  # Limit on login attempts per IP address, across all accounts. (Each account also locks after
  # several wrong passwords; this one stops a single source from trying many accounts.)
  #
  LOGIN_IP_LIMIT = 10
  LOGIN_IP_MINUTES = 3

  # A reset request takes at least this many seconds. Sending the email takes about that long, and an
  # address with no account sends nothing, so it waits out the difference. Otherwise how long the
  # page takes would show which addresses have accounts.
  #
  MIN_RESET_SECONDS = 2

  RATE_LIMITED_MSG = "There have been too many attempts in a short time. Please wait a few minutes and try again."

  layout :set_layout
  before_action :initialize_page

  rate_limit to: LOGIN_IP_LIMIT, within: LOGIN_IP_MINUTES.minutes, only: :authenticate,
    if: -> { request.post? }, name: 'login-ip',
    with: -> { rate_limited_response }

  rate_limit to: RESET_IP_LIMIT, within: RESET_IP_MINUTES.minutes, only: :reset_activate,
    if: -> { request.post? }, name: 'reset-ip',
    with: -> { rate_limited_response }

  rate_limit to: RESET_ADDRESS_LIMIT, within: RESET_ADDRESS_MINUTES.minutes, only: :reset_activate,
    if: -> { request.post? && params[:acct].present? }, name: 'reset-address',
    by: -> { PrivilegedUser.normalize_email(params[:acct]).to_s },
    with: -> { rate_limited_response }

  # The reasons a reset link is refused (no such account, wrong code, locked out, expired, nothing waiting)
  # all get this one message, so the page cannot be used to find out which emails have accounts.
  # The model records the actual reason in the log.
  RESET_LINK_NOT_VALID = "This reset link is not valid, or it has expired. If the link in your email is interrupted by a line wrap, copy it to get it all on one line. You can request a new reset."


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  def authenticate

    if (button_clicked?('btnLogin'))
      login_account   = params[:iAcct]
      login_password  = params[:iPswd]

      # Never promote the pre-login session to a logged in one. Start a new session id.
      reset_session

      @current_user = PrivilegedUser.authenticate(
        :session_id	=> request.session_options[:id],
        :email      => login_account,
        :pswd       => login_password)

      if @current_user.login_errors
        flash[:login_error] = true
        @current_user.login_errors.each do |login_error|
          case login_error
            when :login_invalid, :account_not_found, :account_locked
              # The same message for all three, so the login form cannot be used to find out which
              # email addresses have accounts, or which are locked.
              flash[:login_error_message] = "Login not recognized. Perhaps the email address or password was entered incorrectly. After several failed attempts you must wait #{PrivilegedUser.configuration.lock_minutes} minutes before trying again."
            when :account_not_enabled
              flash[:login_error_message] = "This account is not enabled. Contact your site administrator."
            when :password_expired
              flash[:login_error_message] = "Your password has expired. Contact your site administrator."
            else
              flash[:login_error_message] = @current_user.login_errors.to_s.humanize
          end
        end
      end

      # A Customer (a public signup) has no admin modules, so it goes to the home page instead.
      if @current_user.login_is_valid? && @current_user.user_type == SignupController::SIGNUP_USER_TYPE
        redirect_to home_path
        return
      end
    end

    redirect_to(:controller => :login, :action => :index)
  end



  def deauthenticate

    clear_session
    redirect_to(:controller => :login, :action => :index)
  end


  #------------------------------------------------------------------------------------------------
  #
  #! Password Reset
  #
  #------------------------------------------------------------------------------------------------

  def reset_request
    # shows the request form
  end



  def reset_activate

    if (button_clicked?("btnCancel"))
      redirect_to(:controller => :login, :action => :index)
      return
    end

    if (button_clicked?('btnSubmit'))

      start_pswd_reset
    end
  end



  # Shows the confirmation form. The email link params[:acct] and params[:code] are used
  # to populate hidden fields in the view form.
  #
  # The form is not presented if the email address is wrong, or if the model does not accept
  # the reset code (wrong code, locked out by wrong codes, no reset waiting, or expired).
  #
  # This action/view is used twice. First is just the view rendering to allow the user to
  # submit a new password. Second is when the form is submitted, we come back here and the
  # model checks the code again before it saves the new password.
  #
  def reset_confirmation

    if button_clicked?("btnCancel")
      redirect_to(:controller => :login, :action => :index)
      return
    end

    @reset_has_error = false
    @reset_error_msg = ""

    @account = PrivilegedUser.find_account_for_pswd_reset(params[:acct])

    if !@account
      @reset_has_error = true
      @reset_error_msg = RESET_LINK_NOT_VALID
      return
    end

    if button_clicked?('btnReset')

      if @account.reset_pswd(params[:code], params[:pswd1], params[:pswd2])
        redirect_to(:action => :reset_complete)
        return
      end

      # A password that is not acceptable shows the form again with its messages. A problem
      # with the reset code itself does not.
      #
      if @account.errors[:reset_ack_code].any?
        @reset_has_error = true
        @reset_error_msg = RESET_LINK_NOT_VALID
      end

    elsif !@account.reset_code_accepted?(params[:code])

      @reset_has_error = true
      @reset_error_msg = RESET_LINK_NOT_VALID
    end
  end



  def reset_complete
  end



  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


  def start_pswd_reset

    @reset_email = PrivilegedUser.normalize_email(params[:acct]).to_s

    if @reset_email.blank?
      flash[:reset_error_msg] = "Please enter the email address of your account."
      redirect_to reset_request_path
      return
    end

    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    with_minimum_response_time(started_at, MIN_RESET_SECONDS) do

      # The page that follows is the same whether or not the email address has an account, so the
      # form cannot be used to find out which addresses do. `@reset_code` is nil when it has none.
      #
      @reset_code = PrivilegedUser.activate_pswd_reset(@reset_email)

      if @reset_code.present? && ALLOW_MAILERS
        begin
          AccountMailer.with(
            account_email: @reset_email,
            reset_code: @reset_code,
            site_domain: email_site_domain
          ).password_reset.deliver_now
        rescue StandardError => e
          log_mail_failure(e)
          flash[:reset_error_msg] = MAIL_NOT_SENT
          redirect_to reset_request_path
          return
        end
      end
    end
  end



  # What a visitor sees when a request limit above is exceeded. It is the same whichever limit was
  # hit, and it does not say whether the email address has an account.
  #
  def rate_limited_response

    $global_log.basic("rate limited : #{action_name} from #{request.remote_ip}")

    if action_name == 'authenticate'
      flash[:login_error] = true
      flash[:login_error_message] = RATE_LIMITED_MSG
      redirect_to(:controller => :login, :action => :index)
      return
    end

    flash[:reset_error_msg] = RATE_LIMITED_MSG
    redirect_to reset_request_path
  end


  def set_layout

    if self.action_name == 'something_unique'
      return 'layout_name'
    end

    return 'sas_1col'
  end

end
