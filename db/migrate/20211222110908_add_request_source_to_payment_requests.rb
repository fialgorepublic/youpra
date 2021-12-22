class AddRequestSourceToPaymentRequests < ActiveRecord::Migration[5.2]
  def change
    add_column :payment_requests, :request_source, :integer
  end
end
