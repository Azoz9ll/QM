import Foundation

final class Product: Hashable, Codable {
    
    let id: String
    var name: String
    var description: String
    var price: Double
    var stockQuantity: Int
    var imageUrl: String
    
    init(id: String,
         name: String,
         description: String,
         price: Double,
         stockQuantity: Int,
         imageUrl: String) {
        
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.stockQuantity = stockQuantity
        self.imageUrl = imageUrl
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)

        let priceString = try container.decode(String.self, forKey: .price)
        price = Double(priceString) ?? 0.0

        let stockString = try container.decode(String.self, forKey: .stockQuantity)
        stockQuantity = Int(stockString) ?? 0

        imageUrl = try container.decode(String.self, forKey: .imageUrl)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case price
        case stockQuantity = "stock_quantity"
        case imageUrl = "image_url"
    }
    
    static func == (lhs: Product, rhs: Product) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
