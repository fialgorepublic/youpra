class RemoveExtraColumnsFromPayments < ActiveRecord::Migration[5.2]
  def change
    remove_column :payments, :yoco_request_id
    remove_column :payments, :yoco_response_id
    remove_column :payments, :yoco_detail
    remove_reference :payments, :paypal_checkout_request
    remove_reference :payments, :advertise_paypal_order
  end
end
