#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

class AdminUsersController < ApplicationController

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

    @current_page.title = 'User Admin'
    @module_title = 'Users'
    @layout_body_css_extra = 'mSASPageBoxMinWidth'
    @menu_selections[:main] = :users


    if @current_user.is_not_allowed?(:users_view)
      flash.now[:view_not_allowed] = true
      redirect_to '/'
      return
    end

    init_sticky_search(:name => :users_search, :default_sort => :last_name)

    #
    # A module-specific task for Users to load the privileges to build a view display later.
    #
    @privs_matrix = UserPrivilege.privs_config[:view_data]
    @privs_matrix_row_count = 0
    @privs_matrix.each do |column|
      max = column[0][:privileges].size
      if max > @privs_matrix_row_count
        @privs_matrix_row_count = max
      end
    end

    #
    # 2021 UPDATE -- I don't remember why this is here, haven't investigated yet
    #
    @profile_fields = [:sampleField]

    #
    # Define the forms navigation used in the Forms tab. This is the left side menu.
    #
    sas_data_forms = [
      {:name => 'begin',      :label => 'Authentication', :extra_css => ''},
      {:name => 'profile',    :label => 'Profile',  :extra_css => ''},
      {:name => 'privileges', :label => 'Privileges', :extra_css => ''},
      {:name => 'summary',    :label => 'Summary',  :extra_css => ''} ]

    # Technically, since :main_views is empty it is not needed here, but I'm including all
    # parameters for the sasc_initialize() method for reference.
    sasc_initialize(
      :target     => PrivilegedUser.to_s.to_sym,
      :role_views => {:default_view => 'list', :search_view => 'list'},
      :data_forms => sas_data_forms,
      :main_views => ['bulk_updates'])

    #
    # 2021 UPDATE - Define which privilege is required in order to create a new record ( I think).
    #
    @sas_locals.store(:new_record_privilege, :users_add)
  end



  #=====================================================================================================================
  #
  #! Protected API
  #
  #=====================================================================================================================
  protected

  # "init"_[DATA_FORM_NAME] is the bridge which defines for SAS the ActiveRecord association
  # to use for related records which SAS tracks as the target "child" object.
  #
  def init_profile(sas_event)

    $global_log.basic("initializing...")

    # Here, ":profile" is from the statement "has_one :profile" in the association definitions
    # of PrivilegedUser (the primary target of the module).
    sas_event[:child_name]        = :profile
    sas_event[:form_is_recursive] = false
    sas_event[:child_is_new]      = false
    return sas_event
  end



  #=====================================================================================================================
  #
  #! Private API
  #
  #=====================================================================================================================
  private

  # This is the legacy way of handling custom actions.
  # However, we might want to keep it as a way to handle "customizable" standard actions??
  # The new way is to use `sasCustom` where a button named sasCustomUniqueLabel is routed to handle_sasCustomUniqueLabel
  #
  def interpret_custom_actions(sas_event, request_params, admin_session)

    $global_log.basic("handling #{sas_event[:action_name]}")

    # Users has no legacy custom actions of its own (Bulk Updates is a main view now).
    $global_log.basic("unknown action : #{sas_event[:action_name]}")

    return sas_event
  end



  # Bulk Updates (the bulk_updates main view) posts its form with a sasCustomBulkUpdate button.
  # Every user of the selected user type gets the privilege changes, or is reset to the
  # user type's default privileges.
  #
  def handle_sasCustomBulkUpdate(sas_event, request_params, admin_session)

    $global_log.basic("bulk updating...")

    sas_event[:prep_view] = 'bulk_updates'

    if @current_user.is_not_allowed?(:users_edit)
      sas_event[:submit_result] = :not_allowed
      return sas_event
    end

    user_type = bulk_update_user_type(request_params[:user_type])
    if user_type.blank?
      $global_log.basic("ERROR : unknown user type #{request_params[:user_type].inspect}")
      return sas_event
    end

    bulk_privileges = request_params[:userPrivileges] || {}
    PrivilegedUser.bulk_update(user_type, bulk_privileges, request_params[:privsReset])

    @sas_locals.store(:bulk_update_done, user_type)
    sas_event[:submit_result] = :ok
    return sas_event
  end



  # The user type named in a request, when it is one of the site's user types (the usersAdmin
  # value list) and has privileges defined for it. Otherwise nil.
  #
  def bulk_update_user_type(requested_type)

    return nil if requested_type.blank?

    DistinctValues.site_user_types.each do |option|
      user_type = option[0]
      if user_type == requested_type && UserPrivilege.user_types[user_type.underscore_spaces]
        return user_type
      end
    end

    return nil
  end


  #---------------------------------------------------------------------------------------------------------------------
  #
  #! Submit Forms
  #
  #---------------------------------------------------------------------------------------------------------------------

  def submit_home_form
    # This is never actually called.
    # It is here for the purpose of confirming that in fact, it doesn't even need to be here.
    return :ok
  end



  def submit_search_form
    # This is never actually called.
    # It is here for the purpose of confirming that in fact, it doesn't even need to be here.
    # If there was a search form, the "submit" processing should be done at the List view.

    return :ok
  end



  def submit_list_form
    # This is never actually called.
    # It is here for the purpose of confirming that in fact, it doesn't even need to be here.
    #
    # WAIT! There's a search form, so why is this not called?
    # Because, the "search" form is actually not the "Main View named Search" -- it is a search
    # filter integrated into the List view. We handle the search submission in the List "prep"
    # method because it has a direct relevance on making the ActiveRecord calls to generate
    # the resulting list of records.

    return :ok
  end



  def submit_begin_form

    $global_log.basic("submitting...")

    if @sas_target.new_record?
      return :not_allowed unless @current_user.is_allowed?(:users_add)
    end
    return :not_allowed unless @current_user.is_allowed?(:users_edit)

    action_result = sasc_save(
      :sas_event        => @sas_event,
      :session 		    => session,
      :request_params	=> params,
      :select_inputs	=> [],
      :allowed_inputs	=> [:user_type, :pswd1, :pswd2, :pswd_hint,
                :first_name, :last_name,
                :login_email])

    if action_result == :ok
      @sas_target.flag_auth_as_completed
      @sas_target.reset_lockout if params[:reset_lockout] == 'Y'
      @sas_target.create_default_privileges
    end

    return action_result
  end



  def submit_profile_form

    $global_log.basic("submitting...")

    return :not_allowed unless @current_user.is_allowed?(:users_edit)

    action_result = sasc_save(
      :sas_event        => @sas_event,
      :session 		    => session,
      :request_params	=> params,
      :select_inputs	=> [],
      :allowed_inputs	=> [:sampleField])

    @sas_target.flag_profile_as_completed if action_result == :ok

    return action_result
  end



  def submit_privileges_form

    $global_log.basic("submitting...")

    return :not_allowed unless @current_user.is_allowed?(:users_edit)

    # Admittedly we're using SAS for very little here.
    # Because of the unique way that privileges are managed (old ones are deleted before new ones are saved)
    # we're calling a custom method (#store) on UserPrivilege and not just a normal ActiveRecord#save! method.
    # So, we're not using the capability of SAS to have the target defined as the child upon which the
    # sasc_save() function would call #save! on. This is whay Profile and Privileges have different patterns.
    # If Privilege records were managed with normal AR updating, then there would be an `init_privileges`
    # method to define child, etc. just like Profile does.
    #
    action_result = @sas_target.user_privileges.store(
              params[:userPrivileges],
              @sas_target.id,
              @sas_target.user_type)

    if action_result == true
      @sas_target.flag_privileges_as_completed
      return :ok
    end

    return :error
  end



  def submit_summary_form

    $global_log.basic("submitting...")

    case @sas_event[:action_name]

      when :sasActionFormDelete
        return :not_allowed unless @current_user.is_allowed?(:users_delete)

        return sasc_delete(
          :sas_event => @sas_event,
          :session   => session )

      when :sasActionFormSave
        return :not_allowed unless @current_user.is_allowed?(:users_approve)


        # TODO: Lockout Reset
        # Complete the lockout handling here.
        # It is not a part of the saved data, but rather a separate process.
        # Check the value of params[:reset_lockout] and call the
        # PrivilegedUser method to reset the lockout.

        return sasc_save(
          :sas_event        => @sas_event,
          :session 	        => session,
          :request_params	=> params,
          :select_inputs	=> [],
          :allowed_inputs	=> [:rcrd_status] )
    end

    return :ok
  end



  #---------------------------------------------------------------------------------------------------------------------
  #
  #! Prep Views
  #
  #---------------------------------------------------------------------------------------------------------------------

  def prep_home_view

    $global_log.basic("preparing...")

    user_count = PrivilegedUser.count
    return :ok
  end



  def prep_search_view
    $global_log.basic("preparing...")
    # NOT IN USE -- with this particular design, Search is integrated into the List view.
    return :ok
  end



  def prep_list_view

    $global_log.basic("preparing...")


    update_sticky_search

  	# View Widgets & Search Form defaults
    params[:sas_search_args][:per_page] = sas_rows_per_page(GW_ROWS_PER_PAGE) # only a size from the list size menu
    @sas_locals.store(:list_size_options, sas_list_size_options)

    @sas_locals.store(:approved_op_options, DistinctValues.yes_no_long_short)
    @sas_locals.store(:last_name_op_options, DistinctValues.basic_ops_short)
    @sas_locals.store(:user_type_options, DistinctValues.site_user_types)

    paginated_records = PrivilegedUser.admin_list(params[:sas_search_args]).page(params[:page]).per(params[:sas_search_args][:per_page])
    @sas_locals.store(:paginated_records, paginated_records)

    return :ok
  end



  def prep_begin_view

    $global_log.basic("preparing...")

    @sas_locals.store(:user_type_options, DistinctValues.site_user_types)
    # Not yet in use in m6
    # set_records_nav_locals

    return :ok
  end



  def prep_profile_view

    $global_log.basic("preparing...")

    # Not yet in use in m6
    # set_records_nav_locals

    return :ok
  end



  def prep_privileges_view

    $global_log.basic("preparing...")

    # convert privilege records into array of values to use in View

    # This fetches all the privileges the database has , but it's not necessarily all the ones which are assignable.
    @user_privileges = {}
    @sas_target.user_privileges.each do |this_priv|
      @user_privileges[(this_priv.priv_set + '_' + this_priv.priv_name)] = this_priv.priv_value
    end

    $global_log.basic("user_type_key = #{@sas_target.user_type.underscore_spaces}")

    # This loops through all of the assignable privileges (based on user type), and assigns values based on the database records.
    @user_privs_allowed = {}
    if !@sas_target.user_type.blank? && !@user_privileges.blank?
      user_type_key = @sas_target.user_type.underscore_spaces
      user_type_sets = UserPrivilege.user_types[user_type_key]
      if !user_type_sets.blank?
        @user_privs_allowed = UserPrivilege.user_types[user_type_key][:allowed_sets]
      else
        $global_log.basic("ERROR: user's type is not defined in privileged_user_init.rb")
      end
    end

    # Not yet in use in m6
    # set_records_nav_locals

    return :ok
  end



  def prep_summary_view

    $global_log.basic("preparing...")

    prep_privileges_view
    @sas_locals.store(:rcrd_status_options, DistinctValues.yes_no_long_short)

    # Not yet in use in m6
    # set_records_nav_popup
    # set_records_nav_locals

    return :ok
  end



  # Bulk Updates: the user type popup, and the privilege sets allowed for the chosen type.
  #
  def prep_bulk_updates_view

    $global_log.basic("preparing...")

    return :not_allowed unless @current_user.is_allowed?(:users_edit)


    user_type_options = []
    DistinctValues.site_user_types.each do |option|
      if UserPrivilege.user_types[option[0].underscore_spaces]
        user_type_options << option[0]
      end
    end

    user_type = bulk_update_user_type(params[:user_type])

    @user_privs_allowed = []
    if user_type
      @user_privs_allowed = UserPrivilege.user_types[user_type.underscore_spaces][:allowed_sets]
    end

    @sas_locals.store(:user_type, user_type)
    @sas_locals.store(:user_type_options, user_type_options)

    return :ok
  end



  #
  # [2021-08-04] As of this writing, this feature is not in ue. While extracted from the BLR Project,
  # it likely needs to be updated to work as originally intended.
  #
  def set_records_nav_popup
    # ::HACK::
    # There's a bug of sorts preventing records_found_count from being set properly because:
    #  - handle_custom_buttons is never called because
    #  - interpret_custom_actions is never called because
    #  - sasActionList[View|Edit]ByOffset never get handled in sas_controller because
    #  - the new system of converting friendly URLs into actions (e.g. /users/admin/summary?...)
    #    causes the custom button handling to get ignored via nav_panel_clicked = true.
    # However, since we want to create a meaningful popup menu anyway, we can cheat by figuring out
    # @records_max_offset while we're building the list.

    found_count = PrivilegedUser.query_with(params[:sas_search_args]).count
    @records_max_offset = found_count - 1
 end

end

