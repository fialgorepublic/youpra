class CreatePrizes < ActiveRecord::Migration[5.2]
  def change
    create_table :prizes do |t|
      t.string :prize_type
      t.string :amount
      t.integer :game_id

      t.timestamps
    end
  end
end
