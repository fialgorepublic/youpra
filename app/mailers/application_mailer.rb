class ApplicationMailer < ActionMailer::Base
  default from: 'from@example.com'
  layout 'mailer'

  def approve_banner(game)
    @game = game
    mail(to: 'addapprove@gmail.com', subject: 'Here is banner approve')
  end

  def send_organizer_password(organizer)
    @organizer = organizer
    @code = rand(100009...999999)
    @organizer.update(password: @code)
    mail(to: 'organizer@gmail.com', subject: 'Here is organizer password')
  end

  def leaderboard_link(prediction, base_url)
      @url = "#{base_url}/matches/#{prediction.id}/predictions"
      mail(to: 'leaderboardlink@gmail.com', subject: 'Here is leaderboard link')
  end

end
