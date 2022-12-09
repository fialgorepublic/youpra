class AddPredictedNumberToPredictions < ActiveRecord::Migration[5.2]
  def change
    add_column :predictions, :predicted_number, :integer
  end
end
