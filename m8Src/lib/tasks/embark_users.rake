#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Sets a user's password, creating the user first when there is no account for the email.
# The password is asked for at the prompt (not echoed), so it never lands in the shell history.
#
#   bin/rails embark:user EMAIL=someone@example.com
#   bin/rails embark:user EMAIL=someone@example.com FIRST=Pat LAST=Smith TYPE=Administrator
#
# A new user gets the user type's default privileges (TYPE defaults to Administrator), and
# is active right away. When FIRST or LAST is not given for a new user, it is asked for at the
# prompt. The password must meet the PrivilegedUser password rules.

require "io/console"


namespace :embark do

  desc "Create a user, or set an existing user's password (EMAIL=, and FIRST= LAST= TYPE= for a new user)"
  task user: :environment do

    email = ENV["EMAIL"].to_s.strip
    abort "Give the account with EMAIL=someone@example.com" if email.empty?

    pswd1 = $stdin.getpass("New password: ")
    pswd2 = $stdin.getpass("Same password again: ")

    account = PrivilegedUser.find_by(:login_email => PrivilegedUser.normalize_email(email))

    if account
      saved = account.renew_password(:pswd1 => pswd1, :pswd2 => pswd2, :pswd_hint => account.pswd_hint)
      abort "Not saved: #{account.errors.full_messages.join(' ')}" unless saved

      account.update_columns(:pswd_is_new => "N")
      puts "Password set for #{account.login_email}."
      next
    end

    first_name = ENV["FIRST"].to_s.strip
    first_name = ask_for("First name: ") if first_name.empty?
    last_name = ENV["LAST"].to_s.strip
    last_name = ask_for("Last name: ") if last_name.empty?

    account = PrivilegedUser.new(
      :first_name     => first_name,
      :last_name      => last_name,
      :login_email    => email,
      :user_type      => ENV.fetch("TYPE", "Administrator"),
      :terms_accepted => "1",
      :rcrd_status    => "Y",
      :pswd1          => pswd1,
      :pswd2          => pswd2)

    abort "Not saved: #{account.errors.full_messages.join(' ')}" unless account.save

    # The password is saved. Clear it so the saves below don't hash it again.
    account.pswd1 = nil
    account.pswd2 = nil

    account.flag_auth_as_completed
    account.flag_profile_as_completed
    account.create_default_privileges
    account.update_columns(:pswd_is_new => "N", :signup_confirmed => 1)

    puts "Created #{account.user_type} #{account.login_email}."
  end



  # Asks at the prompt, and returns the answer without surrounding spaces.
  #
  def ask_for(prompt)

    print prompt
    return $stdin.gets.to_s.strip
  end

end
