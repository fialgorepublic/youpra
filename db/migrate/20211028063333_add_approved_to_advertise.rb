class AddApprovedToAdvertise < ActiveRecord::Migration[5.2]
  def change
    add_column :advertises, :approved, :boolean, default: false
  end
end
