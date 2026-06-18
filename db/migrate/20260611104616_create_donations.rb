class CreateDonations < ActiveRecord::Migration[8.1]
  def change
    create_table :donations do |t|
      t.references :campaign, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.integer :amount_cents, null: false
      t.string :currency, null: false, default: "usd"
      t.integer :status, null: false, default: 0
      t.integer :donation_type, null: false, default: 0
      t.string :stripe_checkout_session_id
      t.string :stripe_payment_intent_id
      t.string :donor_name, null: false
      t.string :donor_email, null: false
      t.boolean :anonymous, null: false, default: false
      t.text :dedication

      t.timestamps
    end

    add_index :donations, :stripe_checkout_session_id, unique: true
    add_index :donations, :status
    add_index :donations, :donor_email
  end
end
