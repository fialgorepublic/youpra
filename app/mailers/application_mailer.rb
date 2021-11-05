class ApplicationMailer < ActionMailer::Base
  layout 'mailer'
  helper ApplicationHelper
  require "RMagick"


  def approve_banner(game, base_url)
    @game = game
    @base_url = base_url
    mail(to: 'admin@youpra.com', from: 'adprove@youpra.com', subject: 'Here is banner approve')
  end

  def send_organizer_password(organizer, code)
    @password = code
    mail(to: organizer.email, from: 'organiser@youpra.com', subject: 'Here is organizer password')
  end

  def leaderboard_link(match, user_email, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    
    email = user_email
    mail(from: 'prediction@youpra.com', to: email, subject: 'Here is leaderboard link')
  end

  def invite_link(match, user_email, base_url)
    match_id = match.id
    @match = match
    @url = "#{base_url}/matches/#{match_id}/predictions"
    email = user_email
    attachments.inline["logo.png"] = File.read("#{Rails.root}/vendor/themes/youpra/img/logo-white.png")
    attachments.inline["home_logo.png"] = File.read("#{Rails.root}/public/#{match.home_team.logo.url}") if match.home_team.logo.present?
    attachments.inline["away_logo.png"] = File.read("#{Rails.root}/public/#{match.away_team.logo.url}") if match.away_team.logo.present?
    attachments.inline["banner.png"] = File.read("#{Rails.root}/public/#{match.game.advertise.banner.url}") if match.game.advertise.present? && match.game.advertise.approved?
    qr_code = generate_qr_code(@url)
    img = Magick::Image.from_blob(qr_code) {
      self.format = 'SVG'
      self.background_color = 'transparent'
    }
    debugger
    mail(to: email, from: 'organiser@youpra.com', subject: 'You have received invitation link')
  end

  def user_prediction(match, prediction, base_url)
    match_id = match.id
    @prediction = prediction
    predictor_email = prediction.user.email
    mail(from: 'prediction@youpra.com', to: predictor_email, subject: 'Your Prediction')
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

end
