class Notification < ApplicationRecord
  belongs_to :user

  validates :message, presence: true

  scope :unread, -> { where(read: false) }
  scope :recent, -> { order(created_at: :desc) }

  after_create_commit :broadcast_to_user

  def mark_as_read!
    update!(read: true) unless read?
  end

  private

  def broadcast_to_user
    NotificationsChannel.broadcast_to(
      user,
      {
        id: id,
        message: message,
        link: link,
        unread_count: user.notifications.unread.count,
        created_at: created_at.strftime("%b %-d, %H:%M")
      }
    )
  end
end
