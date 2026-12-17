#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# The signup confirmation and password reset emails. Each holds a link with a one time code.
#
# The SMTP server and its login are set in config/environments/production.rb (from Rails
# credentials), not here, so no password is kept in the source.
#
class AccountMailer < ApplicationMailer

  default from: "Embark <no-reply@example.com>"
  layout 'mailer'


  def confirm_account

    @site_domain = params[:site_domain]
    @signup_email = params[:signup_email]
    @signup_ack_code = params[:signup_ack_code]
    @signup_time_limit = PrivilegedUser.configuration.signup_limit_hours

    return mail(
      to: @signup_email,
      subject: 'Embark new account confirmation')
  end


  def password_reset

    @site_domain = params[:site_domain]
    @account_email = params[:account_email]
    @reset_code = params[:reset_code]
    @reset_time_limit = PrivilegedUser.configuration.reset_limit_minutes

    return mail(
      to: @account_email,
      subject: 'Embark password reset')
  end

end
