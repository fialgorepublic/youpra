class BankDetail < ApplicationRecord
  belongs_to :user, optional: true
end
