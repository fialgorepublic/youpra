class CreatePaypalCheckoutRequests < ActiveRecord::Migration[5.2]
  def change
    create_table :paypal_checkout_requests do |t|
      t.string :order_id
      t.string :predictor_email
      t.text :checkout_request_detail
      t.text :prediction_detail
      t.boolean :is_used, null: false, default: true
      t.references :match, foreign_key: false

      t.timestamps
    end
  end
end
