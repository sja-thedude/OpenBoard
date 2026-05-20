class Attachment < ApplicationRecord
  belongs_to :task
  belongs_to :user

  has_one_attached :file

  delegate :organization, to: :task

  validates :file, presence: true

  def image?
    file.attached? && file.content_type.to_s.start_with?("image/")
  end

  def filename
    file.attached? ? file.filename.to_s : "file"
  end

  def byte_size
    file.attached? ? file.byte_size : 0
  end
end
