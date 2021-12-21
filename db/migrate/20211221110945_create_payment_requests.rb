class CreatePaymentRequests < ActiveRecord::Migration[5.2]
  def change
    create_table :payment_requests do |t|
      t.boolean :is_used
      t.integer :request_for
      t.text :details
      t.references :pay_req_able, foreign_key: false, polymorphic: true

      t.timestamps
    end
  end
end
