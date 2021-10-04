class CreateMatchResults < ActiveRecord::Migration[5.2]
  def change
    create_table :match_results do |t|
      t.integer :home_team
      t.integer :away_team
      t.integer :actual_result
      t.integer :bat_first
      t.integer :match_id

      t.timestamps
    end
  end
end
