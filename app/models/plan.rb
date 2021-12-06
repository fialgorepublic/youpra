class Plan < ApplicationRecord
	belongs_to :currency, optional: false
	has_many :advertises

	def total_charge(with_currency = false)
		charge = 0
		if price.present? && no_of_users.present?
			charge = price.to_f * no_of_users.to_f
		end
		charge.to_i
		with_currency.present? ? "#{self.currency&.name} #{charge.to_i}" : charge.to_i
	end
end
