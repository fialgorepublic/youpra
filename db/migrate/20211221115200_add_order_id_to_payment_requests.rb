class AddOrderIdToPaymentRequests < ActiveRecord::Migration[5.2]
  def change
    add_column :payment_requests, :order_id, :string
  end
end
