import UIKit

final class CartViewController: UIViewController, UITableViewDataSource {
    
    private let tableView = UITableView()
    private let totalLabel = UILabel()
    private var cartItems: [CartItemResponse] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "My Cart"
        view.backgroundColor = .white
        
        setupTableView()
        setupTotalLabel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchCart()
    }
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupTotalLabel() {
        totalLabel.font = UIFont.boldSystemFont(ofSize: 20)
        totalLabel.textAlignment = .center
        totalLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(totalLabel)
        
        NSLayoutConstraint.activate([
            totalLabel.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 20),
            totalLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            totalLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            totalLabel.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func updateTotal(with total: Double) {
        totalLabel.text = "Total: \(total) SAR"
    }
    
    private func fetchCart() {
        guard let customerID = UserDefaults.standard.string(forKey: "customer_id"),
              let url = URL(string: "http://localhost:8000/get_cart.php?customer_id=\(customerID)") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Cart error:", error)
                return
            }
            
            guard let data = data else { return }
            
            do {
                let decoded = try JSONDecoder().decode(CartResponse.self, from: data)
                
                DispatchQueue.main.async {
                    self.cartItems = decoded.items
                    self.tableView.reloadData()
                    self.updateTotal(with: decoded.total)
                }
                
            } catch {
                print("Cart decoding error:", error)
                print(String(data: data, encoding: .utf8) ?? "")
            }
            
        }.resume()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cartItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let item = cartItems[indexPath.row]
        
        cell.textLabel?.text = item.name
        cell.detailTextLabel?.text = "Qty: \(item.quantity) - \(item.total) SAR"
        
        cell.imageView?.image = nil
        
        if let url = URL(string: "http://localhost:8000/\(item.image_url)") {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data,
                   let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        cell.imageView?.image = image
                        cell.setNeedsLayout()
                    }
                }
            }.resume()
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {

        if editingStyle == .delete {
            let item = cartItems[indexPath.row]
            deleteCartItem(named: item.name)
        }
    }

    private func deleteCartItem(named productName: String) {

        guard let customerID = UserDefaults.standard.string(forKey: "customer_id"),
              let url = URL(string: "http://localhost:8000/delete_cart_item.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded",
                         forHTTPHeaderField: "Content-Type")

        let body = "customer_id=\(customerID)&product_name=\(productName)"
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                print("Delete error:", error)
                return
            }

            DispatchQueue.main.async {
                self.fetchCart()
            }

        }.resume()
    }
}

struct CartResponse: Codable {
    let items: [CartItemResponse]
    let total: Double
}

struct CartItemResponse: Codable {
    let name: String
    let image_url: String
    let quantity: Int
    let total: Double
}
#Preview {
    CartViewController()
}
