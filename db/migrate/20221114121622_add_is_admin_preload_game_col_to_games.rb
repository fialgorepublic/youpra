class AddIsAdminPreloadGameColToGames < ActiveRecord::Migration[5.2]
  def change
    add_column :games, :is_admin_preload_game, :boolean, default: false, null: false
    add_reference :games, :admin_preload_game, foreign_key: {to_table: :games}, null: true
  end
end
