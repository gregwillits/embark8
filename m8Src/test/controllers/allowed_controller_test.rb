require "test_helper"

class AllowedControllerTest < ActionDispatch::IntegrationTest
  test "should get authenticate" do
    get allowed_authenticate_url
    assert_response :success
  end
end
