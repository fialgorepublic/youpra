class RemoveAdvertiseFromPayments < ActiveRecord::Migration[5.2]
  def change
    if column_exists?(:payments, :advertise_id)
      remove_column :payments, :advertise_id
    end
  end
end
