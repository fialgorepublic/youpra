class Plan < ApplicationRecord
	belongs_to :currency, optional: false
	has_many :advertises

	def total_charge(with_currency = false)
		charge = 0.00
		if price.present? && no_of_users.present?
			charge = price * no_of_users
		end
		charge = charge.to_i if self.currency&.name == "ZAR"
		with_currency.present? ? "#{self.currency&.name} #{'%.2f' % charge}" : charge
	end
end
