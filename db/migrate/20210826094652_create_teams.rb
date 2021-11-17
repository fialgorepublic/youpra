class CreateTeams < ActiveRecord::Migration[5.2]
  def change
    create_table :teams do |t|
      t.string :title
      t.string :name
      t.string :team_color
      t.string :team_letters
      t.string :logo

      t.timestamps
    end
  end
end
