class ApplicationMailer < ActionMailer::Base
  layout 'mailer'

  def approve_banner(game, base_url)
    @game = game
    @base_url = base_url
    mail(to: 'admin@youpra.com', from: 'adprove@youpra.com', subject: 'Here is banner approve')
  end

  def send_organizer_password(organizer, code)
    @password = code
    mail(to: organizer.email, from: 'organiser@youpra.com', subject: 'Here is organizer password')
  end

  def leaderboard_link(match, prediction, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    
    predictor_email = prediction.user.email
    mail(from: 'prediction@youpra.com', to: predictor_email, subject: 'Here is leaderboard link')
  end

end
