//
//  ProductDetailViewController.swift
//  QM
//
//  Created by abdulaziz on 21/02/2026.
//

import UIKit
import PassKit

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

        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = .boldSystemFont(ofSize: 22)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        priceLabel.font = .systemFont(ofSize: 20)
        priceLabel.textColor = .systemBlue
        priceLabel.translatesAutoresizingMaskIntoConstraints = false

        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        addButton.setTitle("Add To Cart", for: .normal)
        addButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        addButton.backgroundColor = UIColor.systemGray.withAlphaComponent(0.25)
        addButton.setTitleColor(.black, for: .normal)
        addButton.layer.cornerRadius = 16
        addButton.layer.borderWidth = 1
        addButton.layer.borderColor = UIColor.systemGray.withAlphaComponent(0.5).cgColor
        addButton.layer.masksToBounds = true
        addButton.translatesAutoresizingMaskIntoConstraints = false

        buyButton.setTitle("Buy Now", for: .normal)
        buyButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        buyButton.backgroundColor = UIColor.systemGray.withAlphaComponent(0.25)
        buyButton.setTitleColor(.black, for: .normal)
        buyButton.layer.cornerRadius = 16
        buyButton.layer.borderWidth = 1
        buyButton.layer.borderColor = UIColor.systemGray.withAlphaComponent(0.5).cgColor
        buyButton.layer.masksToBounds = true
        buyButton.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(imageView)
        view.addSubview(nameLabel)
        view.addSubview(priceLabel)
        view.addSubview(descriptionLabel)
        view.addSubview(addButton)
        view.addSubview(buyButton)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 220),
            imageView.heightAnchor.constraint(equalToConstant: 220),

            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
            nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            priceLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            descriptionLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            addButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 30),
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            addButton.heightAnchor.constraint(equalToConstant: 55),

            buyButton.topAnchor.constraint(equalTo: addButton.bottomAnchor, constant: 15),
            buyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            buyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            buyButton.heightAnchor.constraint(equalToConstant: 55)
        ])

        addButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        buyButton.addTarget(self, action: #selector(buyNowTapped), for: .touchUpInside)
    }

    private func configure() {
        guard let product = product else { return }

        nameLabel.text = product.name
        priceLabel.text = "\(product.price) SAR"
        descriptionLabel.text = product.description

        if let url = URL(string: "http://192.168.100.185:8000/\(product.imageUrl)") {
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
              let url = URL(string: "http://192.168.100.185:8000/add_to_cart.php") else { return }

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
