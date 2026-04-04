class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.bigint :telegram_id, null: false
      t.string :telegram_username
      t.string :name
      t.string :phone
      t.decimal :balance, precision: 10, scale: 2, default: 0
      t.integer :points, default: 0
      t.decimal :discount_percent, precision: 5, scale: 2, default: 0

      t.timestamps
    end

    add_index :users, :telegram_id, unique: true
  end
end
