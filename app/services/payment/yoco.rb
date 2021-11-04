require 'net/http'
require 'uri'

module Payment::Yoco

  def self.charge_request(token, charge)
    begin
      if token.present?
        uri = URI.parse(ENV["YOCO_CHARGE_URL"])
        request = Net::HTTP::Post.new(uri)
        request.basic_auth(ENV["YOCO_SECRET_KEY"], "")
        request.set_form_data(
          "amountInCents" => self.cents_to_rands(charge.to_i),
          "currency" => "ZAR",
          "token" => token,
        )
        req_options = {
          use_ssl: uri.scheme == "https",
        }
        response = Net::HTTP.start(uri.hostname, uri.port, req_options) do |http|
          http.request(request)
        end
        return response
      else
        return nil
      end
    rescue => e
      puts "debug: Payment::Yoco.charge_request error => #{e}"
      return nil
    end
  end

  def self.cents_to_rands(charge)
    charge * 100
  end

end