require "test_helper"

class AdminUsersControllerTest < ActionDispatch::IntegrationTest
  test "should get admin" do
    get admin_users_url
    assert_response :success
  end
end
