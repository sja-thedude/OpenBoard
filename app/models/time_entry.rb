class TimeEntry < ApplicationRecord
  belongs_to :task
  belongs_to :user

  delegate :organization, to: :task

  validates :hours, numericality: { greater_than: 0 }
  validates :date, presence: true

  scope :ordered, -> { order(date: :desc, created_at: :desc) }

  before_validation :default_date, on: :create

  private

  def default_date
    self.date ||= Date.current
  end
end
