class Song < ApplicationRecord
  has_one_attached :file

  validates :title, :artist, :media_type, presence: true
  validates :media_type, inclusion: { in: %w[audio video] }
end
