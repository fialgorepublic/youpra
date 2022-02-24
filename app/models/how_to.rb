class HowTo < ApplicationRecord
  belongs_to :how_to_category, optional: false

  validates :title, presence: true, length: { maximum: 85 }
  validates :video_url, presence: true, format: { with: URI::regexp }
  validates :sort_order, presence: true, numericality: { greater_than: 0, only_integer: true }
end
