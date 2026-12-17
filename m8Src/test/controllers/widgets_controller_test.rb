require "test_helper"

class WidgetsControllerTest < ActionDispatch::IntegrationTest
  test "should get menus" do
    get widgets_menus_url
    assert_response :success
  end

  test "should get buttons" do
    get widgets_buttons_url
    assert_response :success
  end

  test "should get forms" do
    get widgets_forms_url
    assert_response :success
  end
end
