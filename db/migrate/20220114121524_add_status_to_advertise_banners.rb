class AddStatusToAdvertiseBanners < ActiveRecord::Migration[5.2]
  def change
    add_column :advertise_banners, :status, :integer
  end
end
