include PayPalCheckoutSdk::Orders

class Payment::PaypalCapture
  def capture_order(order_id, debug = false)
    request = OrdersCaptureRequest::new(order_id)
    request.prefer("return=representation")
    begin
      response = Payment::PayPalClient::client.execute(request)
      if response.status_code != 201
        return nil
      end
    rescue => e
      return nil
    end
    # if debug
    #   puts "Status Code: " + response.status_code.to_s
    #   puts "Status: " + response.result.status
    #   puts "Order ID: " + response.result.id
    #   puts "Intent: " + response.result.intent
    #   puts "Links:"
    #   for link in response.result.links
    #     puts "\t#{link["rel"]}: #{link["href"]}\tCall Type: #{link["method"]}"
    #   end
    #   puts "Capture Ids: "
    #   for purchase_unit in response.result.purchase_units
    #     for capture in purchase_unit.payments.captures
    #       puts "\t #{capture.id}"
    #     end
    #   end
    #   puts "Buyer:"
    #   buyer = response.result.payer
    #   puts "\tEmail Address: #{buyer.email_address}\n\tName: #{buyer.name.full_name}\n\tPhone Number: #{buyer.phone.phone_number.national_number}"
    # end
    response
  end
end
