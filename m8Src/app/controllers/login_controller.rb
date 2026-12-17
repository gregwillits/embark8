class LoginController < ApplicationController

  layout :set_layout
  before_action :initialize_page


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  def index

    @current_page.title = 'Embark8 Login'
    @current_page.header = 'hdr_admin'
    @current_page.footer = 'ftr_default'

    # A logged in Customer (a public signup) has no admin modules, so its place is the home page.
    if @current_user.login_is_valid? && @current_user.user_type == SignupController::SIGNUP_USER_TYPE
      redirect_to home_path
      return
    end
  end



  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


  def set_layout

    if self.action_name == 'something_unique' # example of how to make exceptions
      return 'layout_name'
    end

    return 'sas_1col'
  end

end
