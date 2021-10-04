class PreloadGame < ApplicationRecord
	scope :comming_matches, -> { where(match_date: Date.today..Date.today+3.days) }
end
