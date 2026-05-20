class Project < ApplicationRecord
  enum :status, { active: 0, archived: 1 }

  belongs_to :organization
  has_many :boards, dependent: :destroy
  has_many :activities, dependent: :destroy

  validates :name, presence: true

  scope :ordered, -> { order(:name) }

  after_create :create_default_board

  def tasks
    Task.joins(column: :board).where(boards: { project_id: id })
  end

  def progress
    total = tasks.count
    return 0 if total.zero?

    done = tasks.where(status: :done).count
    ((done.to_f / total) * 100).round
  end

  private

  def create_default_board
    boards.create!(name: "#{name} Board", board_type: :kanban)
  end
end
