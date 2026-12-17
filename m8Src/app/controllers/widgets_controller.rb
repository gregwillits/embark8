class WidgetsController < ApplicationController

  # Simple demo pages of baseline widget design for Embark.
  # Yep, these days there's much better templates, but
  # I created this one before others were mature.

  layout 'widgets_demo'


  #============================================================================================
  #
  #! Public API
  #
  #============================================================================================

  def buttons
    @current_page.title = 'Embark8 Widgets Buttons'
  end


  def menus
    @current_page.title = 'Embark8 Widgets Menus'
  end


  def forms
    @current_page.title = 'Embark8 Widgets Forms'
  end

end
