class CreateCampaigns < ActiveRecord::Migration[8.1]
  def change
    create_table :campaigns do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description, null: false
      t.integer :goal_cents, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :ends_at

      t.timestamps
    end

    add_index :campaigns, :slug, unique: true
    add_index :campaigns, :status
  end
end
