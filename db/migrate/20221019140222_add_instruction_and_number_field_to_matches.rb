class AddInstructionAndNumberFieldToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :instruction, :string
  end
end