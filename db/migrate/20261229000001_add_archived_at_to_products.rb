class AddArchivedAtToProducts < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :archived_at, :datetime
  end
end
