class AddWinnerInformedToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :winner_informed, :boolean, default: false
  end
end
