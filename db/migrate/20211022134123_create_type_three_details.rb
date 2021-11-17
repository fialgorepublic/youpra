class CreateTypeThreeDetails < ActiveRecord::Migration[5.2]
  def change
    create_table :type_three_details do |t|
      t.integer :actual_points_awarded
      t.references :player

      t.timestamps
    end
  end
end
