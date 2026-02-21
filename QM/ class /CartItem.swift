import Foundation

final class CartItem: Codable {
    
    let product: Product
    var quantity: Int
    
    init(product: Product, quantity: Int) {
        self.product = product
        self.quantity = quantity
    }
    
    var totalPrice: Double {
        return product.price * Double(quantity)
    }
}
