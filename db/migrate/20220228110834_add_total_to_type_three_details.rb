class AddTotalToTypeThreeDetails < ActiveRecord::Migration[5.2]
  def change
    add_column :type_three_details, :total, :string
  end
end
