class AdvertisePaypalOrder < ApplicationRecord
  serialize :order_details, Hash
  serialize :advertise_details, Hash
  # belongs_to :game, optional: false
  # has_one :payment, dependent: :restrict_with_error
  validates :order_id, presence: true, uniqueness: true
end
