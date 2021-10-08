class CreatePrizes < ActiveRecord::Migration[5.2]
  def change
    create_table :prizes do |t|
      t.integer :tie_type
      t.string :tie_note
      t.integer :split_type
      t.string :split_detail
      t.integer :game_id

      t.timestamps
    end
  end
end
