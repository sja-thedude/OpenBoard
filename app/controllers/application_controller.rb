class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :require_organization
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :current_organization

  private

  def current_organization
    current_user&.organization
  end

  # Pundit scopes default to the current organization where relevant.
  def pundit_user
    current_user
  end

  def require_organization
    return unless user_signed_in?
    return if current_organization.present?
    return if devise_controller?

    redirect_to new_user_registration_path, alert: "Please set up your organization to continue."
  end

  def user_not_authorized
    respond_to do |format|
      format.html { redirect_back fallback_location: root_path, alert: "You are not authorized to perform this action." }
      format.json { render json: { error: "not_authorized" }, status: :forbidden }
      format.turbo_stream { redirect_back fallback_location: root_path, alert: "You are not authorized to perform this action." }
    end
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name, :organization_name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :name, :avatar ])
  end

  def log_activity(action:, description:, project: nil, task: nil)
    Activity.create(
      action: action,
      description: description,
      user: current_user,
      project: project || task&.project,
      task: task
    )
  end

  def notify(recipient, message:, link: nil)
    return if recipient.blank? || recipient == current_user

    recipient.notifications.create(message: message, link: link)
  end
end
