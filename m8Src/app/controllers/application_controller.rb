#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

class ApplicationController < ActionController::Base

  # RAILS  Baseline:
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # RAILS  Baseline:
  # Changes to the importmap will invalidate the etag for HTML responses.
  stale_when_importmap_changes

  # EMBARK
  before_action :initialize_user_session, :initialize_user, :initialize_response, :initialize_page, :initialize_main_menu

  # EMBARK
  global_logger :verbose


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  def initialize_response

    $global_log.basic("Starting Page")
	$global_log.basic("------------------------------------------------------------- Starting Page ---")

    @current_page = GW::CurrentPage.new
    @site_paths   = SitePaths.new
  end



  def initialize_page

    @current_page.title       = 'Embark8'
    @current_page.header      = 'hdr_main_menu'
    @current_page.footer      = 'ftr_default'
    @current_page.description = ''

    #
    # SAS Initialization
    # These are all part of SAS system
    #
    @layout_body_css_extra = '' # used on mSASShell layout
	params[:sas_search_args] ||= {}

    #
    # StickyData Initialization
    # StickyData is part of SAS, and requires the controller:
    #
    # include GW::SasController
    # prep_sticky_menus([:Users]) if self.respond_to?(:prep_sticky_menus)
  end



  def initialize_main_menu

    # Used in rendering the state of the main menu
    @menu_selections             = {}
    @menu_selections[:main]      = :empty
    @menu_selections[:main_item] = ''
    @menu_selections[:submenu]   = ''
    @menu_selections[:sub_item]  = ''
  end



  def clear_session

    clear_pessimistic_locks if self.respond_to?(:clear_pessimistic_locks, true)
    @current_user.clear_session if @current_user.login_is_valid?
    session[:start_time] = nil
    session[:session_id] = ''
    reset_session
  end

end

