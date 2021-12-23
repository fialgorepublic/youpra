class AdvertiseBanner < ApplicationRecord
  mount_uploader :banner, LogoUploader
  scope :dynamic_banner, -> { order("RANDOM()").first }
end
