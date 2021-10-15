class PreloadGame < ApplicationRecord
  belongs_to :league, optional: true
  belongs_to :sport, optional: true
  scope :comming_matches_dates, -> { where("match_date >= ?", Date.today).distinct(:match_date).order(:match_date).limit(3).pluck(:match_date) }
  scope :comming_matches, -> { where(match_date: comming_matches_dates) }
end
