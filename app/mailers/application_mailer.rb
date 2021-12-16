class ApplicationMailer < ActionMailer::Base
  layout 'mailer'
  helper ApplicationHelper

  def approve_banner(game, base_url, amount)
    @amount = amount
    @game = game
    @base_url = base_url
    mail(to: 'alwyn@youpra.com', from: 'adprove@youpra.com', bcc: 'asad@thoughtinc.co.za, hasan.cancer@gmail.com', subject: 'A new banner advert has been uploaded and is awaiting your approval')
  end

  def game_detail(game, code)
    @password = code
    @game = game
    @organizer = game.organizer
    mail(to: @organizer.email, from: 'organiser@youpra.com', subject: 'Your OGP Competition – ' + game.matches.first.home_team.title + " vs " + game.matches.first.away_team.title+ " - " + game.matches.first.start_date.strftime("%B %-d, %Y"))
  end

  def leaderboard_link(match, user_email, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    
    email = user_email
    mail(from: 'prediction@youpra.com', to: email, subject: 'OGP Competition Leaderboard – ' + game.matches.first.home_team.title + " vs " + game.matches.first.away_team.title+ " - " + game.matches.first.start_date.strftime("%B %-d, %Y"))
  end

  def banner_invoice(game)
    @game = game
    mail(from: 'invoices@youpra.com', to: @game.organizer.email , subject: 'Invoice – OGP Competition – Advert Banner –'+ game.matches.first.home_team.title + " vs " + game.matches.first.away_team.title+ " – " + game.matches.first.start_date.strftime("%B %-d, %Y"))
  end

  def invite_link(match, user_email, base_url)
    match_id = match.link_code
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    email = user_email
    attachments.inline["logo.png"] = File.read("#{Rails.root}/vendor/themes/youpra/img/logo-white.png")
    attachments.inline["home_logo.png"] = File.read("#{Rails.root}/public/#{match.home_team.logo.url}") if match.home_team.logo.present?
    attachments.inline["away_logo.png"] = File.read("#{Rails.root}/public/#{match.away_team.logo.url}") if match.away_team.logo.present?
    attachments.inline["banner.png"] = File.read("#{Rails.root}/public/#{match.game.advertise.banner.url}") if match.game.advertise.present? && match.game.advertise.approved?
    mail(to: email, from: 'organiser@youpra.com', subject: 'Invitation for OGP Competition Prediction - '+ match.home_team.title + " vs " + match.away_team.title+ " - " + match.start_date.strftime("%B %-d, %Y"))
  end

  def user_prediction(match, prediction, base_url)
    match_id = match.id
    @prediction = prediction
    predictor_email = prediction.user.email
    mail(from: 'prediction@youpra.com', to: predictor_email, subject: 'Your Prediction for OGP Competition - '+ match.home_team.title + " vs " + match.away_team.title+ " - " + match.start_date.strftime("%B %-d, %Y"))
  end

  def winner_email(match, email, percent)
    @split_percent = percent
    @match = match
    if (@match.game.prize.present? && @match.game.prize.split_type == 'winner take all')
      @winners = match.predictions.where(ranking: 1)
    end

    if match.game.pay_option_before_type_cast == "4"
      @winners = match.predictions.where(ranking: 1)
      code = rand(100009...999999)
      @winners.update(claim_code: code)
      @code = code
    end
    match.update(winner_informed: true)
    if match.game&.sport&.sport_type == 3
      subject = "You were the closest – #{match.game&.league&.name} – [#{match.start_date.strftime("%B %-d, %Y")}]"
    else
      subject = 'You were the closest – [' + match.home_team.title + " vs " + match.away_team.title + "] – [" + match.start_date.strftime("%B %-d, %Y") + ']'
    end
    mail(from: 'results@youpra.com', to: email, subject: subject)
  end

  def contact_us_mail(name, email, message)
    @name = name
    @email = email
    @message = message
    mail(from: 'info@youpra.com', to: 'info@youpra.com', bcc: 'asad@thoughtinc.co.za', subject: 'Contact Us' )
  end
end
