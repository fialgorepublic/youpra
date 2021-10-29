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

  def leaderboard_link(match, base_url)
    match_id = match.id
    @url = "#{base_url}/matches/#{match_id}/predictions"
    email = match.game.organizer.email
    mail(from: 'adprove@youpra.com', to: 'fahadishfaq18@gmail.com', subject: 'Here is leaderboard link')
  end

end
