class AddActualNumbersToMatchResults < ActiveRecord::Migration[5.2]
  def change
    add_column :match_results, :actual_number, :integer
  end
end
