class ApplicationMailer < ActionMailer::Base
  layout 'mailer'
  helper ApplicationHelper

  def approve_banner(game, base_url, amount)
    @amount = amount
    @game = game
    @base_url = base_url
    # mail(to: 'alwyn@youpra.com', from: 'adprove@youpra.com', subject: 'Here is banner approve')
    mail(to: 'freakwatson3@gmail.com', from: 'adprove@youpra.com', subject: 'Here is banner approve')
  end

  def game_detail(game, code)
    @password = code
    @game = game
    @organizer = game.organizer
    mail(to: @organizer.email, from: 'organiser@youpra.com', subject: 'Your OGP Competition – 10 Nov 2021' + game.matches.first.home_team.title + " vs " + game.matches.first.away_team.title+ " - " + game.matches.first.start_date.to_s)
  end

  def leaderboard_link(match, user_email, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    
    email = user_email
    mail(from: 'prediction@youpra.com', to: email, subject: 'Here is leaderboard link')
  end

  def banner_invoice(game)
    @game = game
    mail(from: 'freakwatson3@gmail.com', to: @game.organizer.email , subject: 'Here is Banner invoice')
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
    mail(to: email, from: 'organiser@youpra.com', subject: 'You have received invitation link')
  end

  def user_prediction(match, prediction, base_url)
    match_id = match.id
    @prediction = prediction
    predictor_email = prediction.user.email
    mail(from: 'prediction@youpra.com', to: predictor_email, subject: 'Your Prediction')
  end

  def winner_email(match)
    emails = []
    winners = match.predictions.where(ranking: 1)
    if match.game.pay_option_before_type_cast == "4"
      code = rand(100009...999999)
      winners.update(claim_code: code)
      @code = code
    end
    winners.each do |prediction|
      emails << prediction.user.email
    end
    match.update(winner_informed: true)
    mail(from: 'results@youpra.com', to: emails, subject: 'Congratulation You won.')
  end
end
