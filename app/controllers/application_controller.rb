class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include Clerk::Authenticatable
  helper_method :current_clerk_user

  private

  def require_clerk_session!
    redirect_to clerk.sign_in_url, allow_other_host: true unless clerk.session
  end

  def current_clerk_user
    return nil unless clerk.session

    clerk.user
  end
end
