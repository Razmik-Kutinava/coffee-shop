class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :promo_code, foreign_key: true
      t.decimal :total, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "pending"
      t.string :payment_method
      t.string :payment_id
      t.string :pickup_time
      t.boolean :is_car_pickup, default: false
      t.string :car_number
      t.text :comment
      t.decimal :discount_amount, precision: 10, scale: 2, default: 0

      t.timestamps
    end

    add_index :orders, :status
    add_index :orders, :created_at
  end
end
