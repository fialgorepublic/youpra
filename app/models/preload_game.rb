class PreloadGame < ApplicationRecord
	belongs_to :league, optional: true
	scope :comming_matches, -> { where(match_date: Date.today..Date.today+3.days) }
end
