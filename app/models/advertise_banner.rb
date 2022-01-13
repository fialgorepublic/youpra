class AdvertiseBanner < ApplicationRecord
  mount_uploader :banner, LogoUploader
  scope :dynamic_banner, -> { order("RANDOM()").first }
  validates :name, presence: true
  validates :banner, presence: true
end
