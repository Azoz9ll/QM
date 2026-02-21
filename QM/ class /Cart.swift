final class Cart: Codable {
    
    static let shared = Cart(id: "local-cart", userId: "current-user")
    
    let id: String
    let userId: String
    var items: [CartItem]
    
    init(id: String, userId: String, items: [CartItem] = []) {
        self.id = id
        self.userId = userId
        self.items = items
    }
    
    var totalAmount: Double {
        return items.reduce(0) { $0 + $1.totalPrice }
    }
    
    func add(product: Product, quantity: Int = 1) {
        if let index = items.firstIndex(where: { $0.product.id == product.id }) {
            items[index].quantity += quantity
        } else {
            let item = CartItem(product: product, quantity: quantity)
            items.append(item)
        }
    }
}
