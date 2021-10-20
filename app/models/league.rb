class League < ApplicationRecord
  has_many :preload_games, dependent: :restrict_with_error
  has_many :games, dependent: :restrict_with_error
end
