class HomeController < ApplicationController

  layout 'demo'
  before_action :initialize_page


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  def index

    @current_page.title = 'Embark8'
    @current_page.header = 'hdr_home'
    @current_page.footer = 'ftr_default'
  end



  #============================================================================================
  #
  #! Private API
  #
  #============================================================================================
  private


end
