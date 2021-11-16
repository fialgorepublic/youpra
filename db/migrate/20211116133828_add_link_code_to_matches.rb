class AddLinkCodeToMatches < ActiveRecord::Migration[5.2]
  def change
    add_column :matches, :link_code, :string
    add_index :matches, :link_code, unique: true
  end
end
