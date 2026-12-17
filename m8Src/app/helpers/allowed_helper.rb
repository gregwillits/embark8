module AllowedHelper

  def draw_pswd_info_for_pswd_reset

    passphrase_length		  = PrivilegedUser.configuration.passphrase_length
    pswd_min_length			  = PrivilegedUser.configuration.pswd_min_length
    pswd_requires_upper 	= PrivilegedUser.configuration.pswd_requires_upper
    pswd_requires_lower 	= PrivilegedUser.configuration.pswd_requires_lower
    pswd_requires_digit 	= PrivilegedUser.configuration.pswd_requires_digit
    pswd_requires_symbol 	= PrivilegedUser.configuration.pswd_requires_symbol

    gui_code = "<p class=\"MDSignupNotes\">"
    gui_code += "A password must be a minimum of #{pswd_min_length} characters, and must contain at least one character from each of the following sets: "
    gui_code += 'lower a-z, ' unless pswd_requires_lower.nil?
    gui_code += 'upper A-Z, ' unless pswd_requires_upper.nil?
    gui_code += 'digits 0-9, ' unless pswd_requires_digit.nil?
    gui_code += 'symbol from !@#$%^&amp;*-, ' unless pswd_requires_symbol.nil?
    gui_code.gsub!(/, $/,'')
    gui_code += ".</p>"

    gui_code += "<p class=\"MDSignupNotes\">"
    gui_code += "Alternatively, a passphrase can be used which must be at least #{passphrase_length} characters long, and there are no requirements to have particular characters."
    gui_code += ' Read our '
    gui_code += draw_help_link('password help', :passwords)
    gui_code += ' for more info.'
    gui_code += "</p>"

    return gui_code.html_safe
  end

end
