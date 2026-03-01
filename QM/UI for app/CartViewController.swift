import UIKit
//واجة المستخدم للسله
//Class view
final class CartViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    private let tableView = UITableView()
    private let totalLabel = UILabel()
    private var cartItems: [CartItemResponse] = []
    private let bottomContainer = UIView()
    private let checkoutButton = UIButton(type: .system)
    private let emptyStateLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "My Cart"
        view.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 247/255, alpha: 1)
        navigationController?.navigationBar.prefersLargeTitles = false
        
        setupTableView()
        setupTotalLabel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchCart()
    }
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -120)
        ])
    }
    
    private func setupTotalLabel() {
        bottomContainer.backgroundColor = .white
        bottomContainer.layer.cornerRadius = 24
        bottomContainer.layer.shadowColor = UIColor.black.cgColor
        bottomContainer.layer.shadowOpacity = 0.08
        bottomContainer.layer.shadowRadius = 15
        bottomContainer.layer.shadowOffset = CGSize(width: 0, height: -4)
        bottomContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomContainer)

        totalLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        totalLabel.textColor = .black
        totalLabel.translatesAutoresizingMaskIntoConstraints = false

        checkoutButton.setTitle("Checkout", for: .normal)
        checkoutButton.backgroundColor = .black
        checkoutButton.setTitleColor(.white, for: .normal)
        checkoutButton.layer.cornerRadius = 16
        checkoutButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        checkoutButton.translatesAutoresizingMaskIntoConstraints = false

        bottomContainer.addSubview(totalLabel)
        bottomContainer.addSubview(checkoutButton)
        checkoutButton.addTarget(self, action: #selector(checkoutTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            bottomContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottomContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            bottomContainer.heightAnchor.constraint(equalToConstant: 80),

            totalLabel.leadingAnchor.constraint(equalTo: bottomContainer.leadingAnchor, constant: 20),
            totalLabel.centerYAnchor.constraint(equalTo: bottomContainer.centerYAnchor),

            checkoutButton.trailingAnchor.constraint(equalTo: bottomContainer.trailingAnchor, constant: -20),
            checkoutButton.centerYAnchor.constraint(equalTo: bottomContainer.centerYAnchor),
            checkoutButton.widthAnchor.constraint(equalToConstant: 120),
            checkoutButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func updateTotal(with total: Double) {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formatted = formatter.string(from: NSNumber(value: total)) ?? "\(total)"
        totalLabel.text = "﷼ \(formatted)"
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
                    self.emptyStateLabel.removeFromSuperview()
                    if self.cartItems.isEmpty {
                        self.showEmptyState()
                    }
                    self.updateTotal(with: decoded.total)
                }
                
            } catch {
                print("Cart decoding error:", error)
                print(String(data: data, encoding: .utf8) ?? "")
            }
            
        }.resume()
    }
    
    private func showEmptyState() {
        emptyStateLabel.text = "Your cart is empty 🛍️"
        emptyStateLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        emptyStateLabel.textColor = .darkGray
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateLabel)

        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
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
        
        cell.layer.cornerRadius = 16
        cell.layer.masksToBounds = true
        cell.backgroundColor = .white
        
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
    @objc private func checkoutTapped() {
        if cartItems.isEmpty {
            let alert = UIAlertController(title: "Cart Empty",
                                          message: "Please add items before checkout.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        let alert = UIAlertController(title: "Checkout",
                                      message: "Proceed to secure payment?",
                                      preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Pay", style: .default) { _ in
            self.handlePayment()
        })

        present(alert, animated: true)
    }

    private func handlePayment() {
        let successAlert = UIAlertController(title: "Success 🎉",
                                             message: "Payment completed successfully.",
                                             preferredStyle: .alert)
        successAlert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.cartItems.removeAll()
            self.tableView.reloadData()
            self.updateTotal(with: 0)
            self.showEmptyState()
        })
        present(successAlert, animated: true)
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
