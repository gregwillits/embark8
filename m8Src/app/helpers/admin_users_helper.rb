module AdminUsersHelper

  include GW::SasHelper


  def draw_user_instructions_for_passwords

    passphrase_length		  = PrivilegedUser.configuration.passphrase_length
    pswd_min_length			  = PrivilegedUser.configuration.pswd_min_length
    pswd_requires_upper 	= PrivilegedUser.configuration.pswd_requires_upper
    pswd_requires_lower 	= PrivilegedUser.configuration.pswd_requires_lower
    pswd_requires_digit 	= PrivilegedUser.configuration.pswd_requires_digit
    pswd_requires_symbol 	= PrivilegedUser.configuration.pswd_requires_symbol

    gui_code  = "A password must be a minimum of #{pswd_min_length} characters, and must contain at least one character from each the following sets: "
    gui_code += 'lower a-z, ' unless pswd_requires_lower.nil?
    gui_code += 'upper A-Z, ' unless pswd_requires_upper.nil?
    gui_code += 'digits 0-9, ' unless pswd_requires_digit.nil?
    gui_code += 'symbol from !@#$%^&amp;*, ' unless pswd_requires_symbol.nil?
    gui_code.gsub!(/, $/,'')
    gui_code += ". A passphrase must be at least #{passphrase_length} characters long, and there are no requirements to have particular characters."
    gui_code += ' Read our '
    gui_code += draw_help_link('password help', :passwords)
    gui_code += ' for more info.'

    return gui_code.html_safe
  end


  def draw_user_help_for_passwords

    gui_code  = '<h4>Passwords</h4>'
    gui_code += '<p>For the security of your account, we utilize strong password rules.</p>'
    gui_code += '<p>You can use a password or a passphrase. A <span class="bold">password</span> is what most people are accustomed to using now. A short set of characters with no spaces. If you wish to use a password, it must be at least 8 characters, must contain both upper and lower case letters, and at least one numeral. An example of an acceptable password would be <span class="mono1">qwertY88</span>, or <span class="mono1">Qwertyu1</span>. It is best to not use real words.</p>'
    gui_code += '<p>A <span class="bold">passphrase</span> is very similar to a password, but in many ways is easier to use as it is generally much longer than a password but can be real words with spaces. Some people find these easier to remember, and yet they still remain difficult to guess. People often find a phrase from a book or song, but it is best to not pick something very common which might be easily guessed, and it is still best to add some variety such as numbers or symbols. This would be an acceptable example of a passphrase: <span class="mono1">Bill and Bob my 2 cousins live 3 blocks apart</span>.</p>'
    return gui_code.html_safe
  end


  def draw_user_help_for_bulk_updates

    gui_code  = '<h4>Bulk Updates</h4>'
    gui_code += '<p>Bulk updates make changes to every user within the selected User Type.</p>'
    gui_code += '<p>A typical usage of Bulk Updates is to enable a new privilege for all users of a user type which has been added to the software as a new feature. Likewise, a privilege which has been removed would be a suitable reason to disable a privilege with Bulk Updates.</p>'
    gui_code += '<p>Using Bulk Updates would also make sense if there have been a policy change which affects all users ofa certain type.</p>'
    gui_code += '<p>If you have a scenario where most users need to have a privilege changed, but some users will need the opposite setting, use Bulk Updates to change all users, then open each user separately which needs that setting altered.</p>'
    gui_code += '<p>( ) Enable ( ) Disable ( ) No Change</p>'
    gui_code += '<p>Any privilege marked as Enable will be enabled for every user of the User Type selected in the Bulk Users form.</p>'
    gui_code += '<p>Any privilege marked as Disable will be disabled for every user of the User Type selected in the Bulk Users form.</p>'
    gui_code += '<p>Any privilege marked as No Change will be left untouched (so some users may continue to have that privilege enabled or disabled exactly as they were set before doing the bulk update).</p>'
    return gui_code.html_safe
  end


  def draw_user_records_popup

    # ::ToDo:: Experimental UI Records Nav Popup
    # This popup menu is really only useful when the records list has been searched, and there's only "some" records.
    # The intent is for UIs where a search is done in order to modify a set of X records.
    # A popup with 250 items is useless. So, we might want to modify this to create "skip to" entries of no more than
    # 20 entries or so. Divide the total found count by 20 and create 20 intermediate jumps.

    records = PrivilegedUser.query_with(params[:sas_search_args]).select(:first_name, :last_name).reorder(:last_name, :first_name)

    gui_code = ''
    offset = 0
    records.each do |record|
      gui_code += '<li><a href="'
      gui_code += @sas_action_url
      gui_code += "?sasActionJumpRecord=#{offset}&records_nav_offset=#{offset}\""
      gui_code += ">#{record.first_name} #{record.last_name}</a></li>"
      offset += 1
    end

    @records_max_offset = offset

    return gui_code.html_safe
  end
end
