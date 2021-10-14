class PaymentsController < ApplicationController
  def create
    # response = Payment::Yoco.charge_request(request_token)
    # if response
    #   response_code = response.code
    #   if response_code == "201"
    #     response_body = JSON.parse(response.body, symbolize_names: true)
    #     payment = Payment.new
    #     payment.yoco_request_id = request_token
    #     payment.yoco_response_id = response_body[:id]
    #     payment.yoco_detail = response_body
    #     payment.save!
    #     json_response(true, "Payment successfully created.")
    #   else
    #     json_response(false, "Oops something went wrong on YOCO.")
    #   end
    # else
    #   json_response(false, "Oops, something went wrong.")
    # end
  end

  private

  def request_token
    params[:yoco_request_id]
  end
end
