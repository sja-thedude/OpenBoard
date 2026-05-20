class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable

  enum :role, { admin: 0, manager: 1, member: 2 }

  belongs_to :organization, optional: true
  has_one_attached :avatar

  has_many :assigned_tasks, class_name: "Task", foreign_key: :assignee_id, dependent: :nullify, inverse_of: :assignee
  has_many :comments, dependent: :destroy
  has_many :attachments, dependent: :destroy
  has_many :time_entries, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :activities, dependent: :destroy

  validates :name, presence: true

  scope :ordered, -> { order(:name) }

  AVATAR_COLORS = %w[
    bg-rose-500 bg-pink-500 bg-fuchsia-500 bg-purple-500 bg-violet-500
    bg-indigo-500 bg-blue-500 bg-sky-500 bg-cyan-500 bg-teal-500
    bg-emerald-500 bg-green-500 bg-amber-500 bg-orange-500
  ].freeze

  def display_name
    name.presence || email.split("@").first
  end

  def initials
    parts = display_name.split(/\s+/)
    (parts.length >= 2 ? parts.first(2).map { |p| p[0] } : [ display_name[0, 2] ]).join.upcase
  end

  def avatar_color
    AVATAR_COLORS[id.to_i % AVATAR_COLORS.length]
  end

  def can_manage?
    admin? || manager?
  end

  def unread_notifications_count
    notifications.unread.count
  end
end
