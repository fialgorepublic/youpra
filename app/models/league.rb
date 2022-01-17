class League < ApplicationRecord
  has_many :preload_games, dependent: :restrict_with_error
  has_many :games, dependent: :restrict_with_error
  belongs_to :sport, optional: true
  default_scope -> { order(name: :asc) }
end
