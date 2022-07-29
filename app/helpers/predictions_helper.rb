module PredictionsHelper
	def other_prize(match)
		prize = match.game.other_contribution
		match.game.sponsored_game? ?   prize : "#{match.predictions.count > 0 ? match.predictions.count - 1 : 0}x " + prize
	end 
end
