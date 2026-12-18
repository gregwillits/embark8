
class AboutController < ApplicationController

  layout 'demo'
  before_action :initialize_page


  #=====================================================================================================================
  #
  #! Public API
  #
  #=====================================================================================================================

  def index
    @current_page.header = 'hdr_main_menu'
  end

  def terms
    @current_page.header = 'hdr_main_menu'
  end


end
