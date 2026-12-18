require "test_helper"

class AccountSignupControllerTest < ActionDispatch::IntegrationTest

  SIGNUP_EMAIL = "pat@acme.example"
  SIGNUP_PSWD = "Sprocket-Widget-42!"


  # An unconfirmed signup, as the start_account form makes it. Returns the account and the plain code
  # that the email would carry.
  #
  def begin_test_signup

    account = PrivilegedUser.begin_signup(
      :login_email => SIGNUP_EMAIL,
      :pswd1 => SIGNUP_PSWD,
      :pswd2 => SIGNUP_PSWD,
      :user_type => AccountSignupController::SIGNUP_USER_TYPE,
      :terms_accepted => '1')

    assert account.persisted?, "begin_signup failed: #{account.errors.full_messages.join(', ')}"
    return account, account.signup_ack_code_for_email
  end


  test "should get the signup form" do
    get acct_signup_url
    assert_response :success
  end


  test "an unchecked Terms of Use box creates no account" do
    assert_no_difference("PrivilegedUser.count") do
      post acct_signup_url, params: {
        :new_acct_email => SIGNUP_EMAIL,
        :pswd1 => SIGNUP_PSWD,
        :pswd2 => SIGNUP_PSWD }
    end

    assert_response :success
    assert_includes response.body, AccountSignupController::TERMS_NOT_ACCEPTED
  end


  test "a GET of the signup URL with form fields creates no account" do
    assert_no_difference("PrivilegedUser.count") do
      get acct_signup_url, params: {
        :new_acct_email => SIGNUP_EMAIL,
        :pswd1 => SIGNUP_PSWD,
        :pswd2 => SIGNUP_PSWD,
        :terms_accepted => "1" }
    end

    assert_response :success
  end


  test "opening the email link does not confirm the account, and shows the button" do
    account, code = begin_test_signup

    get acct_signup_confirm_url, params: { :acct => SIGNUP_EMAIL, :code => code }

    assert_response :success
    assert_includes response.body, "Confirm my account"
    assert_not account.reload.signup_confirmed?
  end


  test "the Confirm my account button completes the signup" do
    account, code = begin_test_signup

    post acct_signup_confirm_url, params: { :acct => SIGNUP_EMAIL, :code => code }

    assert_redirected_to acct_signup_complete_path
    assert account.reload.signup_confirmed?
  end


  test "a wrong code shows the one not valid message" do
    account, code = begin_test_signup

    get acct_signup_confirm_url, params: { :acct => SIGNUP_EMAIL, :code => "wrong#{code}" }

    assert_response :success
    assert_includes response.body, AccountSignupController::SIGNUP_LINK_NOT_VALID
    assert_not account.reload.signup_confirmed?
  end

end
