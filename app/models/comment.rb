class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :task

  delegate :organization, to: :task

  validates :body, presence: true

  scope :ordered, -> { order(:created_at) }
end
