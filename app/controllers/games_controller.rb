class GamesController < ApplicationController
  before_action :set_game, only: %i[ show edit update destroy predict ]
  before_action :set_preloaded_games_param, only: %i[ create ]

  def index
    @games = Game.all
  end

  def show; end

  def new
    view_context.log_errors(session[:game_params])
    session[:game_params] ||= {}
    @game = Game.new(session[:game_params])
    @game.matches.build
    @game.matches.first.build_home_team
    @game.matches.first.build_away_team
    @game.build_prize
    @game.build_advertise
    @game.build_organizer
    @game.build_sponsor
    @game.current_step = session[:game]
    @dates = PreloadGame.comming_matches_dates
    @preload_games = PreloadGame.where(match_date: @dates)
    @sports = PreloadGame.distinct(:sport).pluck(:sport)
    @leagues = League.all
  end

  def edit
  end

  def create
    session[:game_params].deep_merge!(params[:game].to_unsafe_h) if params[:game]
    @game = Game.new(session[:game_params])
    @game.current_step = session[:game]
    if @game.valid?
      if params[:back_button]
        @game.previous_step
      elsif @game.last_step?
        if @game.all_valid?
          @game.save
          # if session["game_params"]["bank_name"]
          #   @game.organizer.organizer_bank_detail(session["game_params"])
          # end
        end
      else
        @game.next_step
      end
      if @game.new_record? && @game.current_step == "fourth"
        unless @game.sponsor.present? || @game.organizer.present?
          @game.build_organizer
          @game.build_sponsor
        end
      end
      session[:game] = @game.current_step
    end
    if @game.new_record?
      redirect_to new_game_path
    else
      session[:game] = session[:game_params] = nil
      flash[:notice] = "Game created"
      redirect_to @game
    end

    # @game = Game.new(game_params)

    # respond_to do |format|
    #   if @game.save
    #     # @game.update(prediction_link: request.base_url + new_game_prediction_path(@game.to_param))
    #     format.html { redirect_to @game, notice: "Game was successfully created." }
    #     format.json { render :show, status: :created, location: @game }
    #   else
    #     format.html { render :new, status: :unprocessable_entity }
    #     format.json { render json: @game.errors, status: :unprocessable_entity }
    #   end
    # end
  end

  def update
    respond_to do |format|
      if @game.update(game_params)
        format.html { redirect_to @game, notice: "Game was successfully updated." }
        format.json { render :show, status: :ok, location: @game }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @game.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @game.destroy
    respond_to do |format|
      format.html { redirect_to games_url, notice: "Game was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  def filter_game
    @dates = PreloadGame.comming_matches_dates
    case filter_params[:t]
    when "sport"
      @preload_games = PreloadGame.comming_matches.where(sport: params[:q])
    when "league"
      @preload_games = PreloadGame.comming_matches.where(league_id: params[:q])
    when "search"
      if filter_params[:q].present?
        @preload_games = PreloadGame.comming_matches.where("home_team ILIKE :q OR away_team ILIKE :q OR venue ILIKE :q", q: "%#{filter_params[:q]}%")
      else
        @preload_games = PreloadGame.comming_matches
      end
    else
      @preload_games = nil
    end
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end

  def game_params
    params.
      require(:game).
      permit(:title, :playing_purpose, :other_contribution, :player_contribution, :amount, :how_to_pay, :entry_fee, :prize_split, :tie_prize, :advertise_brand,
             matches_attributes: [:id, :start_date, :category, :start_time, :vanue, :duration, :home_team_id, :away_team_id, home_team_attributes: [:id, :title, :team_color, :logo, :team_letters], away_team_attributes: [:id, :title, :team_color, :logo, :team_letters]],
             sponsor_attributes: [:id, :name, :surname, :email, :contact_no], organizer_attributes: [:id, :name, :surname, :email, :contact_no],
             prize_attributes: [:id, :split_type, :tie_type, :tie_note, :game_id, split_detail: []], advertise_attributes: [:id, :business_name, :plan_id, :vat_no, :competation_name, :logo,
                                                                                    :website, :further_detail])
  end

  def filter_params
    # :q -- query
    # :t -- type [sport, league, search]
    params.permit(:q, :t)
  end

  def set_preloaded_games_param
    if params[:game][:preload_games] == "true"
      preload_game = PreloadGame.find(params[:game][:preload_game_id])
      params[:game][:matches_attributes][:"0"][:home_team_attributes][:title] = preload_game.home_team
      params[:game][:matches_attributes][:"0"][:home_team_attributes][:team_letters] = preload_game.home_team[0..1].upcase
      params[:game][:matches_attributes][:"0"][:away_team_attributes][:title] = preload_game.away_team
      params[:game][:matches_attributes][:"0"][:away_team_attributes][:team_letters] = preload_game.away_team[0..1].upcase
      params[:game][:matches_attributes][:"0"][:start_time] = preload_game.match_time
      params[:game][:matches_attributes][:"0"][:start_date] = preload_game.match_date
      params[:game][:matches_attributes][:"0"][:duration] = nil
      params[:game][:matches_attributes][:"0"][:vanue] = preload_game.venue
    end
  end
end
