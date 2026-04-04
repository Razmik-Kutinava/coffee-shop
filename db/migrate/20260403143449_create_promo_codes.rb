class CreatePromoCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :promo_codes do |t|
      t.string :code, null: false
      t.string :discount_type, null: false
      t.decimal :discount_value, precision: 10, scale: 2, null: false
      t.integer :usage_limit
      t.integer :usage_count, default: 0
      t.boolean :active, default: true
      t.datetime :expires_at

      t.timestamps
    end

    add_index :promo_codes, :code, unique: true
    add_index :promo_codes, :active
  end
end
