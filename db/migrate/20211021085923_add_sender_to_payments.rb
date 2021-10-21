class AddSenderToPayments < ActiveRecord::Migration[5.2]
  def change
    add_reference :payments, :paymentable, polymorphic: true
  end
end
