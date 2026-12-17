require "test_helper"

class AdminValuelistsControllerTest < ActionDispatch::IntegrationTest
  test "should get admin" do
    get admin_valuelists_url
    assert_response :success
  end
end
