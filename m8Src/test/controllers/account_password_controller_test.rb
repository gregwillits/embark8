require "test_helper"

class AccountPasswordControllerTest < ActionDispatch::IntegrationTest

  test "should get the forgot my password form" do
    get acct_password_url
    assert_response :success
  end


  test "an address with no account gets the same check your email page" do
    post acct_password_url, params: { :reset_acct_email => "nobody@acme.example" }

    assert_response :success
    assert_includes response.body, "Check your"
  end


  test "a bad reset link shows the one not valid message" do
    get acct_password_reset_url, params: { :acct => "nobody@acme.example", :code => "wrong" }

    assert_response :success
    assert_includes response.body, AccountPasswordController::RESET_LINK_NOT_VALID
  end
end
