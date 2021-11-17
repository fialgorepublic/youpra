class Plan < ApplicationRecord
	has_many :advertises

	def total_charge
		charge = 0
		if price.present? && no_of_users.present?
			charge =  price.to_f * no_of_users.to_f
		end
		charge.to_i
	end
end
