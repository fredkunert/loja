require "test_helper"

class CartsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post login_path, params: { email: customers(:one).email, password: "senha1234" }
    assert_redirected_to cart_path
  end

  test "removed products can be reviewed before buying the remaining items" do
    product = products(:one)
    2.times { post cart_items_path, params: { product_id: product.id } }
    post cart_items_path, params: { product_id: products(:two).id }
    products(:two).destroy!

    assert_no_difference("Order.count") { post checkout_path }
    follow_redirect!
    assert_select "p", text: /indisponíveis foram removidos/
    assert_select "article", count: 1

    assert_difference("Order.count", 1) { post checkout_path }
    order = customers(:one).orders.sole
    item = order.order_items.sole
    assert_equal [product.code, product.name, product.price, 2],
                 [item.product_code, item.product_name, item.unit_price, item.quantity]
    assert_equal 3, product.reload.stock
    product.destroy!
    assert_equal 25, order.total
    follow_redirect!
    assert_select "p", text: "Seu carrinho está vazio."
  end

  test "insufficient stock rolls back the whole order and keeps the cart" do
    first, last = Product.order(:id).to_a
    [first, last].each { |product| post cart_items_path, params: { product_id: product.id } }
    last.update!(stock: 0)

    assert_no_difference([ "Order.count", "OrderItem.count" ]) { post checkout_path }
    assert_equal first.stock, first.reload.stock
    follow_redirect!
    assert_select "article", count: 2
  end
end
