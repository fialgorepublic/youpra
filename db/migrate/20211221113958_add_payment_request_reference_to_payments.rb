class AddPaymentRequestReferenceToPayments < ActiveRecord::Migration[5.2]
  def change
    add_reference :payments, :payment_request, foreign_key: false
  end
end
