class Payment < ApplicationRecord
  # serialize :yoco_detail
  belongs_to :paymentable, optional: false, polymorphic: true
  belongs_to :payment_request, optional: false, dependent: :destroy
  # belongs_to :paypal_checkout_request, optional: true
  # belongs_to :advertise_paypal_order, optional: true
  validates :payment_status, presence: true

  enum payment_status: {
    unpaid: 0,
    paid: 1
  }, _prefix: :payment_status
end
