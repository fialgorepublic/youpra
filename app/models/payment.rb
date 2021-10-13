class Payment < ApplicationRecord
  serialize :yoco_detail
  belongs_to :advertise, optional: true
end
