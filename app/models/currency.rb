class Currency < ApplicationRecord
  has_many :plans, dependent: :restrict_with_error
  has_many :games, dependent: :restrict_with_error

  def is_zar?
    self.name&.downcase == 'zar'
  end
end
