class AddAdvertisePaypalOrderRefToPayments < ActiveRecord::Migration[5.2]
  def change
    add_reference :payments, :advertise_paypal_order, foreign_key: false
  end
end
