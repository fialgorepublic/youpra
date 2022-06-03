class Prediction < ApplicationRecord
	before_save :default_values
	attr_accessor :home_diff, :away_diff, :combine_diff, :unique_point, :result_point,
								:closest_points, :total_points
	belongs_to :user
	belongs_to :match
	belongs_to :player_one, class_name: 'Player', optional: true, dependent: :destroy
	belongs_to :player_two, class_name: 'Player', optional: true, dependent: :destroy
	has_one :payment, as: :paymentable, dependent: :destroy
	accepts_nested_attributes_for :user

	enum predicted_result: {
		home: 1,
		draw: 2,
		away: 3
	}

	def predicted(home, away)
		if home > away
			self.predicted_result = "home"
		elsif home < away
			self.predicted_result = "away"
		elsif home == away
			self.predicted_result = "draw"
		end
	end

	private

	def default_values
		self.player_not_playing_email_sent = false if self.player_not_playing_email_sent.nil?
	end
end
