class CreatePredictions < ActiveRecord::Migration[5.2]
  def change
    create_table :predictions do |t|
      t.integer :match_id
      t.integer :user_id
      t.integer :home_score
      t.integer :away_score
      t.integer :predicted_result
      t.integer :ranking
      t.float   :points
      t.boolean :payment_status, default: true
      t.timestamps
    end
  end
end
