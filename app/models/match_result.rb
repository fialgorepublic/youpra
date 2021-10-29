class MatchResult < ApplicationRecord
	belongs_to :match
	has_many :type_three_details
	before_save :match_actual_result
	accepts_nested_attributes_for :match

	enum actual_result: {
		home: 1,
		draw: 2,
		away: 3
	}

	enum bat_first: {
		home_first: 1,
		away_first: 2
	}

	def match_actual_result
		return unless self.home_team.present? && self.away_team.present?

		if self.home_team > self.away_team
  		self.actual_result = "home"
  	elsif self.home_team < self.away_team
  		self.actual_result = "away"
  	elsif self.home_team == self.away_team
  		self.actual_result = "draw"
  	end
	end
end
