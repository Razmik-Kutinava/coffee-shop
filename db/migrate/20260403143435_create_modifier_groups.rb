class CreateModifierGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :modifier_groups do |t|
      t.references :product, null: false, foreign_key: true
      t.string :name, null: false
      t.string :modifier_type, null: false
      t.integer :position, default: 0

      t.timestamps
    end
  end
end
