class CreateHowTos < ActiveRecord::Migration[5.2]
  def change
    create_table :how_tos do |t|
      t.string :title
      t.string :video_url
      t.integer :sort_order
      t.references :how_to_category, foreign_key: true

      t.timestamps
    end
  end
end
