class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :image_url
      t.integer :stock, default: 0
      t.boolean :active, default: true
      t.jsonb :nutrition_info, default: {}
      t.text :allergens
      t.text :ingredients
      t.integer :volume_ml

      t.timestamps
    end

    add_index :products, :active
  end
end
