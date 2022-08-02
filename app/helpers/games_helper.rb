module GamesHelper
  def prize_claim_instruction(match)
    match.game.collect_from_sponsor.present? ? match.game.collect_from_sponsor : ""
  end
end
