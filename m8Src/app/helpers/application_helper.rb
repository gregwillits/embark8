module ApplicationHelper

  # Whether a layout renders the debug panel. It has to pass every test:
  # - development only (production guard, not switchable)
  # - the manual switch below is on (edit true|false here; helpers reload live, no restart)
  # - the request comes from this machine or the development LAN address
  #
  def show_debug_panel?

    return false unless Rails.env.development?
    return false unless false # manual switch

    return ['127.0.0.1', '::1', DEV_LAN_ADDRESS].include?(request.remote_ip)
  end

end
