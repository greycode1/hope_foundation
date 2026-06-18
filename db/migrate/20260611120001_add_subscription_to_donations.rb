class AddSubscriptionToDonations < ActiveRecord::Migration[8.1]
  def change
    add_reference :donations, :subscription, foreign_key: true
    add_column :donations, :stripe_invoice_id, :string
    add_index :donations, :stripe_invoice_id, unique: true
  end
end
