//
//  LoginViewController.swift
//  QM
//
//  Created by abdulaziz on 19/02/2026.
//

import SwiftUI
import UIKit
//class login
class LoginViewController: UIViewController {

    let emailField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(type: .system)
    let registerButton = UIButton(type: .system)
    let titleLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemGroupedBackground

        titleLabel.text = "QM"
        titleLabel.font = UIFont.systemFont(ofSize: 80, weight: .heavy)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .black
        titleLabel.alpha = 0

        configureTextField(emailField, placeholder: "Email")
        emailField.keyboardType = .emailAddress

        configureTextField(passwordField, placeholder: "Password")
        passwordField.isSecureTextEntry = true

        configurePrimaryButton(loginButton, title: "Login")
        configureSecondaryButton(registerButton, title: "Create Account")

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

        UIView.animate(withDuration: 1.0) {
            self.titleLabel.alpha = 1
        }
    }


    private func configureTextField(_ textField: UITextField, placeholder: String) {
        textField.placeholder = placeholder
        textField.backgroundColor = .white
        textField.textColor = .black
        textField.layer.cornerRadius = 14
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        textField.autocapitalizationType = .none
        textField.setLeftPaddingPoints(16)
        textField.heightAnchor.constraint(equalToConstant: 55).isActive = true
        textField.layer.shadowColor = UIColor.black.cgColor
        textField.layer.shadowOpacity = 0.05
        textField.layer.shadowOffset = CGSize(width: 0, height: 2)
        textField.layer.shadowRadius = 4
    }

    private func configurePrimaryButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.backgroundColor = .black
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.heightAnchor.constraint(equalToConstant: 55).isActive = true
    }

    private func configureSecondaryButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.backgroundColor = .white
        button.setTitleColor(.black, for: .normal)
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.black.cgColor
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        button.heightAnchor.constraint(equalToConstant: 55).isActive = true
    }
        
    @objc func loginTapped() {
        login(email: emailField.text ?? "", password: passwordField.text ?? "")
    }
    //API login for server php
    func login(email: String, password: String) {
        guard let url = URL(string: "http://localhost:8000/login.php") else { return }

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
           //API register new acaent
    func register(fullName: String, email: String, password: String) {
        guard let url = URL(string: "http://localhost:8000/register.php") else { return }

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


extension UITextField {
    func setLeftPaddingPoints(_ amount:CGFloat){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        leftView = paddingView
        leftViewMode = .always
    }
}

#Preview {
    LoginViewController()
}

