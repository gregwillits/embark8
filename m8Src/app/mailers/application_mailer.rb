class ApplicationMailer < ActionMailer::Base
  # The sender, as a friendly name and address ("Name <address>"), from this environment's
  # credentials (smtp: from:). The SMTP service must accept this address as a verified sender.
  default from: Rails.application.credentials.dig(:smtp, :from) || "Embark <no-reply@example.com>"
  layout "mailer"
end
