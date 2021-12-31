class AddAdvertiserIdToAdvertises < ActiveRecord::Migration[5.2]
  def change
    add_column :advertises, :advertiser_id, :integer
  end
end
