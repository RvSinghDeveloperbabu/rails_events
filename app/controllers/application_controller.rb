class ApplicationController < ActionController::Base
  include Clerk::Authenticatable

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user_email

  private

  def require_clerk_session!
    redirect_to clerk.sign_in_url, alert: "Please sign in to vote." unless clerk.session
  end

  def current_voter_id
    clerk.user&.id
  end

  def current_user_email
    return nil unless clerk.user

    clerk.user.email_addresses
      &.find { |address| address.id == clerk.user.primary_email_address_id }
      &.email_address
  end

  def command_bus
    Rails.configuration.command_bus
  end
end
