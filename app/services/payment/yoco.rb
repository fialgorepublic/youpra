require 'net/http'
require 'uri'

module Payment::Yoco

  def self.charge_request(token, charge = 2499)
    if token.present?
      uri = URI.parse(ENV["YOCO_CHARGE_URL"])
      request = Net::HTTP::Post.new(uri)
      request.basic_auth(ENV["YOCO_SECRET_KEY"], "")
      request.set_form_data(
        "amountInCents" => charge,
        "currency" => "ZAR",
        "token" => token,
      )
      req_options = {
        use_ssl: uri.scheme == "https",
      }
      response = Net::HTTP.start(uri.hostname, uri.port, req_options) do |http|
        http.request(request)
      end
      response
    else
      nil
    end
  end

end