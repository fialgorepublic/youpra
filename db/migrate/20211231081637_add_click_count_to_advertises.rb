class AddClickCountToAdvertises < ActiveRecord::Migration[5.2]
  def change
    add_column :advertises, :click_count, :integer, default: 0
  end
end
