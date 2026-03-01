//
//  ProductDetailViewController.swift
//  QM
//
//  Created by abdulaziz on 21/02/2026.
//

import UIKit
import PassKit
// faill details
class ProductDetailViewController: UIViewController, PKPaymentAuthorizationViewControllerDelegate {

    var product: Product?

    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let priceLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let addButton = UIButton(type: .system)
    private let buyButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
        configure()
    }

    private func setupUI() {

        view.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 247/255, alpha: 1)

        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = .boldSystemFont(ofSize: 26)
        nameLabel.numberOfLines = 2
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        priceLabel.font = .systemFont(ofSize: 30, weight: .heavy)
        priceLabel.textColor = .black
        priceLabel.translatesAutoresizingMaskIntoConstraints = false

        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.textColor = .darkGray
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        buyButton.setTitle("Buy Now", for: .normal)
        buyButton.backgroundColor = .black
        buyButton.setTitleColor(.white, for: .normal)
        buyButton.layer.cornerRadius = 18
        buyButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        buyButton.translatesAutoresizingMaskIntoConstraints = false

        addButton.setTitle("Add to Cart", for: .normal)
        addButton.setTitleColor(.black, for: .normal)
        addButton.layer.cornerRadius = 18
        addButton.layer.borderWidth = 1.5
        addButton.layer.borderColor = UIColor.black.cgColor
        addButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        addButton.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(imageView)
        view.addSubview(nameLabel)
        view.addSubview(priceLabel)
        view.addSubview(descriptionLabel)
        view.addSubview(buyButton)
        view.addSubview(addButton)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.75),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),

            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 24),
            nameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            nameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),

            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 14),
            priceLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),

            descriptionLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 18),
            descriptionLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),

            buyButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 36),
            buyButton.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            buyButton.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            buyButton.heightAnchor.constraint(equalToConstant: 56),

            addButton.topAnchor.constraint(equalTo: buyButton.bottomAnchor, constant: 14),
            addButton.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            addButton.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            addButton.heightAnchor.constraint(equalToConstant: 56)
        ])

        addButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        buyButton.addTarget(self, action: #selector(buyNowTapped), for: .touchUpInside)
    }

    private func configure() {
        guard let product = product else { return }

        nameLabel.text = product.name
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formatted = formatter.string(from: NSNumber(value: product.price)) ?? "\(product.price)"
        priceLabel.text = "\(formatted) SAR"
        descriptionLabel.text = product.description

        if let url = URL(string: "http://localhost:8000/\(product.imageUrl)") {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data {
                    DispatchQueue.main.async {
                        self.imageView.image = UIImage(data: data)
                    }
                }
            }.resume()
        }
    }

    @objc private func addToCartTapped() {
        guard let product = product,
              let customerID = UserDefaults.standard.string(forKey: "customer_id"),
              let url = URL(string: "http://localhost:8000/add_to_cart.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "customer_id=\(customerID)&product_id=\(product.id)&quantity=1"
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Add to cart error:", error)
                return
            }

            DispatchQueue.main.async {
                let alert = UIAlertController(title: "Success",
                                              message: "Product added to cart",
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
            }
        }.resume()
    }

    @objc private func buyNowTapped() {
        guard PKPaymentAuthorizationViewController.canMakePayments(),
              let product = product else { return }

        let request = PKPaymentRequest()
        request.merchantIdentifier = "merchant.com.qm.store"
        request.supportedNetworks = [.visa, .masterCard, .mada]
        request.merchantCapabilities = .capability3DS
        request.countryCode = "SA"
        request.currencyCode = "SAR"

        let amount = NSDecimalNumber(value: product.price)
        request.paymentSummaryItems = [
            PKPaymentSummaryItem(label: product.name, amount: amount),
            PKPaymentSummaryItem(label: "QM Store", amount: amount)
        ]

        guard let paymentVC = PKPaymentAuthorizationViewController(paymentRequest: request) else { return }
        paymentVC.delegate = self
        present(paymentVC, animated: true)
    }

    func paymentAuthorizationViewController(_ controller: PKPaymentAuthorizationViewController,
                                            didAuthorizePayment payment: PKPayment,
                                            handler completion: @escaping (PKPaymentAuthorizationResult) -> Void) {
        completion(PKPaymentAuthorizationResult(status: .success, errors: nil))
    }

    func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
        controller.dismiss(animated: true)
    }
}

#Preview {
    ProductDetailViewController()
}
