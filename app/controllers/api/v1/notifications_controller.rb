module Api
  module V1
    class NotificationsController < BaseController
      def index
        notifications = current_user.notifications.recent.limit(50)
        render json: {
          unread_count: current_user.notifications.unread.count,
          notifications: notifications.map do |n|
            { id: n.id, message: n.message, link: n.link, read: n.read, created_at: n.created_at }
          end
        }
      end
    end
  end
end
