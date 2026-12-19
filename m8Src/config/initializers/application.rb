#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

#=======================================================================================================================
#
#! GW::GlobalLogger
#
#=======================================================================================================================

# The gw-global_logger gem defines GW::GLOBAL_LOG_* and adds global_logger to controllers.

GW::GlobalLogger.log_path_name = "#{Rails.root}/log/_gw_global.log"
GW::GlobalLogger.refresh_each_page = true

#=======================================================================================================================
#
#! GW Project Tools
#
#=======================================================================================================================

# The gw-current_page gem provides GW::CurrentPage, so it needs no require here.
# SitePaths is autoloaded from app/models/paths/site_paths.rb, so it needs no require here.


#=======================================================================================================================
#
#! GW::Extensions
#
#=======================================================================================================================

# The gw-extensions gem adds the Array, Hash, Integer, String, Date and Time extensions
# when Bundler loads it, so nothing is required here.


#=======================================================================================================================
#
#! AR Customizations
#
#=======================================================================================================================

# The number of rows in a SAS Admin list view per paginated page.
GW_ROWS_PER_PAGE = 7

# The gw-ar_tools gem adds id_as_random_string, query_with (and the deprecated query_builder),
# the pack_*_fields methods and the validates_as_* validators to models.
# Record ids use the :readable format: 12 uppercase Crockford characters stored with hyphens,
# such as 7KQ4-M2XD-9HTR (varchar(14) columns). It is the gem's default, set here to be explicit.
GW::ArTools.configure do |config|
  config.random_id_format = :readable
end

# The gw-pessimistic_actor gem adds acts_as_pessimistic to models and the pessimistic lock
# helpers to controllers. Locks expire after lock_duration minutes.
GW::PessimisticActor.configure do |config|
  config.lock_duration = 30
end

# The gw-standard_admin gem extends ActiveRecord::Base with GW::SasOwnedScope (acts_as_owned).

# The gw-privileged_user gem includes GW::UserStamp into ActiveRecord::Base (created_by, updated_by).



#=======================================================================================================================
#
#! GW::ConfigData
#
#=======================================================================================================================

# Value lists (for popups, radio buttons and checkboxes) come from GW::ValueLists (gw-value_lists):
#   GW::ValueLists.options_for(:category, :list_name)
# A category is either rows of the value_lists table (edited in the ValueLists admin), or the file
# app/configs/valuelists_CATEGORY.cnfg, read by GW::ConfigData / GW::ConfigParser (gw-config_data).
# Lists are cached in Rails.cache; saving a list in the admin clears its category.
#
# GW::ConfigData.configs_root defaults to app/configs; set it in a GW::ConfigData.configure block to change it.

# Extra value_list_options columns go in a GW::ValueLists.configure block, for example:
# GW::ValueLists.configure do |config|
#   config.option_extras = { option_price: :prices }
# end



#=======================================================================================================================
#
#! StickyData customizations
#
#=======================================================================================================================

# StickyData can be useful to any page using PrivilegedUser where
# some data blob (a Hash or Array, stored as JSON) can be stored with a
# reference to a specific user. We use it to store search preferences
# (sticky searches).
#
# The gw-sticky_data gem adds the StickyData model, and includes GW::StickyDataController and
# GW::StickySearchController into ActionController::Base, so they need no require or include here.



#=======================================================================================================================
#
#! ViewTools
#
#=======================================================================================================================

# The gw-view_tools gem adds the draw_* form widgets and the date_as_* / time* helpers to views,
# button_clicked? and the selection tools to controllers, and GW::IntelliDate. It also defines
# GW::YES, GW::NO and GW::ZERO_OFFSET, so they need no require or include here.

# What the date_as_* helpers show for a nil date (the time-only helpers show nothing).
# GW::ViewTools.configure do |config|
#   config.no_date_text = "(no date)"
# end


#=======================================================================================================================
#
#! Qwil, MagickImage, Uplodr
#
#=======================================================================================================================

# require 'gw_gems/gw-qwil/stylize_text.rb'
# Qwil::ASSETS_FOLDER		= "/assets"
# Qwil::ASSETS_ROOT		= "#{Rails.root}/public#{Qwil::ASSETS_FOLDER}"
# Qwil::HELP_PATH			= "/help"


# Not converted to gems yet (gw-image, gw-uplodr). The nw sites keep them in lib/gw_gems/gw-site_assets/.
# require 'gw_gems/gw-site_assets/magick_image.rb'
# GW::MAGICK_BINARY = "/usr/local/bin"


# require 'gw_gems/gw-site_assets/uplodr.rb'




#=======================================================================================================================
#
#! PrivilegedUser
#
#=======================================================================================================================

# The gw-privileged_user gem adds the PrivilegedUser and UserPrivilege models, and includes
# PrivilegedUserControl into ActionController::Base, so they need no require or include here.
# UserProfile is this app's own model (app/models/user_profile.rb); the gem creates one per user.


#----------------------------------------------------------------------------------------------
#
# PrivilegedUserControl Config
#
#----------------------------------------------------------------------------------------------

# PrivilegedUserControl.configure do |config|
  # config.login_duration             = 720     # Maximum minutes a login session can stay active.
  # config.session_duration           = 30      # Maximum minutes before user inactivity causes session to expire.
  # config.session_expired_route      = :root   # a route name; when a login expires, redirect to its path
  # config.session_expired_url        = '/'     # used when no route is named (the gem default)
# end


#----------------------------------------------------------------------------------------------
#
# PrivilegedUser Config
#
#----------------------------------------------------------------------------------------------
# This list starts out with the same values as the internal defaults.
# To change any of the settings, uncomment the lines you want to change.

PrivilegedUser.configure do |config|
  config.user_requires_name             = false   # Signups do not provide a name; names are format-checked when present.
  # config.passphrase_length            = 16
  # config.pswd_min_length              = 8
  # config.pswd_requires_upper          = true
  # config.pswd_requires_lower          = true
  # config.pswd_requires_digit          = true
  # config.pswd_requires_symbol         = true
  # config.pswd_max_days                = 0
  # config.pswd_prompt_days             = 0
  # config.new_pswd_used_once           = true
  # config.attempts_max                 = 5
  # config.lock_minutes                 = 10
  # config.signup_requires_confirmation = true
  # config.signup_attempts_max          = 5
  # config.signup_lock_minutes          = 10
  # config.signup_limit_hours           = 48
  config.reset_attempts_max             = 5
  config.reset_lock_minutes             = 10
  config.reset_limit_minutes            = 21
end


#----------------------------------------------------------------------------------------------
#
# Privilege Matrix
#
#----------------------------------------------------------------------------------------------
# GW::ConfigData.configs_root must be defined first (usually initialized in application.rb).

PrivilegedUser.define_privilege_set(:users, 'Users',
	[:view, 	  'View'],
	[:add, 		  'Add'],
	[:edit, 	  'Edit'],
	[:delete, 	'Delete'],
	[:approve, 	'Approve'])

PrivilegedUser.define_privilege_set(:valuelists, 'Value_Lists',
	[:view,     'View'],
	[:edit, 	  'Edit'],
	[:delete,   'Delete'])

PrivilegedUser.define_privilege_set(:customer, 'Customers',
	[:view, 	  'View'],
	[:edit, 	  'Edit'],
	[:delete, 	'Delete'])

PrivilegedUser.define_privilege_set(:products, 'Products',
	[:view, 	  'View'],
	[:edit, 	  'Edit'],
	[:delete,	  'Delete'],
	[:approve, 	'Approve'],
	[:publish,  'Publish'] )

PrivilegedUser.define_privilege_set(:assets, 'Assets',
	[:view, 	  'View'],
	[:edit, 	  'Edit'],
	[:delete, 	'Delete'],
	[:publish,  'Publish'] )


#----------------------------------------------------------------------------------------------
#
# PrivilegedUser Types and default settings
#
#----------------------------------------------------------------------------------------------
# GW::ConfigData.configs_root must be defined first (usually initialized in application.rb).

#
# MAKE SURE that the user types match those in valuelists_usersAdmin.cnfg
# The valuelist can have spaces, but they need to be underscored here.
#

PrivilegedUser.define_user_type(
	:Administrator,
	:privilege_sets	=> {
      :valuelists => [:all],
      :users   	  => [:all],
      :customer   => [:all],
      :products   => [:all],
      :assets   	=> [:all],
      } )

PrivilegedUser.define_user_type(
	:All_Content,
	:privilege_sets	=> {
      :products   => [:all],
      :assets     => [:all],
      :valuelists => [:all],
      } )

PrivilegedUser.define_user_type(
	:Product_Content,
	:privilege_sets	=> {
      :products   => [:view, :edit, :delete],
      :assets 	  => [:view, :edit, :delete, :approve],
      } )

# The type given to accounts made through the public signup (AccountSignupController). It can view and edit
# its own customer details, and has no access to the admin modules.
PrivilegedUser.define_user_type(
	:Customer,
	:privilege_sets	=> {
      :customer   => [:view, :edit],
      } )


#=======================================================================================================================
#
#! SAS Extensions to ActiveController
#
#=======================================================================================================================

# The gw-standard_admin gem (a Rails engine) provides:
#   - GW::SasController: `include GW::SasController` in each admin module (it brings GW::SasControllerExtras)
#   - GW::SasReset: included into ActionController::Base, so any page can clear SAS sessions
#   - `sas_routes :admin_widgets` in config/routes.rb: each module's routes, with its record and form
#     in the URL (so each browser tab keeps its own record)
#   - the shared app/views/_sas partials (a partial of the same name in this app's app/views/_sas wins)


# StandardAdmin Config
#
# GW::SasController.configure do |config|
#   config.shared_partials_path  = "_sas/" # path inside /app/views/ (this app's, then the gem's)
#   config.controls_path          = "/sassets/controls/" # img widgets in /public path
#   config.records_per_page       = 50
#   config.list_view_sizes        = [10, 15, 20, 25, 40, 50] # the list size menu's choices (gem default)
#   config.owner_bypass_user_types = ['Administrator'] # may load any owner's acts_as_owned records (gem default)
# end



#=======================================================================================================================
#
#! SAS Extensions to ActiveView
#
#=======================================================================================================================

# From the gw-standard_admin gem. Not injected into Rails helper classes because it's useful to only
# views which need StandardAdmin: `include GW::SasHelper` in the helpers where it's needed.
# Use GW::SasFormBuilder with form_for :builder.


#=======================================================================================================================
#
# Applicaton Specifics
#
#=======================================================================================================================

# Send the signup and password reset emails. When false they are skipped (in development the
# "check your email" pages show a test link instead). The SMTP server is set in config/environments/.
ALLOW_MAILERS = true

# The public host of the site, used for the links in signup and password reset emails (AccountMailer).
SITE_DOMAIN = "www.example.com"
EMAIL_PROTOCOL = Rails.env.development? ? "http" : "https"
EMAIL_FOR_SUPPORT = "support@example.com"

# The development machine's LAN address. It is allowed to see the debug panel
# (ApplicationHelper#show_debug_panel?), and in development it is the host of the links in signup
# and password reset emails, so a link opened on another device on the LAN still works.
DEV_LAN_ADDRESS = "127.0.0.1"
