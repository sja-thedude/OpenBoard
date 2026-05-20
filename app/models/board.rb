class Board < ApplicationRecord
  enum :board_type, { kanban: 0, list: 1 }

  belongs_to :project
  has_many :columns, -> { order(:position) }, dependent: :destroy, inverse_of: :board
  has_many :tasks, through: :columns

  delegate :organization, to: :project

  validates :name, presence: true

  after_create :create_default_columns

  DEFAULT_COLUMNS = [ "To Do", "In Progress", "In Review", "Done" ].freeze

  private

  def create_default_columns
    DEFAULT_COLUMNS.each_with_index do |name, index|
      columns.create!(name: name, position: index)
    end
  end
end
