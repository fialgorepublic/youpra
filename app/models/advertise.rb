class Advertise < ApplicationRecord
  belongs_to :game
  belongs_to :plan
  has_one :payment
  mount_uploader :banner, AdvertiseBannerUploader
end
