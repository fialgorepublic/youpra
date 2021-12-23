class CreateAdvertiseBanners < ActiveRecord::Migration[5.2]
  def change
    create_table :advertise_banners do |t|
      t.string :name
      t.string :banner
      t.timestamps
    end
  end
end
