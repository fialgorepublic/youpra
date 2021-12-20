class AddMatchResultIdToTypeThreeDetails < ActiveRecord::Migration[5.2]
  def change
    add_column :type_three_details, :match_result_id, :integer
  end
end
