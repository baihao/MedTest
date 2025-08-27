import UIKit
import Combine

class WorkspaceListViewController: UIViewController {
    
    // MARK: - UI Components
    private let tableView = UITableView()
    private let createButton = UIButton(type: .system)
    private let refreshControl = UIRefreshControl()
    
    // MARK: - Properties
    private let viewModel = WorkspaceListViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        setupConstraints()
        
        // 加载工作空间数据
        Task {
            await viewModel.loadWorkspaces()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
        // 每次页面显示时刷新数据
        Task {
            await viewModel.loadWorkspaces()
        }
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Constants.Colors.background
        
        // 设置导航栏
        title = "我的工作空间"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "注销",
            style: .plain,
            target: self,
            action: #selector(logoutTapped)
        )
        navigationItem.hidesBackButton = true
        
        // 设置创建按钮
        createButton.setTitle("+ 创建新工作空间", for: .normal)
        createButton.titleLabel?.font = Constants.Fonts.button
        createButton.backgroundColor = Constants.Colors.primary
        createButton.setTitleColor(.white, for: .normal)
        createButton.layer.cornerRadius = Constants.UI.cornerRadius
        createButton.addTarget(self, action: #selector(createWorkspaceTapped), for: .touchUpInside)
        
        // 设置TableView
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(WorkspaceCell.self, forCellReuseIdentifier: "WorkspaceCell")
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        
        // 添加子视图
        view.addSubview(createButton)
        view.addSubview(tableView)
    }
    
    private func setupBindings() {
        // 绑定工作空间数据
        viewModel.$workspaces
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        // 绑定加载状态
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.createButton.isEnabled = !isLoading
                if isLoading {
                    self?.createButton.setTitle("创建中...", for: .normal)
                } else {
                    self?.createButton.setTitle("+ 创建新工作空间", for: .normal)
                }
            }
            .store(in: &cancellables)
        
        // 绑定错误消息
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let errorMessage = errorMessage {
                    self?.showErrorAlert(message: errorMessage)
                }
            }
            .store(in: &cancellables)
        
        // 绑定刷新状态
        viewModel.$isRefreshing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isRefreshing in
                if !isRefreshing {
                    self?.refreshControl.endRefreshing()
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupConstraints() {
        createButton.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 创建按钮约束
            createButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.UI.standardSpacing),
            createButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.UI.standardSpacing),
            createButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.UI.standardSpacing),
            createButton.heightAnchor.constraint(equalToConstant: Constants.UI.buttonHeight),
            
            // TableView约束
            tableView.topAnchor.constraint(equalTo: createButton.bottomAnchor, constant: Constants.UI.standardSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func createWorkspaceTapped() {
        showCreateWorkspaceAlert()
    }
    
    @objc private func logoutTapped() {
        showLogoutAlert()
    }
    
    @objc private func refreshData() {
        Task {
            await viewModel.refresh()
        }
    }
    
    // MARK: - Alerts
    private func showCreateWorkspaceAlert() {
        let alert = UIAlertController(title: "创建新工作空间", message: "请输入工作空间名称", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "工作空间名称"
            textField.font = Constants.Fonts.textField
        }
        
        let createAction = UIAlertAction(title: "创建", style: .default) { [weak self] _ in
            guard let textField = alert.textFields?.first,
                  let name = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !name.isEmpty else {
                return
            }
            
            Task {
                let success = await self?.viewModel.createWorkspace(name: name) ?? false
                if success {
                    self?.showSuccessAlert(message: "工作空间创建成功")
                }
            }
        }
        
        let cancelAction = UIAlertAction(title: "取消", style: .cancel)
        
        alert.addAction(createAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    private func showLogoutAlert() {
        let alert = UIAlertController(title: "确认注销", message: "确定要注销当前账号吗？", preferredStyle: .alert)
        
        let logoutAction = UIAlertAction(title: "注销", style: .destructive) { [weak self] _ in
            self?.performLogout()
        }
        
        let cancelAction = UIAlertAction(title: "取消", style: .cancel)
        
        alert.addAction(logoutAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "错误", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAlert(message: String) {
        let alert = UIAlertController(title: "成功", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Logout
    private func performLogout() {
        viewModel.logout()
        
        // 直接pop回登录页面
        navigationController?.popToRootViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension WorkspaceListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.workspaces.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "WorkspaceCell", for: indexPath) as! WorkspaceCell
        let workspace = viewModel.workspaces[indexPath.row]
        cell.configure(with: workspace)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension WorkspaceListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let workspace = viewModel.workspaces[indexPath.row]
        let detailViewController = WorkspaceDetailViewController(workspace: workspace)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            Task {
                await viewModel.deleteWorkspace(at: IndexSet(integer: indexPath.row))
            }
        }
    }
    
    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        return "删除"
    }
}
