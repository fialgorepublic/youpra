class AddMatchTimeStatusToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :match_time_status, :string, default: ""
  end
end
