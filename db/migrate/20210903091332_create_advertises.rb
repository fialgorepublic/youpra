class CreateAdvertises < ActiveRecord::Migration[5.2]
  def change
    create_table :advertises do |t|
      t.string :business_name
      t.string :vat_no
      t.string :competation_name
      t.string :website
      t.string :banner
      t.text :further_detail
      t.integer :game_id
      t.integer :plan_id

      t.timestamps
    end
  end
end
