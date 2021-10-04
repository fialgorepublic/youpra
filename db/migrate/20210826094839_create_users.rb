class CreateUsers < ActiveRecord::Migration[5.2]
  def change
    create_table :users do |t|
      t.string :name
      t.string :surname
      t.string :email
      t.string :contact_no
      t.string :business_name
      t.string :competition_name
      t.integer :game_id
      t.integer :organizer_id
      t.integer :predictor_id
      t.integer :sponsor_id

      t.timestamps
    end
  end
end
