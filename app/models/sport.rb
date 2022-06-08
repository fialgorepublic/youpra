class Sport < ApplicationRecord
  mount_uploader :image, SportImageUploader

  has_many :preload_games, dependent: :restrict_with_error
  has_many :games, dependent: :restrict_with_error
  has_many :leagues, dependent: :restrict_with_error
  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :sport_type, presence: true

  scope :sorted, -> { order(sort_order: :asc) }

  # One Game Prediction -> Create Own Game Sports
  scope :ogp_cog_sports, -> { sorted.where("short_name != 'f1-schedule' OR short_name IS NULL") }
end
