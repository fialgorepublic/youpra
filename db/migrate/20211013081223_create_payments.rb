class CreatePayments < ActiveRecord::Migration[5.2]
  def change
    create_table :payments do |t|
      t.string :yoco_request_id
      t.string :yoco_response_id
      t.text :yoco_detail
      t.references :advertise

      t.timestamps
    end
  end
end
