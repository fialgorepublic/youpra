class PreloadGame < ApplicationRecord
  attr_accessor :local_time_zone_dmc # local time zone during match create.
  mount_uploader :home_team_logo, LogoUploader
  mount_uploader :away_team_logo, LogoUploader
  after_save :update_title
  belongs_to :league, optional: true
  belongs_to :sport, optional: true
  has_many :players, dependent: :destroy
  has_many :games, dependent: :restrict_with_error

  accepts_nested_attributes_for :league
  accepts_nested_attributes_for :players

  scope :comming_matches_dates, -> { where(status: 0).where("match_time >= ?", DateTime.current).distinct(:match_date).order(:match_date).limit(60).pluck(:match_date) }
  scope :comming_matches, -> { where(status: 0).where(match_date: comming_matches_dates).where.not(sport_id: nil, league_id: nil).where("match_time >= ?", DateTime.current).order(:match_time) }

  enum status: {
    published: 0,
    unpublished: 1,
  }, _prefix: true

  def destroy
    self.games.count > 0 ? self : super
  end

  def update_title
    t = fetch_title
    update_column(:title, t) if t.present?
  end

  def fetch_title
    t = nil
    if (1..2).include?(self.sport&.sport_type)
      t = "#{self.home_team} VS #{self.away_team}"
    elsif self.sport&.sport_type == 3
      t = self.title.present? ? self.title : self.league&.name
    end
    t
  end
end
