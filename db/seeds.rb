if Rails.env.development? && Product.none?
  Product.create!(
    name: "Camiseta básica",
    code: "CAM-001",
    description: "Camiseta de algodão, tamanho M",
    price: 49.90,
    stock: 5
  )

  Product.create!(
    name: "Caneca branca",
    code: "CAN-001",
    description: "Caneca de cerâmica, 300 ml",
    price: 29.90,
    stock: 0
  )
end
