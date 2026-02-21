//
//  LoginViewController.swift
//  QM
//
//  Created by abdulaziz on 19/02/2026.
//

import SwiftUI
import UIKit

class LoginViewController: UIViewController {

    let emailField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(type: .system)
    let registerButton = UIButton(type: .system)
    let titleLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        titleLabel.text = "QM"
        titleLabel.font = UIFont.systemFont(ofSize: 100, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .black

        emailField.placeholder = "Email"
        emailField.borderStyle = .roundedRect
        emailField.autocapitalizationType = .none
        emailField.keyboardType = .emailAddress

        passwordField.placeholder = "Password"
        passwordField.isSecureTextEntry = true
        passwordField.borderStyle = .roundedRect
        passwordField.autocapitalizationType = .none

        loginButton.setTitle("Login Account", for: .normal)
        loginButton.backgroundColor = .systemBlue
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.layer.cornerRadius = 8
        loginButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)

        registerButton.setTitle("Create New Account", for: .normal)
        registerButton.backgroundColor = .systemGreen
        registerButton.setTitleColor(.white, for: .normal)
        registerButton.layer.cornerRadius = 8
        registerButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)

        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, emailField, passwordField, loginButton, registerButton])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30)
        ])
    }
        
    @objc func loginTapped() {
        login(email: emailField.text ?? "", password: passwordField.text ?? "")
    }
    
    func login(email: String, password: String) {
        guard let url = URL(string: "http://192.168.100.185:8000/login.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "email=\(email)&password=\(password)"
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let data = data {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let userID = json["id"] as? String {

                    UserDefaults.standard.set(userID, forKey: "customer_id")

                    DispatchQueue.main.async {
                        let productsVC = ProductsViewController()
                        self.navigationController?.pushViewController(productsVC, animated: true)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.showError(message: "Invalid email or password")
                    }
                }
            }
        }.resume()
    }

    @objc func registerTapped() {
        let email = emailField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        register(fullName: email, email: email, password: password)
    }

    func register(fullName: String, email: String, password: String) {
        guard let url = URL(string: "http://192.168.100.185:8000/register.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "full_name=\(fullName)&email=\(email)&password=\(password)"
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else { return }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let userID = json["id"] as? String {

                UserDefaults.standard.set(userID, forKey: "customer_id")

                DispatchQueue.main.async {
                    let productsVC = ProductsViewController()
                    self.navigationController?.pushViewController(productsVC, animated: true)
                }
            } else {
                DispatchQueue.main.async {
                    self.showError(message: "Registration failed. Please try again")
                }
            }
        }.resume()
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error",
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK",
                                      style: .default,
                                      handler: nil))
        present(alert, animated: true)
    }
}

#Preview {
    LoginViewController()
}
