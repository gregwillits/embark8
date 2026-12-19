#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Previews of the account emails, at http://localhost:3000/rails/mailers (development only).
# The codes here are samples; a real email carries a code made by gw-privileged_user.
#
class AccountMailerPreview < ActionMailer::Preview

  def confirm_account

    return AccountMailer.with(
      site_domain: "localhost:3000",
      signup_email: "new.member@example.com",
      signup_ack_code: "SampleSignupCode0001"
    ).confirm_account
  end



  def password_reset

    return AccountMailer.with(
      site_domain: "localhost:3000",
      account_email: "member@example.com",
      reset_code: "SampleResetCode00001"
    ).password_reset
  end

end
