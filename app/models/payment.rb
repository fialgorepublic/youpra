class Payment < ApplicationRecord
  serialize :yoco_detail
  belongs_to :paymentable, optional: true, polymorphic: true
  belongs_to :paypal_checkout_request, optional: true
  belongs_to :advertise_paypal_order, optional: true
end
