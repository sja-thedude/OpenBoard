class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :project, optional: true
  belongs_to :task, optional: true

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }

  ICONS = {
    "created" => "✨",
    "updated" => "✏️",
    "moved" => "↔️",
    "commented" => "💬",
    "assigned" => "👤",
    "completed" => "✅",
    "logged_time" => "⏱️",
    "attached" => "📎",
    "archived" => "📦"
  }.freeze

  def icon
    ICONS[action] || "•"
  end
end
