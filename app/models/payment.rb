class Payment < ApplicationRecord
  serialize :yoco_detail
  belongs_to :paymentable, optional: true, polymorphic: true
end
