import Foundation

final class Customer: Codable, Hashable {
    
    let id: String
    var name: String
    var email: String
    
    init(id: String,
         name: String,
         email: String) {
        
        self.id = id
        self.name = name
        self.email = email
    }
    
    static func == (lhs: Customer, rhs: Customer) -> Bool {
        return lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
