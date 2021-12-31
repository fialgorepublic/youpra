class Advertise < ApplicationRecord
  belongs_to :game
  belongs_to :plan
  belongs_to :advertiser, class_name: "User", optional: true
  has_one :payment, as: :paymentable
  mount_uploader :banner, AdvertiseBannerUploader
end
