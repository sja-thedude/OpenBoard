class TaskLabel < ApplicationRecord
  belongs_to :task
  belongs_to :label

  delegate :organization, to: :task

  validates :task_id, uniqueness: { scope: :label_id }
end
