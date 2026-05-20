class Label < ApplicationRecord
  belongs_to :organization
  has_many :task_labels, dependent: :destroy
  has_many :tasks, through: :task_labels

  validates :name, presence: true
  validates :color, presence: true

  scope :ordered, -> { order(:name) }

  DEFAULT_COLOR = "#6366f1".freeze

  def text_color
    # Choose black/white text based on background luminance
    hex = color.to_s.delete("#")
    return "#ffffff" if hex.length != 6

    r, g, b = hex.scan(/../).map { |c| c.to_i(16) }
    luminance = (0.299 * r + 0.587 * g + 0.114 * b)
    luminance > 150 ? "#1f2937" : "#ffffff"
  end
end
