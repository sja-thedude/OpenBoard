module Api
  module V1
    class BaseController < ActionController::Base
      include Pundit::Authorization

      skip_before_action :verify_authenticity_token
      before_action :require_login

      rescue_from Pundit::NotAuthorizedError do
        render json: { error: "forbidden" }, status: :forbidden
      end
      rescue_from ActiveRecord::RecordNotFound do
        render json: { error: "not_found" }, status: :not_found
      end

      private

      def require_login
        render json: { error: "unauthorized" }, status: :unauthorized unless user_signed_in?
      end

      def current_organization
        current_user&.organization
      end

      def pundit_user
        current_user
      end
    end
  end
end
