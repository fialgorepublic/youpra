class ApplicationMailer < ActionMailer::Base
  layout 'mailer'
  helper ApplicationHelper

  def approve_banner
    @base_url = params[:base_url]
    @game = Game.find(params[:game_id])
    @amount = @game.advertise&.plan&.total_charge
    @business_name = @game.organizer&.business_name
    @game_detail = a_vs_b_subject_formatter(@game.matches.first)
    @payment_method = @game.advertise&.payment&.payment_request&.request_source&.upcase
    @paid_status = @game.advertise&.payment&.payment_status&.upcase
    mail(to: 'alwyn@youpra.com', from: 'adprove@youpra.com', bcc: 'asad@thoughtinc.co.za, hasan.cancer@gmail.com, ali.raza@algorepublic.com', subject: 'A new banner advert has been uploaded and is awaiting your approval')
  end

  def game_detail(game, code)
    @password = code
    @game = game
    @organizer = game.organizer
    if game&.sport&.sport_type == 4
      subject = "Your Number Prediction Competition is set."
    else
      subject = "Your OGP Competition – #{a_vs_b_subject_formatter(game.matches.first)} – #{game.matches.first.start_date.strftime("%B %-d, %Y")}"
    end
    mail(to: @organizer.email, from: 'organiser@youpra.com', subject: subject)
  end

  def leaderboard_link(match, user_email, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    
    email = user_email
    subject = "OGP Competition Leaderboard – #{a_vs_b_subject_formatter(match)} – #{match.start_date.strftime("%B %-d, %Y")}"
    mail(from: 'prediction@youpra.com', to: email, subject: subject)
  end

  def banner_invoice
    @game = Game.find(params[:game_id])
    subject = "Invoice – OGP Competition – Advert Banner – #{a_vs_b_subject_formatter(@game.matches.first)} – #{@game.matches.first.start_date.strftime("%B %-d, %Y")}"
    mail(from: 'invoices@youpra.com', to: @game.organizer.email , subject: subject)
  end

  def invite_link(match, user_email, base_url)
    match_id = match.link_code
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    email = user_email
    attachments.inline["logo.png"] = File.read("#{Rails.root}/vendor/assets/themes/youpra/img/logo-white.png")
    attachments.inline["home_logo.png"] = File.read("#{Rails.root}/public/#{match.home_team.logo.url}") if match.home_team.logo.present?
    attachments.inline["away_logo.png"] = File.read("#{Rails.root}/public/#{match.away_team.logo.url}") if match.away_team.logo.present?
    attachments.inline["banner.png"] = File.read("#{Rails.root}/public/#{match.game.advertise.banner.url}") if match.game.advertise.present? && match.game.advertise.approved?
    subject =  "Invitation for OGP Competition Prediction – #{a_vs_b_subject_formatter(match)} – #{match.start_date.strftime("%B %-d, %Y")}"
    mail(to: email, from: 'organiser@youpra.com', subject: subject)
  end

  def user_prediction(match, prediction, base_url)
    match_id = match.id
    @prediction = prediction
    predictor_email = prediction.user.email
    if match.game&.sport&.sport_type == 4
      subject = "Your Prediction has been submitted."
    else
      subject = "Your Prediction for OGP Competition – #{a_vs_b_subject_formatter(match)} – #{match.start_date.strftime("%B %-d, %Y")}"
    end
    mail(from: 'prediction@youpra.com', to: predictor_email, subject: subject)
  end

  def winner_email(match, email, percent)
    @split_percent = percent
    @match = match
    if @match.game.prize.present? && @match.game.prize.split_type == 'winner take all'
      @winners = match.predictions.where(ranking: 1)
    end

    if match.game.pay_option_before_type_cast == "4"
      @winners = match.predictions.where(ranking: 1)
      code = rand(100009...999999)
      @winners.update(claim_code: code)
      @code = code
    end
    match.update(winner_informed: true)
    if match.game&.sport&.sport_type == 4
      subject = "Your prediction was the closest - #{match_instruction(match)}"
    else
      subject = "You were the closest – [#{a_vs_b_subject_formatter(match)}] – [#{match.start_date.strftime("%B %-d, %Y")}]"
    end
    mail(from: 'results@youpra.com', to: email, subject: subject)
  end

  def contact_us_mail(name, email, message)
    @name = name
    @email = email
    @message = message
    mail(from: 'info@youpra.com', to: 'info@youpra.com', bcc: 'asad@thoughtinc.co.za', subject: 'Contact Us' )
  end

  def eft_payment_detail
    game = Game.find(params[:game_id])
    @date = game.matches.first.start_date.strftime("%B %-d, %Y")
    @plan = game.advertise.plan
    @sports = game.sport
    @match_detail = a_vs_b_subject_formatter(game.matches.first)
    @request_source = (game.advertise&.payment&.payment_request&.request_source&.upcase || "--")
    mail(from: 'adprove@youpra.com', to: game.organizer.email, bcc: 'ali.raza@algorepublic.com, asad@thoughtinc.co.za', subject: 'Payment details for your advert ....')
  end

  def advert_approved
    game = Game.find(params[:game_id])
    @date = game.matches.first.start_date.strftime("%B %-d, %Y")
    @sports = game.sport
    @match_detail = a_vs_b_subject_formatter(game.matches.first)
    @request_source = (game.advertise&.payment&.payment_request&.request_source&.upcase || "--")
    mail(from: 'adprove@youpra.com', to: game.organizer.email, bcc: 'ali.raza@algorepublic.com, asad@thoughtinc.co.za', subject: 'Your advert has been approved ....')
  end

  def match_instruction(match)
    return "" if match.blank?
    subject = match.instruction
  end
  def a_vs_b_subject_formatter(match)
    return "" if match.blank?

    if match.game&.sport&.sport_type == 3
      subject = "#{match.game&.league&.name}"
    elsif match.game&.sport&.sport_type == 4
      subject = match.instruction || ""
    else
      subject = "#{match.home_team&.title} vs #{match.away_team&.title}"
    end
    subject
  end

  # params [:prediction_id]
  def player_not_playing_reminder
    prediction = Prediction.find(params[:prediction_id])

    if prediction.player_one.is_playing.blank? || prediction.player_two.is_playing.blank?
      if prediction.player_not_playing_email_sent.blank?
        prediction.player_not_playing_email_sent = true
        if prediction.valid?
          @prediction = prediction
          @player_names = []
          @player_names << prediction.player_one.name if prediction.player_one.is_playing.blank?
          @player_names << prediction.player_two.name if prediction.player_two.is_playing.blank?
          mail(from: 'info@youpra.com', to: prediction.user.email, bcc: 'ali.raza@algorepublic.com, asad@thoughtinc.co.za', subject: 'You need to change your prediction (change in participants)')
          prediction.save
        end
      end
    end
  end
end
