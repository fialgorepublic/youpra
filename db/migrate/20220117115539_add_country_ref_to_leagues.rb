class AddCountryRefToLeagues < ActiveRecord::Migration[5.2]
  def change
    add_reference :leagues, :country, foreign_key: false
  end
end
