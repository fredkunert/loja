class CreateStockMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :previous_stock, null: false
      t.integer :new_stock, null: false
      t.integer :quantity_change, null: false

      t.timestamps
    end
  end
end