class PreloadGameDatatable < AjaxDatatablesRails::ActiveRecord
  extend Forwardable

  def initialize(params, opts = {})
    @view = opts[:view_context]
    super
  end

  def view_columns
    @view_columns ||= {
      id: { source: 'PreloadGame.id' },
      match_time: { source: 'PreloadGame.match_time', searchable: true },
      sport: { source: 'Sport.name', searchable: true },
      league: { source: 'League.name', searchable: true },
      home_team: { source: 'PreloadGame.home_team', searchable: true },
      away_team: { source: 'PreloadGame.away_team', searchable: true },
      # instruction: { source: 'PreloadGame.instruction', searchable: true },
      venue: { source: 'PreloadGame.venue', searchable: true },
      created_at: { source: 'PreloadGame.created_at', searchable: true },
      status: { source: 'PreloadGame.status', searchable: true, cond: :string_eq, formatter: -> (o) { PreloadGame.statuses[o.downcase] } },
      actions: { searchable: false, orderable: false }
    }
  end

  def data
    records.map do |r|
      {
        id: r.id,
        sport: r.sport&.name,
        league: r.league&.name,
        away_team: r.away_team,
        home_team: r.home_team,
        # instruction: r.instruction,
        match_time: r.match_time&.strftime("%Y-%m-%d %H:%M"),
        venue: r.venue,
        created_at: r.created_at&.strftime("%Y-%m-%d %H:%M"),
        status: toggle_status(r),
        actions: actions(r),
      }
    end
  end

  def get_raw_records
    PreloadGame.left_joins(:league, :sport).where(is_admin_game: true)
  end

  private

  def toggle_status(r)
    AdminPreloadGamePolicy.new(@view.current_user, nil).toggle_status? ? (@view.render partial: 'dashboard/preload_games/toggle_status', formats: "html", locals: { r: r }) : r.status&.upcase
  end

  def actions(r)
    @view.link_to "Score", @view.score_dashboard_preload_games_path(id: r.id)
  end
end
