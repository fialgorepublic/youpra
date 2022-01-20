class League < ApplicationRecord
  has_many :preload_games, dependent: :restrict_with_error
  has_many :games, dependent: :restrict_with_error
  belongs_to :sport, optional: true
  belongs_to :country, optional: true
  default_scope -> { order(name: :asc) }
  scope :preload_leagues, -> { includes(:country).joins(:preload_games).where(preload_games: { match_time: DateTime.current..Float::INFINITY }).distinct.where.not(name: '') }

  def name_with_country_name
    (self.country&.name.present? && "#{self.country&.name}: #{self.name}") || self.name
  end
end
