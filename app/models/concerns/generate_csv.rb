module GenerateCSV
  extend ActiveSupport::Concern
  class_methods do
    def generate_csv
      attributes = ['Date', 'Game ID', 'Sport', 'Game', 'Organizer Name', 'Organizer Surname', 'Organizer Email', 'Organizer Business Name','Playing For', 'Currency', 'Entry Fee', 'No Of Players', 'How Paid', 'Split Prize', 'If Tie']
      CSV.generate(headers: true) do |csv|
        csv << attributes
        all.each do |game|
          sport = game.sport&.name,
          team_name = game.sport&.sport_type == 3 ? game.league&.name : "#{game.matches&.first&.home_team&.title} vs #{game.matches&.first&.away_team&.title}",
          organizer_name = game.organizer&.name,
          organizer_surname = game.organizer&.surname,
          organizer_email = game.organizer&.email,
          organizer_business_name = game.organizer&.business_name,
          playing_for = game.playing_purpose,
          currency = game.currency&.name,
          entry_fee = game.amount,
          no_of_players = game.matches&.first&.predictions&.count || 0,
          how_paid = game.pay_option,
          prize_split = game.prize&.split_type,
          if_tie = game.prize&.tie_type,
          date_of_match = game.matches&.first&.start_date,
          id_of_game = game.id&.to_s
          csv << [date_of_match, id_of_game, sport[0], team_name, organizer_name, organizer_surname, organizer_email, organizer_business_name, playing_for, currency, entry_fee, no_of_players, how_paid, prize_split, if_tie]
        end
      end
    end
  end
end

