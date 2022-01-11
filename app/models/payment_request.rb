class PaymentRequest < ApplicationRecord
  serialize :details, Hash
  belongs_to :pay_req_able, polymorphic: true
  has_one :payment, dependent: :restrict_with_error

  validates :order_id, presence: true, uniqueness: true

  enum request_for: {
    prediction: 0,
    advertise: 1,
    sponsor: 2
  }, _prefix: :request_source

  enum request_source: {
    yoco: 0,
    paypal: 1,
    eft: 2
  }, _prefix: :request_source
end
