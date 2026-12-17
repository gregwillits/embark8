require "test_helper"

class SignupControllerTest < ActionDispatch::IntegrationTest
  test "should get start_account" do
    get signup_start_account_url
    assert_response :success
  end
end
