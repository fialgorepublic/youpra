include PayPalCheckoutSdk::Orders

class Payment::PaypalCheckout

  def create_order (amount, currency, debug = false)
    return nil if amount.blank?
    return nil if currency.blank?

    begin
      body = {
        intent: "CAPTURE",
        purchase_units: [
          {
            amount: {
              currency_code: currency,
              value: amount.to_s
            },
          }
        ],
      }
      request = OrdersCreateRequest::new
      request.prefer("return=representation")
      request.request_body(body)
      return Payment::PayPalClient::client.execute(request)
      # if debug
      #   puts "Status Code: " + response.status_code.to_s
      #   puts "Status: " + response.result.status
      #   puts "Order ID: " + response.result.id
      #   puts "Intent: " + response.result.intent
      #   puts "Links:"
      #   for link in response.result.links
      #     puts "\t#{link["rel"]}: #{link["href"]}\tCall Type: #{link["method"]}"
      #   end
      #   puts "Gross Amount: " + response.result.purchase_units[0].amount.currency_code + response.result.purchase_units[0].amount.value
      # end
      # response
    end
  rescue => e
    puts "info: error in create_order => #{e}"
    return nil
  end
end
