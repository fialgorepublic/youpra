class League < ApplicationRecord
  has_many :preload_games, dependent: :destroy
end
