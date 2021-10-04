class CreateGames < ActiveRecord::Migration[5.2]
  def change
    create_table :games do |t|
      t.string :title
      t.string :playing_purpose
      t.string :player_contribution
      t.string :amount
      t.string :how_to_pay
      t.string :other_contribution
      t.string :prize_split
      t.string :tie_prize
      t.string :entry_fee
      t.string :advertise_brand

      t.timestamps
    end
  end
end
