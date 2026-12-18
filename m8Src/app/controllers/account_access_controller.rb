#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Login and logout, at /acct/login and /acct/logout.
#
#   login (GET)          shows the login form
#   authenticate (POST)  checks the email and password, and logs the person in
#   logout (POST)        ends the login
#
# The email and password are checked by PrivilegedUser.verify_credentials, and the password is never
# stored. log_in_user (gw-privileged_user) then starts a new session, so the session id from before
# the login is never the one that is logged in.
#
class AccountAccessController < ApplicationController

  include AccountSupport

  # Limit on login attempts per IP address, across all accounts. Each account also locks after
  # several wrong passwords; this one stops a single source from trying many accounts.
  #
  LOGIN_IP_LIMIT = 10
  LOGIN_IP_MINUTES = 3

  layout :set_layout
  before_action :prep_account_page

  rate_limit to: LOGIN_IP_LIMIT, within: LOGIN_IP_MINUTES.minutes, only: :authenticate,
    name: 'login-ip', with: -> { rate_limited_response }


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  # GET /acct/login
  #
  def login

    @current_page.title = 'Account Login'

    # Someone already logged in has no use for the login form; send them where a login would.
    if @current_user.login_is_valid?
      redirect_to home_path
      return
    end
  end



  # POST /acct/login
  # Requires form fields `acct_email`, `acct_pswd`
  #
  def authenticate

    login_user = PrivilegedUser.verify_credentials(params[:acct_email], params[:acct_pswd])

    if !login_user.credentials_verified?
      reject_login(login_user.login_errors)
      return
    end

    @current_user = log_in_user(login_user)

    # The account can have been disabled since its credentials were checked.
    if !@current_user.login_is_valid?
      reject_login(@current_user.login_errors)
      return
    end

    redirect_to home_path
  end



  # POST /acct/logout
  #
  def logout

    clear_session
    redirect_to home_path
  end


  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


  # Deliberately generic. The reason (wrong password, locked, disabled, etc.) is logged, not shown,
  # so the login form can't be used to learn which accounts exist.
  #
  def reject_login(login_errors)

    $global_log.basic("login rejected : #{Array(login_errors).join(', ')}")

    flash[:has_login_error] = true
    flash[:login_error_message] = "We could not log you in with that email address and password. After several failed attempts you must wait #{PrivilegedUser.configuration.lock_minutes} minutes before trying again."
    redirect_to acct_login_path
  end



  def prep_account_page

    @current_page.header = 'hdr_main_menu'
    @current_page.footer = 'ftr_default'
  end



  def rate_limited_back_path
    return acct_login_path
  end



  def rate_limited_back_label
    return 'Back to login'
  end



  def set_layout

    if self.action_name == 'something_unique' # example of how to make exceptions
      return 'layout_name'
    end

    return 'demo'
  end

end
