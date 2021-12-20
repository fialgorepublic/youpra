class CreateAdvertisePaypalOrders < ActiveRecord::Migration[5.2]
  def change
    create_table :advertise_paypal_orders do |t|
      t.text :order_details
      t.boolean :is_used, null: false, default: true
      t.string :order_id
      t.text :advertise_details
      t.references :game, foreign_key: false

      t.timestamps
    end
  end
end
