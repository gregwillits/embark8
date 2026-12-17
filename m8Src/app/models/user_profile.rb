#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# The app's user profile. The gw-privileged_user gem gives every PrivilegedUser one profile
# (`user.profile`): it creates it with the user and destroys it with the user.
# Other than the standard GW columns, the user_profiles columns are specific to the app.


class UserProfile < ApplicationRecord

  self.table_name  	= 'user_profiles'
  self.primary_key  = 'rcrd_id'
  id_as_random_string # GW gem
  acts_as_pessimistic if self.respond_to?(:acts_as_pessimistic, true) # GW gem

  belongs_to :privileged_user, :foreign_key => 'user_id'

  before_create	:my_before_create



  #============================================================================================
  #
  #! - Private API
  #! -
  #============================================================================================
  private


  def my_before_create

    make_unique_random_id # GW gem
    self.rcrd_status = 'Y'
  end

end
