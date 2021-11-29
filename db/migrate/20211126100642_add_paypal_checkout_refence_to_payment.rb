class AddPaypalCheckoutRefenceToPayment < ActiveRecord::Migration[5.2]
  def change
    add_reference :payments, :paypal_checkout_request, foreign_key: false
  end
end
