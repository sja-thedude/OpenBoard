class NotificationsController < ApplicationController
  def index
    @notifications = policy_scope(Notification).recent.limit(50)
  end

  def read
    @notification = current_user.notifications.find(params[:id])
    authorize @notification
    @notification.mark_as_read!
    redirect_to(@notification.link.presence || notifications_path)
  end

  def read_all
    current_user.notifications.unread.update_all(read: true)
    redirect_back fallback_location: notifications_path, notice: "All notifications marked as read."
  end
end
