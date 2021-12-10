class GameDatatable < AjaxDatatablesRails::ActiveRecord
  extend Forwardable

  def_delegator :@view, :link_to
  def_delegator :@view, :dashboard_game_path

  def initialize(params, opts = {})
    @view = opts[:view_context]
    super
  end

  def view_columns
    # Declare strings in this format: ModelName.column_name
    # or in aliased_join_table.column_name format
    @view_columns ||= {
      date:        { source: 'Match.start_date' },
      id:          {source: 'Game.id'}, 
      sport:       {source: 'Sport.name'},
      game:        {source: 'Team.title', cond: :like, searchable: true, orderable: true},
      organizer_name: {source: 'User.name'},
      organizer_surname: {source: 'User.surname'},
      organizer_email: {source: 'User.email'},
      organizer_business_name: {source: 'User.business_name'},
      playing_for: {source: 'Game.playing_purpose'},
      currency: {source: 'Currency.name'},
      entry_fee: {source: 'Game.amount'},
      how_paid: {source: 'Game.pay_option'},
      prize_split: {source: 'Prize.split_type'},
      if_tie: {source: 'Prize.tie_type'},
      no_of_players: {source: 'Match.predictor'},
      show: {source: 'Game.id'}
    }
    
  end

  def data
    
    records.map do |record|
      {
        date:  record.matches.first.start_date,
        id: record.id,
        sport: record.sport.name,
        game: record.sport.sport_type == 3 ? record.league.name : "#{record.matches.first.home_team.title} vs #{record.matches.first.away_team.title}",
        organizer_name: record.organizer.name,
        organizer_surname: record.organizer.surname,
        organizer_email: record.organizer.email,
        organizer_business_name: record.organizer.business_name,
        playing_for: record.playing_purpose,
        currency: record&.currency&.name,
        entry_fee: record.amount,
        how_paid: record.pay_option,
        prize_split: record&.prize&.split_type,
        if_tie: record&.prize&.tie_type,
        show: link_to('Game Detail', dashboard_game_path(record)),
        no_of_players: record.matches.first.predictors.count,
        DT_RowId:   record.id
      }
    end
  end

  def get_raw_records
    Game.includes(:organizer, :currency, :prize, :sport, matches: [:home_team, :away_team]).references(:matches)
  end

end
