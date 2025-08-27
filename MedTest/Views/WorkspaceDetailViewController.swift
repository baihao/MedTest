import UIKit
import Combine
import PhotosUI

// 导入所需的模型
import Foundation

class WorkspaceDetailViewController: UIViewController {
    
    // MARK: - UI Components
    private let tableView = UITableView()
    private let addReportButton = UIButton(type: .system)
    private let refreshControl = UIRefreshControl()
    
    // MARK: - Properties
    private let workspace: Workspace
    private let viewModel = WorkspaceDetailViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var hasLoadedInitialData = false
    private var isLoadingData = false
    private var processingStatusTimer: Timer?
    
    // MARK: - Initialization
    init(workspace: Workspace) {
        self.workspace = workspace
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        setupConstraints()
        
        // 加载数据（如果还没有加载过且当前没有在加载）
        if !hasLoadedInitialData && !isLoadingData {
            isLoadingData = true
            Task {
                await viewModel.loadLabReports(workspaceId: workspace.id)
                hasLoadedInitialData = true
                isLoadingData = false
            }
        }
        
        // 启动OCR数据处理状态检查定时器
        startProcessingStatusTimer()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 停止定时器以节省资源
        stopProcessingStatusTimer()
    }
    
    deinit {
        stopProcessingStatusTimer()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Constants.Colors.background
        
        // 设置导航栏
        title = workspace.name
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "导出",
            style: .plain,
            target: self,
            action: #selector(exportTapped)
        )
        
        // 设置添加报告按钮
        addReportButton.setTitle("📷 添加化验单", for: .normal)
        addReportButton.titleLabel?.font = Constants.Fonts.button
        addReportButton.backgroundColor = Constants.Colors.primary
        addReportButton.setTitleColor(.white, for: .normal)
        addReportButton.layer.cornerRadius = Constants.UI.cornerRadius
        addReportButton.addTarget(self, action: #selector(addReportTapped), for: .touchUpInside)
        
        // 设置TableView
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(LabReportCell.self, forCellReuseIdentifier: "LabReportCell")
        tableView.register(ProcessingLabReportCell.self, forCellReuseIdentifier: "ProcessingLabReportCell")
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        
        // 添加子视图
        view.addSubview(addReportButton)
        view.addSubview(tableView)
    }
    
    private func setupBindings() {
        // 绑定实验室报告数据
        viewModel.$labReports
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        // 绑定处理中的报告数据
        viewModel.$processingReports
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        // 绑定加载状态
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.addReportButton.isEnabled = !isLoading
                if isLoading {
                    self?.addReportButton.setTitle("加载中...", for: .normal)
                } else {
                    self?.addReportButton.setTitle("📷 添加化验单", for: .normal)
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
        addReportButton.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 添加报告按钮约束
            addReportButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.UI.standardSpacing),
            addReportButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.UI.standardSpacing),
            addReportButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.UI.standardSpacing),
            addReportButton.heightAnchor.constraint(equalToConstant: Constants.UI.buttonHeight),
            
            // TableView约束
            tableView.topAnchor.constraint(equalTo: addReportButton.bottomAnchor, constant: Constants.UI.standardSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Timer Management
    private func startProcessingStatusTimer() {
        // 停止现有定时器
        stopProcessingStatusTimer()
        
        // 创建新的定时器，每10秒检查一次OCR数据处理状态
        processingStatusTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            // 检查OCR数据处理状态
            Task {
                await self.viewModel.checkOCRDataProcessingStatus(workspaceId: self.workspace.id)
            }
        }
        
        print("OCR数据处理状态检查定时器已启动，每10秒检查一次")
    }
    
    private func stopProcessingStatusTimer() {
        processingStatusTimer?.invalidate()
        processingStatusTimer = nil
        print("OCR数据处理状态检查定时器已停止")
    }
    
    // MARK: - Actions
    @objc private func addReportTapped() {
        showImagePicker()
    }
    
    private func showImagePicker() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    @objc private func exportTapped() {
        // TODO: 实现导出功能
        showInfoAlert(message: "导出功能开发中...")
    }
    
    @objc private func refreshData() {
        // 如果正在加载任何数据，直接返回
        guard !isLoadingData else { return }
        
        // 重置加载状态，允许重新加载
        hasLoadedInitialData = false
        isLoadingData = true
        Task {
            await viewModel.refresh(workspaceId: workspace.id)
            hasLoadedInitialData = true
            isLoadingData = false
        }
    }
    
    // MARK: - Alerts
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "错误", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showInfoAlert(message: String) {
        let alert = UIAlertController(title: "提示", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension WorkspaceDetailViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.processingReports.count + viewModel.labReports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let processingCount = viewModel.processingReports.count
        
        if indexPath.row < processingCount {
            // 处理中的报告
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProcessingLabReportCell", for: indexPath) as! ProcessingLabReportCell
            let processingReport = viewModel.processingReports[indexPath.row]
            cell.configure(with: processingReport)
            return cell
        } else {
            // 已完成的报告
            let cell = tableView.dequeueReusableCell(withIdentifier: "LabReportCell", for: indexPath) as! LabReportCell
            let labReportIndex = indexPath.row - processingCount
            let labReport = viewModel.labReports[labReportIndex]
            cell.configure(with: labReport)
            return cell
        }
    }
}

// MARK: - UITableViewDelegate
extension WorkspaceDetailViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let processingCount = viewModel.processingReports.count
        
        if indexPath.row < processingCount {
            // 处理中的报告，不执行任何操作
            return
        } else {
            // 已完成的报告
            let labReportIndex = indexPath.row - processingCount
            let labReport = viewModel.labReports[labReportIndex]
            
            // 导航到实验室报告详情页面
            let detailVC = LabReportDetailViewController(labReportId: labReport.id)
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }
}

// MARK: - PHPickerViewControllerDelegate
extension WorkspaceDetailViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        guard let result = results.first else { return }
        
        // 加载选中的图片
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] (object, error) in
            DispatchQueue.main.async {
                if let image = object as? UIImage,
                   let imageData = image.jpegData(compressionQuality: 0.8) {
                    self?.processSelectedImage(imageData: imageData)
                } else {
                    self?.showErrorAlert(message: "无法加载选中的图片")
                }
            }
        }
    }
    
    private func processSelectedImage(imageData: Data) {
        Task {
            do {
                // 1. 先进行OCR识别和上传
                let response = try await viewModel.uploadOCRData(workspaceId: workspace.id, imageData: imageData)
                
                // 2. 获得服务器返回的ocrdataId
                guard let firstOCRData = response.data.ocrData.first else {
                    showErrorAlert(message: "服务器未返回OCR数据ID")
                    return
                }
                
                let ocrdataId = firstOCRData.id
                
                // 3. 从imageData重新创建UIImage用于压缩和保存
                guard let image = UIImage(data: imageData) else {
                    showErrorAlert(message: "无法处理图片数据")
                    return
                }
                
                // 4. 使用真实的ocrdataId压缩并保存图片到本地
                let imagePath = try ImageStorageManager.shared.saveCompressedImage(image, ocrdataId: ocrdataId)
                
                // 5. 添加处理中的报告到列表顶部
                viewModel.addProcessingReport(
                    ocrDataId: ocrdataId,
                    reportImage: firstOCRData.reportImage
                )
                
                print("图片已保存: ocrdataId=\(ocrdataId), 路径=\(imagePath)")
                
                showInfoAlert(message: "图片上传成功，正在处理中...")
                
            } catch {
                showErrorAlert(message: "上传失败: \(error.localizedDescription)")
            }
        }
    }
}
