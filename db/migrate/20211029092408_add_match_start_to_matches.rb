class AddMatchStartToMatches < ActiveRecord::Migration[5.2]
  def change
  	add_column :matches, :match_status, :string
  	add_column :matches, :match_time, :integer
  end
end
