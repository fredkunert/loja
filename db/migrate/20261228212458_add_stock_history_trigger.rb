class AddStockHistoryTrigger < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      CREATE FUNCTION record_stock_movement()
      RETURNS trigger
      LANGUAGE plpgsql
      AS $$
      BEGIN
        INSERT INTO stock_movements (
          product_id, previous_stock, new_stock,
          quantity_change, created_at, updated_at
        )
        VALUES (
          NEW.id, OLD.stock, NEW.stock,
          NEW.stock - OLD.stock, statement_timestamp(), statement_timestamp()
        );

        RETURN NEW;
      END;
      $$;
    SQL

    execute <<~SQL
      CREATE TRIGGER products_stock_history
      AFTER UPDATE OF stock ON products
      FOR EACH ROW
      WHEN (OLD.stock IS DISTINCT FROM NEW.stock)
      EXECUTE FUNCTION record_stock_movement();
    SQL
  end

  def down
    execute "DROP TRIGGER products_stock_history ON products"
    execute "DROP FUNCTION record_stock_movement()"
  end
end