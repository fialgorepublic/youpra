class CreateLeagues < ActiveRecord::Migration[5.2]
  def change
    create_table :leagues do |t|
      t.string :name, null: false
      t.string :gs_id
      t.string :gs_gid

      t.timestamps
    end
  end
end
