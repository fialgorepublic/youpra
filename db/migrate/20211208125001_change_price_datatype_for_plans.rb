class ChangePriceDatatypeForPlans < ActiveRecord::Migration[5.2]
  def change
    remove_column :plans, :price
    add_column :plans, :price, :decimal
  end
end
