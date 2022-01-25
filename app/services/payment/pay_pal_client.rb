require 'paypal-checkout-sdk'

module Payment::PayPalClient
  class << self

    def environment
      client_id = ENV['PAYPAL_CLIENT_ID'] || 'PAYPAL-CLIENT-ID'
      client_secret = ENV['PAYPAL_CLIENT_SECRET'] || 'PAYPAL-CLIENT-SECRET'

      if Rails.env.production?
        PayPal::LiveEnvironment.new(client_id, client_secret)
      else
        PayPal::SandboxEnvironment.new(client_id, client_secret)
      end
    end

    def client
      PayPal::PayPalHttpClient.new(self.environment)
    end

    def openstruct_to_hash(object, hash = {})
      object.each_pair do |key, value|
        hash[key] = value.is_a?(OpenStruct) ? openstruct_to_hash(value) : value.is_a?(Array) ? array_to_hash(value) : value
      end
      hash
    end

    def array_to_hash(array, hash = [])
      array.each do |item|
        x = item.is_a?(OpenStruct) ? openstruct_to_hash(item) : item.is_a?(Array) ? array_to_hash(item) : item
        hash << x
      end
      hash
    end
  end
end