import UIKit
import Combine

class LoginViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let logoImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    private let usernameTextField = UITextField()
    private let passwordTextField = UITextField()
    private let loginButton = UIButton(type: .system)
    private let registerButton = UIButton(type: .system)
    
    private let serverStatusView = UIView()
    private let serverStatusLabel = UILabel()
    private let serverStatusIndicator = UIView()
    
    private let loadingView = UIActivityIndicatorView(style: .large)
    // 移除 errorLabel，改用 popup 显示错误
    
    // MARK: - Properties
    private let viewModel = LoginViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        setupConstraints()
        
        // 启动时检查服务器状态
        Task {
            await viewModel.checkServerHealth()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // Logo and Title
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.image = UIImage(systemName: "cross.case.fill")
        logoImageView.tintColor = UIColor.systemBlue
        logoImageView.contentMode = .scaleAspectFit
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "欢迎使用"
        titleLabel.font = Constants.Fonts.title
        titleLabel.textColor = UIColor.label
        titleLabel.textAlignment = .center
        
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "安全便捷的检验报告管理"
        subtitleLabel.font = Constants.Fonts.subtitle
        subtitleLabel.textColor = UIColor.secondaryLabel
        subtitleLabel.textAlignment = .center
        
        // Text Fields
        setupTextField(usernameTextField, placeholder: "手机号", icon: "person.fill")
        setupTextField(passwordTextField, placeholder: "密码", icon: "lock.fill", isSecure: true)
        
        // Buttons
        setupButton(loginButton, title: "登录", isPrimary: true)
        setupButton(registerButton, title: "还没有账号？立即注册", isPrimary: false)
        
        // Server Status
        setupServerStatusView()
        
        // Loading
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        loadingView.hidesWhenStopped = true
        
        // Add to view hierarchy
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(logoImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(usernameTextField)
        contentView.addSubview(passwordTextField)
        contentView.addSubview(loginButton)
        contentView.addSubview(registerButton)
        contentView.addSubview(serverStatusView)
        contentView.addSubview(loadingView)
        
        // Actions
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(registerButtonTapped), for: .touchUpInside)
        
        // Text field delegates
        usernameTextField.delegate = self
        passwordTextField.delegate = self
    }
    
    private func setupTextField(_ textField: UITextField, placeholder: String, icon: String, isSecure: Bool = false) {
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = placeholder
        textField.font = Constants.Fonts.textField
        textField.borderStyle = .roundedRect
        textField.backgroundColor = UIColor.systemGray6
        textField.isSecureTextEntry = isSecure
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        
        // Add icon
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = UIColor.systemGray
        iconView.contentMode = .scaleAspectFit
        textField.leftView = iconView
        textField.leftViewMode = .always
        
        // Add padding
        textField.leftView?.frame = CGRect(x: 0, y: 0, width: 40, height: 20)
    }
    
    private func setupButton(_ button: UIButton, title: String, isPrimary: Bool) {
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = Constants.Fonts.button
        button.layer.cornerRadius = Constants.UI.cornerRadius
        button.layer.masksToBounds = true
        
        if isPrimary {
            button.backgroundColor = UIColor.systemBlue
            button.setTitleColor(UIColor.white, for: .normal)
        } else {
            button.backgroundColor = UIColor.clear
            button.setTitleColor(UIColor.systemBlue, for: .normal)
        }
    }
    
    private func setupServerStatusView() {
        serverStatusView.translatesAutoresizingMaskIntoConstraints = false
        serverStatusView.backgroundColor = UIColor.systemGray6
        serverStatusView.layer.cornerRadius = 8
        
        serverStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        serverStatusLabel.font = Constants.Fonts.caption
        serverStatusLabel.text = "检查服务器状态..."
        
        serverStatusIndicator.translatesAutoresizingMaskIntoConstraints = false
        serverStatusIndicator.backgroundColor = UIColor.systemGray
        serverStatusIndicator.layer.cornerRadius = 6
        
        serverStatusView.addSubview(serverStatusLabel)
        serverStatusView.addSubview(serverStatusIndicator)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Logo
            logoImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 60),
            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 80),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: Constants.UI.standardSpacing),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            
            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.UI.smallSpacing),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            
            // Username TextField
            usernameTextField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: Constants.UI.extraLargeSpacing),
            usernameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            usernameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            usernameTextField.heightAnchor.constraint(equalToConstant: Constants.UI.textFieldHeight),
            
            // Password TextField
            passwordTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: Constants.UI.standardSpacing),
            passwordTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            passwordTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            passwordTextField.heightAnchor.constraint(equalToConstant: Constants.UI.textFieldHeight),
            
            // Login Button
            loginButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: Constants.UI.largeSpacing),
            loginButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            loginButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            loginButton.heightAnchor.constraint(equalToConstant: Constants.UI.buttonHeight),
            
            // Register Button
            registerButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: Constants.UI.standardSpacing),
            registerButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // Server Status View
            serverStatusView.topAnchor.constraint(equalTo: registerButton.bottomAnchor, constant: 32),
            serverStatusView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            serverStatusView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            serverStatusView.heightAnchor.constraint(equalToConstant: 40),
            
            // Server Status Label
            serverStatusLabel.leadingAnchor.constraint(equalTo: serverStatusView.leadingAnchor, constant: 12),
            serverStatusLabel.centerYAnchor.constraint(equalTo: serverStatusView.centerYAnchor),
            
            // Server Status Indicator
            serverStatusIndicator.trailingAnchor.constraint(equalTo: serverStatusView.trailingAnchor, constant: -12),
            serverStatusIndicator.centerYAnchor.constraint(equalTo: serverStatusView.centerYAnchor),
            serverStatusIndicator.widthAnchor.constraint(equalToConstant: 12),
            serverStatusIndicator.heightAnchor.constraint(equalToConstant: 12),
            
            // Loading View
            loadingView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loadingView.topAnchor.constraint(equalTo: serverStatusView.bottomAnchor, constant: Constants.UI.standardSpacing),
            loadingView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Constants.UI.standardSpacing)
        ])
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        // Username binding
        viewModel.$username
            .receive(on: DispatchQueue.main)
            .sink { [weak self] username in
                self?.usernameTextField.text = username
            }
            .store(in: &cancellables)
        
        // Password binding
        viewModel.$password
            .receive(on: DispatchQueue.main)
            .sink { [weak self] password in
                self?.passwordTextField.text = password
            }
            .store(in: &cancellables)
        
        // Loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingView.startAnimating()
                } else {
                    self?.loadingView.stopAnimating()
                }
                self?.updateUIForLoading(isLoading)
            }
            .store(in: &cancellables)
        
        // Error message - 改为弹出 popup
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let errorMessage = errorMessage {
                    self?.showErrorPopup(message: errorMessage)
                }
            }
            .store(in: &cancellables)
        
        // Server health
        viewModel.$isServerHealthy
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isHealthy in
                self?.updateServerStatus(isHealthy)
            }
            .store(in: &cancellables)
        
        // Login success
        viewModel.$isLoggedIn
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoggedIn in
                if isLoggedIn {
                    self?.handleLoginSuccess()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - UI Updates
    private func updateUIForLoading(_ isLoading: Bool) {
        loginButton.isEnabled = !isLoading
        usernameTextField.isEnabled = !isLoading
        passwordTextField.isEnabled = !isLoading
    }
    
    // MARK: - Error Handling
    private func showErrorPopup(message: String) {
        let alert = UIAlertController(
            title: "登录失败",
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        
        // 确保在主线程显示
        DispatchQueue.main.async {
            self.present(alert, animated: true)
        }
    }
    
    private func updateServerStatus(_ isHealthy: Bool) {
        if isHealthy {
            serverStatusLabel.text = "服务器连接正常"
            serverStatusIndicator.backgroundColor = UIColor.systemGreen
        } else {
            serverStatusLabel.text = "服务器连接失败"
            serverStatusIndicator.backgroundColor = UIColor.systemRed
        }
    }
    
    private func handleLoginSuccess() {
        // 直接push到工作空间页面
        let workspaceViewController = WorkspaceListViewController()
        DispatchQueue.main.async {
            self.navigationController?.pushViewController(workspaceViewController, animated: true)
        }
    }
    
    // MARK: - Actions
    @objc private func loginButtonTapped() {
        Task {
            await viewModel.login()
        }
    }
    
    @objc private func registerButtonTapped() {
        // 这里可以跳转到注册页面
        let alert = UIAlertController(title: "注册功能", message: "注册功能正在开发中...", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension LoginViewController: UITextFieldDelegate {
    func textFieldDidChangeSelection(_ textField: UITextField) {
        if textField == usernameTextField {
            viewModel.username = textField.text ?? ""
        } else if textField == passwordTextField {
            viewModel.password = textField.text ?? ""
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            textField.resignFirstResponder()
            Task {
                await viewModel.login()
            }
        }
        return true
    }
}
