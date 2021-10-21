class Advertise < ApplicationRecord
  belongs_to :game
  belongs_to :plan
  has_one :payment, as: :paymentable
  mount_uploader :banner, AdvertiseBannerUploader
end
