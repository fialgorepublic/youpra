class CreateBankDetails < ActiveRecord::Migration[5.2]
  def change
    create_table :bank_details do |t|
      t.string :name
      t.string :branch
      t.string :account_no
      t.string :references
      t.string :others
      t.integer :user_id

      t.timestamps
    end
  end
end
