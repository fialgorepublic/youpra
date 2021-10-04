class Team < ApplicationRecord
	has_one :match, foreign_key: :home_team_id , class_name: "Match"
	has_one :match, foreign_key: :away_team_id , class_name: "Match"
	has_one_attached :logo
end
