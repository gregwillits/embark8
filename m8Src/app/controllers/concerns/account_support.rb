#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Shared by the three account controllers: AccountAccessController (login, logout),
# AccountSignupController and AccountPasswordController. The signup and password reset pages
# send an email with a one time code; all three have rate limits.
#
module AccountSupport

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


  # The host used for the links in signup and reset emails. In development it is DEV_LAN_ADDRESS and
  # the request's port, so a link opened on another device on the LAN still works. Elsewhere it is
  # always SITE_DOMAIN, never the request's Host header, which a visitor could set to their own
  # server to capture the code from the link.
  #
  def email_site_domain

    return "#{DEV_LAN_ADDRESS}:#{request.port}" if Rails.env.development?
    return SITE_DOMAIN
  end


  # Records why a signup or reset email was not sent.
  #
  def log_mail_failure(error)

    $global_log.basic("account email not sent : #{action_name} : #{error.class} : #{error.message}")
    logger.error("account email not sent : #{action_name} : #{error.class} : #{error.message}")
    return nil
  end


  # What a visitor sees when one of a controller's rate limits is exceeded. It is the same whichever
  # limit was hit, and it does not say whether an email address has an account. Each controller
  # defines `rate_limited_back_path` and `rate_limited_back_label`, for the link back to its form.
  #
  def rate_limited_response

    $global_log.basic("rate limited : #{controller_name}##{action_name} from #{request.remote_ip}")

    @current_page.title = 'Too Many Attempts'
    @back_path = rate_limited_back_path
    @back_label = rate_limited_back_label

    render 'account_shared/rate_limited', :status => :too_many_requests
    return nil
  end

end
