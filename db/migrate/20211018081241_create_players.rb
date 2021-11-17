class CreatePlayers < ActiveRecord::Migration[5.2]
  def change
    create_table :players do |t|
      t.string :name
      t.string :country
      t.string :country_flag
      t.references :match

      t.timestamps
    end
  end
end
