class CreateModifiers < ActiveRecord::Migration[8.1]
  def change
    create_table :modifiers do |t|
      t.references :modifier_group, null: false, foreign_key: true
      t.string :name, null: false
      t.decimal :price_change, precision: 10, scale: 2, default: 0
      t.integer :position, default: 0

      t.timestamps
    end
  end
end
