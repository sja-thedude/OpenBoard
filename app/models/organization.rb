class Organization < ApplicationRecord
  enum :plan, { free: 0, pro: 1, enterprise: 2 }

  has_many :users, dependent: :nullify
  has_many :projects, dependent: :destroy
  has_many :labels, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9\-]+\z/, message: "only lowercase letters, numbers and dashes" }

  before_validation :generate_slug, on: :create

  def boards
    Board.joins(:project).where(projects: { organization_id: id })
  end

  def tasks
    Task.joins(column: { board: :project }).where(projects: { organization_id: id })
  end

  def comments
    Comment.joins(task: { column: { board: :project } }).where(projects: { organization_id: id })
  end

  def plan_label
    plan.to_s.humanize
  end

  private

  def generate_slug
    return if slug.present?

    base = name.to_s.parameterize
    candidate = base.presence || "org"
    suffix = 1
    while Organization.exists?(slug: candidate)
      suffix += 1
      candidate = "#{base}-#{suffix}"
    end
    self.slug = candidate
  end
end
