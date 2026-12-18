require "test_helper"

class AccountAccessControllerTest < ActionDispatch::IntegrationTest

  LOGIN_EMAIL = "pat@acme.example"
  LOGIN_PSWD = "Sprocket-Widget-42!"


  # A confirmed account that can log in.
  #
  def make_account

    account = PrivilegedUser.new(
      :login_email => LOGIN_EMAIL,
      :pswd1 => LOGIN_PSWD,
      :pswd2 => LOGIN_PSWD,
      :user_type => AccountSignupController::SIGNUP_USER_TYPE,
      :terms_accepted => '1',
      :rcrd_status => 'Y')

    account.save!
    account.create_default_privileges
    return account
  end


  test "should get the login form" do
    get acct_login_url
    assert_response :success
  end


  test "a good email and password log in" do
    make_account

    post acct_login_url, params: { :acct_email => LOGIN_EMAIL, :acct_pswd => LOGIN_PSWD }

    assert_redirected_to home_path
  end


  test "a wrong password goes back to the login form" do
    make_account

    post acct_login_url, params: { :acct_email => LOGIN_EMAIL, :acct_pswd => "wrong#{LOGIN_PSWD}" }

    assert_redirected_to acct_login_path
  end
end
