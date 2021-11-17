class PreloadGame < ApplicationRecord
  mount_uploader :home_team_logo, LogoUploader
  mount_uploader :away_team_logo, LogoUploader

  belongs_to :league, optional: true
  belongs_to :sport, optional: true
  scope :comming_matches_dates, -> { where("match_time >= ?", DateTime.now).distinct(:match_date).order(:match_date).limit(30).pluck(:match_date) }
  scope :comming_matches, -> { joins(:league).where(match_date: comming_matches_dates).where("match_time >= ?", DateTime.now) }
end
