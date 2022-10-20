class AddInstructionAndNumberFieldToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :instruction, :string
    add_column :matches, :number, :integer
  end
end