class GameService
  attr_reader :session, :game_session

  def initialize(session, game_session)
    debugger
    @session = session
    @game_session = game_session
  end

  def call
    debugger
    @game = Game.new(session)
    @game.current_step = @game_session
    if @game.valid?
      # if params[:back_button]
        # @game.previous_step
      if @game.last_step?
        if @game.all_valid?
         @game.save 
         if session["game_params"]["bank_name"]
           @game.organizer.organizer_bank_detail(session["game_params"])
         end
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
      @game_session = @game.current_step
    end
    if @game.new_record?
      #
      false
    else
     @game_session =  @game = nil
     true
     
    end
  end  
end