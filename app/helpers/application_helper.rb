module ApplicationHelper
  require "rqrcode"

  def find_game(game_id)
    game = Game.find(game_id)
  end

  def check_device
    agent = request.user_agent
    return as = "tablet" if agent =~ /(tablet|ipad)|(android(?!.*mobile))/i
    return as = "mobile" if agent =~ /Mobile/
    return as = "desktop"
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
