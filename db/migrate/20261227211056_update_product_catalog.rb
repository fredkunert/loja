class UpdateProductCatalog < ActiveRecord::Migration[8.1]
  def up
    add_column :products, :code, :string
    add_column :products, :description, :text
    execute "UPDATE products SET code = 'P' || id"
    change_column_null :products, :code, false
    add_index :products, :code, unique: true
    change_column :products, :price_cents, :decimal, precision: 10, scale: 2, using: "price_cents / 100.0"
    rename_column :products, :price_cents, :price
    change_column_null :products, :price, false
    change_column_null :products, :name, false
    change_column_default :products, :stock, 0
    change_column_null :products, :stock, false, 0
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
