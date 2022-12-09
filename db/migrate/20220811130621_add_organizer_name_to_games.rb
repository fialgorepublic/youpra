class AddOrganizerNameToGames < ActiveRecord::Migration[5.2]
  def change
    add_column :games, :organizer_name, :string
  end
end
