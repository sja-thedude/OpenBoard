class Task < ApplicationRecord
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }
  enum :status, { todo: 0, in_progress: 1, in_review: 2, done: 3 }

  belongs_to :column
  belongs_to :assignee, class_name: "User", optional: true
  has_one :board, through: :column
  has_one :project, through: :board

  has_many :comments, -> { order(:created_at) }, dependent: :destroy, inverse_of: :task
  has_many :task_labels, dependent: :destroy
  has_many :labels, through: :task_labels
  has_many :attachments, dependent: :destroy
  has_many :time_entries, dependent: :destroy
  has_many :activities, dependent: :destroy

  validates :title, presence: true

  scope :overdue, -> { where("tasks.due_date < ?", Date.current).where.not(status: :done) }
  scope :ordered, -> { order(:position) }

  PRIORITY_COLORS = {
    "low" => "bg-slate-100 text-slate-600",
    "medium" => "bg-sky-100 text-sky-700",
    "high" => "bg-amber-100 text-amber-700",
    "urgent" => "bg-rose-100 text-rose-700"
  }.freeze

  STATUS_COLORS = {
    "todo" => "bg-slate-100 text-slate-600",
    "in_progress" => "bg-blue-100 text-blue-700",
    "in_review" => "bg-purple-100 text-purple-700",
    "done" => "bg-emerald-100 text-emerald-700"
  }.freeze

  def organization
    project&.organization
  end

  def priority_color
    PRIORITY_COLORS[priority]
  end

  def status_color
    STATUS_COLORS[status]
  end

  def overdue?
    due_date.present? && due_date < Date.current && !done?
  end

  def total_hours
    time_entries.sum(:hours)
  end
end
