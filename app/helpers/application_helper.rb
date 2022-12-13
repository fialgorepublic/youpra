module ApplicationHelper
  require "rqrcode"

  def find_game(game_id)
    game = Game.find(game_id)
  end

  def toastr_flash
    flash.each_with_object([]) do |(type, message), flash_messages|
      type = 'success' if type == 'notice'
      type = 'error' if type == 'alert'
      text = "<script>toastr.#{type}('#{message}', '', { closeButton: true, progressBar: true })</script>"
      flash_messages << text.html_safe if message
    end.join("\n").html_safe
  end

  def check_device
    agent = request.user_agent
    return as = "tablet" if agent =~ /(tablet|ipad)|(android(?!.*mobile))/i
    return as = "mobile" if agent =~ /Mobile/
    return as = "desktop"
  end

  def find_organizer(match)
    begin
      match = Match.find(match.to_i)
      if match.game.organizer.business_name.present?
        match.game.organizer.business_name
      else
        # [match.game.organizer.name, match.game.organizer.surname].select(&:present?).join(' ').titleize
        match.game.organizer_name
      end
    rescue
      nil
    end
  end

  def find_sponsor(match)
    begin
      if match.game.sponsor.business_name.present?
        match.game.sponsor.business_name
      else
        [match.game.sponsor.name, match.game.sponsor.surname].select(&:present?).join(' ').titleize
      end
    rescue
      nil
    end
  end

  def organizer_name(game)
    [game.organizer.name, game.organizer.surname].select(&:present?).join(' ').titleize
  end

  def sponsor_name(game)
    [game.sponsor.name, game.sponsor.surname].select(&:present?).join(" ").titleize
  end

  def game_steps(step)
    if step == 'first'
      1
    elsif step == 'second'
      2
    elsif step == 'third'
      3
    elsif step == 'fourth'
      4
    elsif step == 'fourth_sponsor_pay'
      4.1
    elsif step == 'fifth'
      5
    elsif step == 'sixth'
      6
    end
  end

  def home_team_text(game)
    return nil if game.home_team.blank?

    split_text = game.home_team.split(' ')
    if split_text.count == 2
      split_text.first.first.upcase + split_text.second.first.upcase
    else
      split_text.first.first(2).upcase
    end
  end

  def away_team_text(game)
    return nil if game.away_team.blank?

    split_text = game.away_team.split(' ')
    if split_text.count == 2
      split_text.first.first.upcase + split_text.second.first.upcase
    else
      split_text.first.first(2).upcase
    end
  end

  def generate_qr_code(game)
    @qrcode = RQRCode::QRCode.new(game)
    @svg = @qrcode.as_svg(
      offset: 0,
      color: '000',
      shape_rendering: 'crispEdges',
      module_size: 4
    )
  end

  def calculate_player_prize_amount(match, predictions)
    amount = match.game.amount.to_f
    get_amount = player_put_in_amount(amount)
    if match.game.playing_purpose == 'Sponsor Prize'
      # value =  get_amount * amount
      # total_value = amount - value
      total_amount = amount
    elsif match.game.playing_purpose == 'Each Player Put in'
      predictions_count = match.predictions.count
      value = get_amount * amount
      if match.game.pay_option_before_type_cast == '1' || match.game.pay_option_before_type_cast == '2' || match.game.pay_option_before_type_cast == '3'
        total_value = amount
      else
        total_value = amount - value
      end
      total_amount = (total_value * predictions_count) if predictions_count.positive? && match.game&.amount.present?
    end
    ("%.2f" % total_amount).to_f
    # amount = match.game.amount.to_i
    # total_predictions = predictions.count
    # total_amount = amount * total_predictions
    
    # get_percentage = player_put_in_amount(match.game.amount.to_i)
    # if (@match.game.playing_purpose_before_type_cast == "each_player_contribute" && match.game.pay_option_before_type_cast == "4")  || (@match.game.playing_purpose_before_type_cast == "sponsor_prize" && match.game.sponsor_pay_option_before_type_cast == "1" )
    #   calculate_bank_fee = get_percentage * total_amount
    #   remaining_amount = total_amount - calculate_bank_fee
    #   remaining_amount
    # else
    #   total_amount
    # end
  end

  def get_match_time(match)
    local_time(match.start_time, '%H:%M') || "N/A"
  end

  def find_match(match)
    match = Match.find(match.to_i)
    link_code = match.link_code
  end

  def find_sport_type(match)
    match = Match.find(match.to_i)
    sport = match.game.sport
  end

  def league_name(match)
    match = Match.find(match.to_i)
    match.title
    # match.game.league.name
  end

  def find_player_num(match_result, player)
    get_player = Player.find player
    actual_points = match_result.type_three_details.where(player_id: get_player.id).first
    if actual_points.present?
      actual_points.actual_points_awarded
    end
  end

  def find_player_num_by_player_id(match_result, player)
    get_player = Player.find_by(player_id: player)
    actual_points = match_result.type_three_details.where(player_id: get_player.id).first
    if actual_points.present?
      actual_points.actual_points_awarded
    end
  end

  def player_put_in_amount(amount)
    if (amount <= 20)
      total_amount = 10.0/100.0
    elsif (amount > 20 && amount <= 50 )
      total_amount = 8.50/100.0
    elsif (amount > 50 && amount <= 200 )
      total_amount = 7.50/100.0
    elsif (amount > 200 && amount <= 300 )
      total_amount = 7.0/100.0
    elsif amount > 300 
      total_amount = 6.50/100.0
    end
  end

  def calculate_equally_split(match, percentage)
    return match.game.other_contribution if match.game.other_contribution.present?
    amount = match.game.amount.to_f
    get_amount = player_put_in_amount(amount)
    if match.game.prize.split_type == 'winner take all'
      if match.game.playing_purpose == 'Sponsor Prize'
        # value =  get_amount * amount
        # total_value = amount - value
        # total_amount = total_value
        total_amount = amount
      elsif match.game.playing_purpose == 'Each Player Put in'
        predictions_count = match.predictions.count
        value = get_amount * amount
        if match.game.pay_option_before_type_cast == '1' || match.game.pay_option_before_type_cast == '2'
          total_value = amount
        else
          total_value = amount - value
        end
        get_total_amount = (total_value * predictions_count) if predictions_count.positive? && match.game&.amount.present?
        total_amount = get_total_amount
      end
    else
      if match.game.playing_purpose == 'Sponsor Prize'
        # value =  get_amount * amount
        # total_value = amount - value
        total_value = amount
        split_amount = percentage.to_f/100 * total_value
        total_amount = split_amount
      elsif match.game.playing_purpose == 'Each Player Put in'
        predictions_count = match.predictions.count
        value = get_amount * amount
        if match.game.pay_option_before_type_cast == '1' || match.game.pay_option_before_type_cast == '2'
          total_value = amount
        else
          total_value = amount - value
        end
        get_total_amount = (total_value * predictions_count) if predictions_count.positive? && match.game&.amount.present?
        split_amount = percentage.to_f/100 * get_total_amount
        total_amount = split_amount
      end
    end
    # "R #{total_amount.round(2)}"
    format_amount(match, ("%.2f" % total_amount)) || "R #{"%.2f" % total_amount}"
  end

  def home_team(match)
    match = Match.find(match.to_i)
    if match.game&.sport&.sport_type == 3
      match.title
    else
      match.home_team&.title
    end
  end

  def og_image_path
    asset_path('/youpra-logo.png')
  end

  def away_team(match)
    match = Match.find(match.to_i)
    if match.game&.sport&.sport_type == 3
      match.title
    else
      match.away_team.title
    end
  end

  def match_title(match)
    match = Match.find(match.to_i)
    match.title
  end

  def sport_name(match)
    match = Match.find(match.to_i)
    match.game.sport.name
  end

  def match_date(match)
    match = Match.find(match.to_i)
    return match.created_at.strftime('%d %B %Y') if match.game.sport.sport_type == 4
    match.start_date.strftime('%d %B %Y')
  end

  def match_time(match)
    match = Match.find(match.to_i)
    match.start_time.strftime("%H:%M")
  end

  def link_to_add_row(name, f, association, **args)
    new_object = f.object.send(association).klass.new
    id = new_object.object_id
    player_fields = f.fields_for(association, new_object, child_index: id) do |builder|
      render('games/player_row', player_form: builder)
    end
    link_to(name, '#', class: "add_player_row_btn", data: { id: id, dummy_player_row: player_fields.gsub("\n", "") })
  end

  def get_local_date(obj)
    begin
      obj.to_datetime.localtime.strftime('%d %B %Y') if obj.present?
    rescue
      return nil
    end
  end

  def get_local_time(obj)
    begin
      if ENV["PRELOAD_GAME_LISTING_TIME_ZONE"].present?
        obj.in_time_zone(ENV["PRELOAD_GAME_LISTING_TIME_ZONE"])&.strftime('%H:%M') if obj.present?
      else
        obj.strftime('%H:%M') if obj.present?
      end
    rescue
      return nil
    end
  end

  def organizer_full_name(organizer)
    [organizer.name, organizer.surname].select(&:present?).join(' ').titleize
  end

  def full_name(user)
     [user&.name, user&.surname].select(&:present?).join(' ').titleize
  end

  def show_svg(path, size = nil)
    return "" if path.blank?

    begin
      File.open(path, "rb") do |file|
        tmp_file = file.read
        if size.present?
          if tmp_file.present?
            tmp_file.gsub!(/width=[^\s]+/, "width=\"#{size}\"")
            tmp_file.gsub!(/height=[^\s]+/, "height=\"#{size}\"")
            raw tmp_file
          end
        else
          raw tmp_file
        end
      end
    rescue
      ""
    end
  end

  def reset_session_button(current_step)
    link_to("RESET GAME", reset_session_games_path(format: :js), id: "reset-session-btn", method: :post) if Game.game_reset_able?(current_step)
  end

  # use parameter amount if present
  def format_amount(match, amount = nil)
    return nil if match.blank?
    return nil if match.game&.amount.blank?
    return nil if match.game&.currency&.name.blank?

    "#{match.game&.currency&.name} #{ amount || match.game&.amount}"
  end

  def amount_format_with_letter(game)
    return game.amount.present? ? "R #{game.amount}.00" : game.other_contribution
  end

  def decimal_with_scale(number, precise = 2)
    "%.#{precise}f" % (number || 0)
  end

  def nan_handler(num)
    num&.nan? ? "" : num
  end

  def round_number(num)
    (num.is_a? Numeric) ? num.round(4) : num
  end

  def a_vs_b_teams_formatter(match)
    return "" if match.blank?

    if match.game&.sport&.sport_type == 3
      teams_name = "#{match.game&.league&.name}"
    else
      teams_name = "#{match.home_team&.title} vs #{match.away_team&.title}"
    end
    teams_name
  end

  def game_playing_for(game)
    if game.playing_purpose_before_type_cast == 'each_player_contribute' && game.player_contribution_before_type_cast == "1"
      "#{game.currency.name} #{game.amount}"
    elsif game.playing_purpose_before_type_cast == "each_player_contribute" && game.player_contribution_before_type_cast == "2"
      game.other_contribution
    elsif game.playing_purpose_before_type_cast == 'sponsor_prize' && game.player_contribution_before_type_cast == '1'
      "R #{game.amount}"
    elsif game.playing_purpose_before_type_cast == 'sponsor_prize' && game.player_contribution_before_type_cast == '2'
      game.other_contribution
    else
      "Fun"
    end
  end

  def set_page_title(page_title)
    content_for(:title) { page_title }
    page_title
  end

  def get_match_display_detail(match)
    return "N/A" if match.blank?
    if match&.game&.sport&.sport_type == 4
      "#{ ("%06d" % match.game_id)} - #{match.start_time&.strftime('%d.%m.%Y')} - #{match.game&.sport&.name} - #{match&.instruction&.truncate(25)}"
    else
      "#{ ("%06d" % match.game_id)} - #{match.start_time&.strftime('%d.%m.%Y')} - #{match.game&.sport&.name} - #{match.title}"
    end
  end

  def background_image_path(sport)
    return "youpra/img/stadium.jpg" if sport&.name&.blank?

    if File.file?("#{Rails.root}/vendor/assets/themes/youpra/img/#{sport&.name&.downcase}.jpg")
      asset_url "youpra/img/#{sport&.name&.downcase}.jpg"
    else
      asset_url "youpra/img/stadium.jpg"
    end
  end
end
