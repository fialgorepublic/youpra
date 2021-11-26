class AddCurrencyReferToGame < ActiveRecord::Migration[5.2]
  def change
    add_reference :games, :currency, foreign_key: false
  end
end
