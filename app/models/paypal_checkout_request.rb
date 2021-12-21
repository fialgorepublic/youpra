class PaypalCheckoutRequest < ApplicationRecord
  serialize :prediction_detail, Hash
  serialize :checkout_request_detail, Hash
  # belongs_to :match, optional: false
  validates :order_id, presence: true, uniqueness: true
  validates :predictor_email, presence: true
end
