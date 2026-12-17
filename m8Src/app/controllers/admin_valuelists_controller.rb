#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

class AdminValuelistsController < ApplicationController

  include GW::SasController
  layout  'mSASShell'
  before_action :initialize_page


  #=====================================================================================================================
  #
  #! Public API
  #
  #=====================================================================================================================

  def admin

  	$global_log.basic("admin")

    @current_page.title = 'ValueLists Admin'
    @module_title = 'ValueLists'
    @layout_body_css_extra = 'mSASPageBoxMinWidth'
    @menu_selections[:main] = :valuelists


  	if @current_user.is_not_allowed?(:valuelists_view)
  		flash.now[:view_not_allowed] = true
  		redirect_to '/'
      return
    end

		init_sticky_search(:name => :valuelists_search, :default_sort => :label, :default_order => 'ASC')

    #
    # Define the forms navigation used in the Forms tab. This is the left side menu.
    #
    sas_data_forms = [
       {:name => 'begin', :label => "View/Edit", :extra_css => ''} ]

    sasc_initialize(
      :target     => GW::ValueList.to_s.to_sym,
      :role_views => {:default_view => 'list', :search_view => 'list', :summary_view => 'begin'},
      :data_forms => sas_data_forms,
      :main_views => [])

    #
    # 2021 UPDATE - Define which privilege is required in order to create a new record ( I think).
    #
    @sas_locals.store(:new_record_privilege, :valuelists_edit)
  end



  #=====================================================================================================================
  #
  #! Private API
  #
  #=====================================================================================================================
  private


  def interpret_custom_actions(sas_event, request_params, admin_session)

    $global_log.basic("handling #{sas_event[:action_name]}")

    # Option rows are changed here, outside of a submit_ method, so they are guarded here.
    #
    required_privilege = nil
    case sas_event[:action_name]
      when :sasActionSortUp, :sasActionSortDown, :sasActionMoveOption,
           :sasActionAddOption, :sasActionUpdateOption, :sasActionPrepDeleteOption
        required_privilege = :valuelists_edit
      when :sasActionDeleteOption
        required_privilege = :valuelists_delete
    end

    if required_privilege && @current_user.is_not_allowed?(required_privilege)
      sas_event[:submit_result] = :not_allowed
      return sas_event
    end

    # The value list whose options are changed: the record in this tab's URL.
    @valuelist_keyval = admin_session[:sas_target_keyval]

  	case sas_event[:action_name]

  		when :sasActionSortUp

  			move_list_option_higher(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionSortDown

  			move_list_option_lower(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionMoveOption

  			move_list_option_to(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionAddOption

  			add_list_option(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionUpdateOption

  			update_list_option(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionPrepDeleteOption

  			@sas_locals.store(:delete_activated_for, params[:sas_form][:child_index].to_i)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionCancelDelete

  			sas_event[:prep_view] = sas_event[:previous_view]

  		when :sasActionDeleteOption

  			delete_list_option(request_params)
  			sas_event[:prep_view] = sas_event[:previous_view]

  		else
        $global_log.basic("unknown action : #{sas_event[:action_name]}")
  	end

    return sas_event
  end



  def get_category_values

  	category_values = []
  	GW::ValueList.categories.each do |category|
  		category_values << [category, category]
  	end

  	return category_values
  end


  #---------------------------------------------------------------------------------------------------------------------
  #
  #! Options List Handling
  #
  #---------------------------------------------------------------------------------------------------------------------

  def move_list_option_lower(request_params)

  	valuelist = GW::ValueList.find(@valuelist_keyval)
  	valuelist.value_list_options[request_params[:sas_form][:child_index].to_i].move_lower
  end



  def move_list_option_higher(request_params)

  	valuelist = GW::ValueList.find(@valuelist_keyval)
  	valuelist.value_list_options[request_params[:sas_form][:child_index].to_i].move_higher
  end



  #
  # Drag-to-reorder (app_jquery.js). The browser sends the moved option's id and the row index (0-based)
  # where it was dropped. We move it to the position of the option that is in that row now, rather than
  # to index + 1, so a list whose stored positions have gaps still ends up in the order shown on screen.
  #
  def move_list_option_to(request_params)

  	valuelist    = GW::ValueList.find(@valuelist_keyval)
  	list_options = valuelist.value_list_options.to_a
  	option_id    = request_params[:sas_form][:option_id].to_s
  	new_index    = request_params[:sas_form][:new_index].to_i

  	moving_option = list_options.find { |this_option| this_option.id.to_s == option_id }

  	if moving_option.nil?
  		$global_log.basic("option #{option_id} is not in value list #{valuelist.id}")
  		return false
  	end

  	if new_index < 0 || new_index >= list_options.size
  		$global_log.basic("new index #{new_index} is outside value list #{valuelist.id}")
  		return false
  	end

  	target_position = list_options[new_index].position
  	moving_option.insert_at(target_position)
  	return true
  end



  def delete_list_option(request_params)

  	valuelist = GW::ValueList.find(@valuelist_keyval)
  	valuelist.value_list_options[request_params[:sas_form][:child_index].to_i].destroy
  end



  def add_list_option(request_params)

  	valuelist = GW::ValueList.find(@valuelist_keyval)
  	label = request_params[:sas_form][:option_label]
  	value = request_params[:sas_form][:option_value]
  	value = label if value.blank?
  	valuelist.value_list_options.create(:option_label => label,	:option_value => value)
  end



  def update_list_option(request_params)

  	valuelist = GW::ValueList.find(@valuelist_keyval)
  	label = request_params[:sas_form][:option_label]
  	value = request_params[:sas_form][:option_value]
  	value = label if value.blank?
  	valuelist.value_list_options[request_params[:sas_form][:child_index].to_i].update(:option_label => label, :option_value => value)
  end



  #---------------------------------------------------------------------------------------------------------------------
  #
  #! Submit Forms
  #
  #---------------------------------------------------------------------------------------------------------------------

  def submit_search_form

  	$global_log.basic("submitting...")
  	return :ok # assume no errors
  end



  def submit_list_form

  	$global_log.basic("submitting...")
  	return :ok # assume no errors
  end



  def submit_begin_form

  	$global_log.basic("submitting...")

  	action_result = :ok

  	case @sas_event[:action_name]

  		when :sasActionFormDelete
  			return :not_allowed unless @current_user.is_allowed?(:valuelists_delete)

  			action_result = sasc_delete(
  				:sas_event => @sas_event,
  				:session   => session )

  	 	when :sasActionFormSave
  			return :not_allowed unless @current_user.is_allowed?(:valuelists_edit)

  			params[:sas_form][:category] = params[:sas_form][:category_other] unless params[:sas_form][:category_other].blank?

  			action_result = sasc_save(
  				:sas_event      => @sas_event,
  				:session        => session,
  				:request_params	=> params,
  				:select_inputs	=> [],
  				:allowed_inputs	=> [:category, :label, :name, :description])

  			if action_result == :ok && params[:list_options]
  				rejected = @sas_target.add_options_from_text(params[:list_options])
  				rejected.each { |line| $global_log.basic("option not added : #{line}") }
  			end
  	end

  	return action_result
  end



  #---------------------------------------------------------------------------------------------------------------------
  #
  #! Prep Views
  #
  #---------------------------------------------------------------------------------------------------------------------

  def prep_home_view

    @sas_main_view = :home
    return :ok
  end



  def prep_search_view

  	$global_log.basic("preparing...")

    #
    #
    # NOT IN USE -- with this particular design, Search is integrated into the List view.
    #
    #

  	return :ok
  end



  def prep_list_view

  	$global_log.basic("preparing...")


  	update_sticky_search

  	# View Widgets & Search Form defaults
    params[:sas_search_args][:per_page] = sas_rows_per_page(GW_ROWS_PER_PAGE) # only a size from the list size menu
    @sas_locals.store(:list_size_options, sas_list_size_options)

    @sas_locals.store(:name_op_options, DistinctValues.basic_ops_short)
    @sas_locals.store(:categories, get_category_values)

    # We apply Kaminari pagination methods at the controller level.
    paginated_records = GW::ValueList.admin_list(params[:sas_search_args]).page(params[:page]).per(params[:sas_search_args][:per_page])

    @sas_locals.store(:paginated_records, paginated_records)

  	return :ok
  end



  def prep_begin_view

  	$global_log.basic("preparing...")

  	@list_options = @sas_target.value_list_options
  	@sas_locals.store(:categories, get_category_values)
  	set_records_nav_locals

  	return :ok
  end


end
