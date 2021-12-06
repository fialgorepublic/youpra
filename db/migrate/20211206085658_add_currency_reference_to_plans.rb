class AddCurrencyReferenceToPlans < ActiveRecord::Migration[5.2]
  def change
    add_reference :plans, :currency, foreign_key: false
  end
end
