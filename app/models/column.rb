class Column < ApplicationRecord
  belongs_to :board
  has_many :tasks, -> { order(:position) }, dependent: :destroy, inverse_of: :column

  delegate :organization, to: :board

  validates :name, presence: true

  scope :ordered, -> { order(:position) }

  def reorder_tasks!(ordered_task_ids)
    ordered_task_ids.each_with_index do |task_id, index|
      tasks.where(id: task_id).update_all(position: index)
    end
  end
end
