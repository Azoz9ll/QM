import UIKit

final class ProductsViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    private var collectionView: UICollectionView!
    
    var products: [Product] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "QM"
        let titleLabel = UILabel()
        titleLabel.text = "QM"
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = .black
        navigationItem.titleView = titleLabel
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.largeTitleDisplayMode = .never

        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 247/255, alpha: 1)
        appearance.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 22, weight: .bold)]
        // large titles disabled

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        view.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 247/255, alpha: 1)
        
        setupCollectionView()

        fetchProducts()
        
        // زر السلة يمين
        let cartButton = UIButton(type: .system)
        cartButton.setImage(UIImage(systemName: "cart.fill"), for: .normal)
        cartButton.tintColor = .black
        cartButton.backgroundColor = .white
        cartButton.layer.cornerRadius = 18
        cartButton.frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        cartButton.addTarget(self, action: #selector(openCart), for: .touchUpInside)

        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: cartButton)

        // زر تسجيل الخروج يسار بدل السهم
        let logoutButton = UIButton(type: .system)
        logoutButton.setTitle("Log out", for: .normal)
        logoutButton.setTitleColor(.black, for: .normal)
        logoutButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        logoutButton.backgroundColor = .white
        logoutButton.layer.cornerRadius = 18
        logoutButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)

        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: logoutButton)
    }
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        collectionView.register(ProductCell.self, forCellWithReuseIdentifier: "ProductCell")
        
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return products.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductCell", for: indexPath) as! ProductCell
        let product = products[indexPath.item]
        cell.configure(with: product)
        cell.addButtonAction = { [weak self] in
            self?.addToCart(productID: product.id)
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let width = (collectionView.frame.width - 16) / 2
        return CGSize(width: width, height: width + 100)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedProduct = products[indexPath.item]
        let detailVC = ProductDetailViewController()
        detailVC.product = selectedProduct
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    private func fetchProducts() {
        guard let url = URL(string: "http://localhost:8000/products.php") else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Network error:", error)
                return
            }

            guard let data = data else { return }

            do {
                let decoder = JSONDecoder()
                let decodedProducts = try decoder.decode([Product].self, from: data)

                DispatchQueue.main.async {
                    print("Products count:", decodedProducts.count)
                    self.products = decodedProducts
                    self.collectionView.reloadData()
                }
            } catch {
                print("Decoding error:", error)
                print(String(data: data, encoding: .utf8) ?? "")
            }
        }.resume()
    }
    
    private func addToCart(productID: String) {
        guard let url = URL(string: "http://localhost:8000/add_to_cart.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let customerID = UserDefaults.standard.string(forKey: "customer_id") ?? ""
        let bodyString = "customer_id=\(customerID)&product_id=\(productID)&quantity=1"
        request.httpBody = bodyString.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Add to cart error:", error)
                return
            }

            if let data = data {
                print(String(data: data, encoding: .utf8) ?? "")
            }
        }.resume()
    }

    @objc func openCart() {
        let cartVC = CartViewController()
        navigationController?.pushViewController(cartVC, animated: true)
    }
    
    @objc private func logoutTapped() {
        // امسح بيانات العربة إن رغبت
        // Cart.shared.items.removeAll()
        
        // ارجع إلى شاشة تسجيل الدخول
        if let nav = navigationController {
            // إذا كانت شاشة تسجيل الدخول هي الجذر، يكفي popToRoot
            nav.popToRootViewController(animated: true)
        } else {
            // في حال لم نكن داخل NavigationController (حالة نادرة هنا)، اعرض شاشة تسجيل الدخول
            let loginVC = LoginViewController()
            let nav = UINavigationController(rootViewController: loginVC)
            nav.modalPresentationStyle = .fullScreen
            present(nav, animated: true, completion: nil)
        }
    }
}

final class ProductCell: UICollectionViewCell {
    
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let priceLabel = UILabel()
    private let addButton = UIButton(type: .system)
    
    var addButtonAction: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.layer.cornerRadius = 22
        contentView.layer.masksToBounds = true
        
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowRadius = 15
        layer.shadowOffset = CGSize(width: 0, height: 8)
        layer.masksToBounds = false
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    private func setupUI() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = UIColor(red: 240/255, green: 240/255, blue: 245/255, alpha: 1)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        nameLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        priceLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        priceLabel.textAlignment = .center
        priceLabel.textColor = UIColor(red: 0, green: 122/255, blue: 255/255, alpha: 1)
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        addButton.setTitle("Add to Cart", for: .normal)
        addButton.backgroundColor = .black
        addButton.setTitleColor(.white, for: .normal)
        addButton.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        addButton.layer.cornerRadius = 8
        addButton.clipsToBounds = true
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
        addButton.addTarget(self, action: #selector(buttonPressed), for: .touchDown)
        addButton.addTarget(self, action: #selector(buttonReleased), for: [.touchUpInside, .touchDragExit, .touchCancel])
        
        contentView.addSubview(imageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(priceLabel)
        contentView.addSubview(addButton)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            priceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            addButton.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 8),
            addButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            addButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            addButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            addButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    func configure(with product: Product) {
        nameLabel.text = product.name
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formattedPrice = formatter.string(from: NSNumber(value: product.price)) ?? "\(product.price)"
        priceLabel.text = "﷼ \(formattedPrice)"
        
        imageView.image = UIImage(systemName: "photo")
        
        if let url = URL(string: "http://localhost:8000/\(product.imageUrl)") {
            URLSession.shared.dataTask(with: url) { data, response, error in
                guard let data = data,
                      let image = UIImage(data: data) else { return }
                
                DispatchQueue.main.async {
                    self.imageView.image = image
                }
            }.resume()
        }
    }
    
    @objc private func buttonPressed() {
        UIView.animate(withDuration: 0.12) {
            self.addButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }

    @objc private func buttonReleased() {
        UIView.animate(withDuration: 0.12) {
            self.addButton.transform = .identity
        }
    }
    
    @objc private func addTapped() {
        addButtonAction?()
    }
}
#Preview{
    ProductsViewController()
}
