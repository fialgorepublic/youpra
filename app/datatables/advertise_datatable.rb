class AdvertiseDatatable < AjaxDatatablesRails::ActiveRecord
  extend Forwardable

  def_delegator :@view, :link_to
  def_delegator :@view, :edit_dashboard_manage_advertise_path

  def initialize(params, opts = {})
    @view = opts[:view_context]
    super
  end

  def view_columns
    # Declare strings in this format: ModelName.column_name
    # or in aliased_join_table.column_name format
    @view_columns ||= {
      date: { source: "Match.start_date", searchable: true },
      id: { source: "Game.id", searchable: true },
      sport: { source: "Sport.name", searchable: true },
      game: { source: "Team.title", searchable: true },
      organizer_name: { source: "User.name", searchable: true },
      organizer_surname: { source: "User.surname", searchable: true },
      organizer_email: { source: "User.email", searchable: true },
      organizer_business_name: { source: "User.business_name", searchable: true },
      playing_for: { source: "Game.playing_purpose", searchable: true },
      currency: { source: "Currency.name", searchable: true },
      entry_fee: { source: "Game.amount", searchable: true },
      how_paid: { source: "Game.pay_option", searchable: true },
      prize_split: { source: "Prize.split_type", searchable: true },
      if_tie: { source: "Prize.tie_type", searchable: true },
      no_of_players: { source: "Match.predictor", searchable: false },
      show: { source: "Game.id", searchable: false },
    }
  end

  def data
    records.map do |record|
      {
        date: record.matches&.first&.start_date,
        id: record.id,
        sport: record.sport&.name,
        game: record.sport&.sport_type == 3 ? record.league&.name : "#{record.matches&.first&.home_team&.title} vs #{record.matches&.first&.away_team&.title}",
        organizer_name: record.organizer&.name,
        organizer_surname: record.organizer&.surname,
        organizer_email: record.organizer&.email,
        organizer_business_name: record.organizer&.business_name,
        playing_for: record.playing_purpose,
        currency: record.currency&.name,
        entry_fee: record.amount,
        how_paid: record.pay_option,
        prize_split: record.prize&.split_type,
        if_tie: record.prize&.tie_type,
        show: link_to("Advertise", edit_dashboard_manage_advertise_path(record), data: {turbolinks: false}),
        no_of_players: record.matches&.first&.predictions&.count,
        DT_RowId: record.id,
      }
    end
  end

  def get_raw_records
    if params[:current_user].present?
      Game.organizer_advertises(params[:current_user])
    else
      Game.game_without_advertise
    end
  end
end
