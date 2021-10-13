require 'net/http'
require 'uri'

class PaymentsController < ApplicationController
  def create
    uri = URI.parse("https://online.yoco.com/v1/charges/")
    request = Net::HTTP::Post.new(uri)
    request.basic_auth("sk_test_9bf639a8oroEVGL42e942e0a9d2b", "")
    request.set_form_data(
      "amountInCents" => 2499,
      "currency" => "ZAR",
      "token" => request_token,
    )
    req_options = {
      use_ssl: uri.scheme == "https",
    }
    response = Net::HTTP.start(uri.hostname, uri.port, req_options) do |http|
      http.request(request)
    end
    response_code = response.code
    response_body = JSON.parse(response.body, symbolize_names: true)
    if response_code == "201"
      payment = Payment.new
      payment.yoco_request_id = request_token
      payment.yoco_response_id = response_body[:id]
      payment.yoco_detail = response_body
      payment.save!
      json_response(true, "Payment successfully created.")
    else
      json_response(false, response_body[:errorMessage])
    end
  end

  private

  def request_token
    params[:yoco_request_id]
  end
end
