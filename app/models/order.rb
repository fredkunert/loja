class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items

  def total
    order_items.sum("unit_price * quantity")
  end
end
