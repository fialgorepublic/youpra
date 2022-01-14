class AdvertiseBanner < ApplicationRecord
  mount_uploader :banner, LogoUploader
  scope :dynamic_banner, -> { status_active.order("RANDOM()").first }
  validates :name, presence: true
  validates :banner, presence: true
  validates :status, presence: true

  enum status: {
    in_active: 0,
    active: 1
  }, _prefix: true
end
