class CreateGames < ActiveRecord::Migration[5.2]
  def change
    create_table :games do |t|
      t.string :playing_purpose
      t.string :player_contribution
      t.string :amount
      t.string :pay_option
      t.string :sponsor_pay_option
      t.string :pay_option_type
      t.string :other_contribution
      t.string :prize_split
      t.string :tie_prize
      t.string :entry_fee
      t.text :collect_from_sponsor
      t.string :advertise_brand
      t.string :sponsor_detail_option
      t.boolean :sponsored_game, default: false
      t.boolean :preload_games, default: false
      t.integer :preload_game_id
      t.integer :user_id
      t.integer :organizer_id

      t.timestamps
    end
  end
end
