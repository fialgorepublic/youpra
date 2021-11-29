class AddMatchTimerToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :match_timer, :string, default: ""
  end
end