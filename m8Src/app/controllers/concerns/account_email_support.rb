#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Shared by SignupController and AllowedController, which both send an email with a one time code
# (signup confirmation, password reset). Modeled on nwWeb's AccountController.
#
module AccountEmailSupport

  extend ActiveSupport::Concern

  # What a visitor sees when the email server could not send a signup or reset message.
  # The actual reason is logged, not shown.
  #
  MAIL_NOT_SENT = "Our follow up email failed. Please try again in a few minutes."


  private

  # Runs the block, then waits until `seconds` have passed since `started_at` (if they have not already).
  # The wait also happens if the block returns early or raises. The response is not sent until the
  # action ends, so the wait is seen by the visitor. This keeps a request for an address with an
  # account (which sends an email) and one without (which sends nothing) taking the same time.
  #
  def with_minimum_response_time(started_at, seconds)

    yield
  ensure
    remaining = seconds - (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at)
    sleep(remaining) if remaining > 0
  end


  # The host used for the links in signup and reset emails. In development it is the host and port
  # the request came in on. Elsewhere it is always SITE_DOMAIN, never the request's Host header,
  # which a visitor could set to their own server to capture the code from the link.
  #
  def email_site_domain

    return request.host_with_port if Rails.env.development?
    return SITE_DOMAIN
  end


  # Records why a signup or reset email was not sent.
  #
  def log_mail_failure(error)

    $global_log.basic("account email not sent : #{action_name} : #{error.class} : #{error.message}")
    logger.error("account email not sent : #{action_name} : #{error.class} : #{error.message}")
    return nil
  end

end
