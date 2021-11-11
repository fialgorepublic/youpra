class AddClaimCodeToPredictions < ActiveRecord::Migration[5.2]
  def change
    add_column :predictions, :claim_code, :string
  end
end
