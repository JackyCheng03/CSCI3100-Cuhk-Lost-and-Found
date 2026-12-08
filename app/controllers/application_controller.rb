class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :logged_in?, :staff?, :student?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def staff?
    logged_in? && current_user.staff?
  end

  def student?
    logged_in? && current_user.student?
  end

  def require_login
    unless logged_in?
      flash[:alert] = "Please log in first to continue."
      redirect_to login_path
    end
  end

  def require_staff
    unless staff?
      flash[:alert] = "Access restricted to authorized facility staff."
      redirect_to root_path
    end
  end
end
