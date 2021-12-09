class Plan < ApplicationRecord
  include Youpra::Helper
  belongs_to :currency, optional: false
  has_many :advertises

  def total_charge
    charge = 0.00
    if price.present? && no_of_users.present?
      charge = price * no_of_users
    end
    charge = charge.to_i if self.currency&.name == "ZAR"
    charge
  end

  def amount_with_currency(amount)
    "#{self.currency&.name} #{self.change_number_scale(amount)}"
  end

  def amount_with_currency_sym(amount)
    case self.currency&.name
    when "USD"
      "$ #{self.change_number_scale(amount)}"
    when "ZAR"
      "R #{self.change_number_scale(amount)}"
    else
      self.total_charge_with_currency
    end
  end
end
