class Advertise < ApplicationRecord
  belongs_to :game
  belongs_to :plan
  mount_uploader :banner, AdvertiseBannerUploader
end
