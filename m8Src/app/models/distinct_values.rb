#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

#-----------------------------------------------------------------------------------------------------------------------
# Value lists used in more than one place
#
# This class centralizes the value lists the UI needs (for <select> popups, radio buttons and the like).
# If a list is needed in more than one place, put a method here. If only one controller needs it,
# call GW::ValueLists there directly.
#
# Lists come from GW::ValueLists (the gw-value_lists gem), by category and list name:
# ```
#   GW::ValueLists.options_for(:usersAdmin, :userType)   #=> [["Administrator", "Administrator"], ...]
# ```
# - The category is either rows of the value_lists table (managed in the ValueLists admin), or the file
#   app/configs/valuelists_CATEGORY.cnfg. The database is searched first.
# - Each list has :options ([label, value] pairs) and :values. `options_for` returns the :options.
# - A missing category or list is logged and returns [] (never an error).
# - Lists are cached in Rails.cache. Saving a list in the admin clears its category; after editing a
#   .cnfg file, run GW::ValueLists.clear(:category) or Rails.cache.clear.
#
# So, at the high level, controller code uses `DistinctValues.options_for(...)` or a named method here,
# and the lists live in either a .cnfg file or the ValueList and ValueListOption tables.
#
#-----------------------------------------------------------------------------------------------------------------------
# Application Model Customizations
#
# For any application-specific Model you need to get distinct values from, write a method in that model
# to do the query, and return a simple array of those values. Like this
# (where ".get_distinct_" is a convention to remind you that this is for DistinctValues):
#
#	def self.get_distinct_branches
#		return self.distinct.order(:branch_name).pluck(:branch_name)
#	end
#
# Then, in this class, convert that array into the [[label, value], [label, value]] structure the
# draw_xxxx helpers use, with the Array extension from gw-extensions:
#
#	def self.our_branches
#		return convert_records_to_value_list(Branches.get_distinct_branches)
#	end
#
#-----------------------------------------------------------------------------------------------------------------------


class DistinctValues


  #============================================================================================
  #
  #! - Public API
  #! -
  #============================================================================================


  # The [label, value] options of any value list.
  #
  def self.options_for(category, list_name)

    return GW::ValueLists.options_for(category, list_name)
  end


  #--------------------------------------------------------------------------------------------
  #
  #! - Users
  #
  #--------------------------------------------------------------------------------------------

  def self.site_user_types

    return GW::ValueLists.options_for(:usersAdmin, :userType)
  end


  #--------------------------------------------------------------------------------------------
  #
  #! - General
  #
  #--------------------------------------------------------------------------------------------

  def self.basic_ops_short

    return GW::ValueLists.options_for(:genl, :srchOpBasicShort)
  end


  def self.yes_no_long_short

    return GW::ValueLists.options_for(:genl, :yesNoLongShort)
  end


  # Converts a plain list of values to [[value, value], ...] options. Options that are already
  # [label, value] pairs are returned as they are.
  #
  def self.convert_records_to_value_list(distinct_values)

    return [] unless distinct_values
    return distinct_values if distinct_values[0].is_a?(Array)
    return distinct_values.to_value_list
  end

end
