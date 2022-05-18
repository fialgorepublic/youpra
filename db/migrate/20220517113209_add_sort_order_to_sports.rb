class AddSortOrderToSports < ActiveRecord::Migration[5.2]
  def change
    add_column :sports, :sort_order, :integer
  end
end
