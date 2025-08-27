import UIKit
import Combine

class LabReportDetailViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let imageContainerView = UIView()
    private let zoomableImageView = ZoomableImageView()
    private let basicInfoContainerView = UIView()
    private let patientNameLabel = UILabel()
    private let reportTimeLabel = UILabel()
    private let doctorLabel = UILabel()
    private let hospitalLabel = UILabel()
    private let itemsContainerView = UIView()
    private let itemsTableView = UITableView()
    private let saveButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    // MARK: - Properties
    private let labReportId: Int
    private let viewModel = LabReportDetailViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(labReportId: Int) {
        self.labReportId = labReportId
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
        
        // 加载数据
        Task {
            await viewModel.loadLabReportDetail(labReportId: labReportId)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Constants.Colors.background
        
        // 设置导航栏
        title = "校核结果"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "返回",
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        
        // 配置ScrollView
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        
        // 配置图片容器
        imageContainerView.backgroundColor = .white
        imageContainerView.layer.cornerRadius = Constants.UI.cornerRadius
        imageContainerView.layer.shadowColor = UIColor.black.cgColor
        imageContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        imageContainerView.layer.shadowOpacity = 0.1
        imageContainerView.layer.shadowRadius = 4
        
        // 配置基本信息容器
        basicInfoContainerView.backgroundColor = .white
        basicInfoContainerView.layer.cornerRadius = Constants.UI.cornerRadius
        
        // 配置患者姓名标签
        patientNameLabel.font = Constants.Fonts.title
        patientNameLabel.textColor = Constants.Colors.text
        patientNameLabel.text = "患者姓名: "
        
        // 配置报告时间标签
        reportTimeLabel.font = Constants.Fonts.body
        reportTimeLabel.textColor = Constants.Colors.text
        reportTimeLabel.text = "检验日期: "
        
        // 配置医生标签
        doctorLabel.font = Constants.Fonts.body
        doctorLabel.textColor = Constants.Colors.text
        doctorLabel.text = "医生: "
        
        // 配置医院标签
        hospitalLabel.font = Constants.Fonts.body
        hospitalLabel.textColor = Constants.Colors.text
        hospitalLabel.text = "医院: "
        
        // 配置化验条目容器
        itemsContainerView.backgroundColor = .white
        itemsContainerView.layer.cornerRadius = Constants.UI.cornerRadius
        
        // 配置TableView
        itemsTableView.backgroundColor = .clear
        itemsTableView.separatorStyle = .none
        itemsTableView.delegate = self
        itemsTableView.dataSource = self
        itemsTableView.register(LabReportItemCell.self, forCellReuseIdentifier: "LabReportItemCell")
        itemsTableView.isScrollEnabled = false // 禁用TableView滚动，使用ScrollView
        
        // 配置保存按钮
        saveButton.setTitle("保存修改", for: .normal)
        saveButton.titleLabel?.font = Constants.Fonts.button
        saveButton.backgroundColor = Constants.Colors.primary
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = Constants.UI.cornerRadius
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.isHidden = true
        
        // 配置加载指示器
        loadingIndicator.color = Constants.Colors.primary
        loadingIndicator.hidesWhenStopped = true
        
        // 添加子视图
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(imageContainerView)
        imageContainerView.addSubview(zoomableImageView)
        contentView.addSubview(basicInfoContainerView)
        basicInfoContainerView.addSubview(patientNameLabel)
        basicInfoContainerView.addSubview(reportTimeLabel)
        basicInfoContainerView.addSubview(doctorLabel)
        basicInfoContainerView.addSubview(hospitalLabel)
        contentView.addSubview(itemsContainerView)
        itemsContainerView.addSubview(itemsTableView)
        contentView.addSubview(saveButton)
        view.addSubview(loadingIndicator)
    }
    
    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        imageContainerView.translatesAutoresizingMaskIntoConstraints = false
        zoomableImageView.translatesAutoresizingMaskIntoConstraints = false
        basicInfoContainerView.translatesAutoresizingMaskIntoConstraints = false
        patientNameLabel.translatesAutoresizingMaskIntoConstraints = false
        reportTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        doctorLabel.translatesAutoresizingMaskIntoConstraints = false
        hospitalLabel.translatesAutoresizingMaskIntoConstraints = false
        itemsContainerView.translatesAutoresizingMaskIntoConstraints = false
        itemsTableView.translatesAutoresizingMaskIntoConstraints = false
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // ScrollView约束
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // 内容视图约束
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // 图片容器约束
            imageContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Constants.UI.standardSpacing),
            imageContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            imageContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            imageContainerView.heightAnchor.constraint(equalToConstant: 200),
            
            // 可缩放图片视图约束
            zoomableImageView.topAnchor.constraint(equalTo: imageContainerView.topAnchor, constant: 8),
            zoomableImageView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor, constant: 8),
            zoomableImageView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor, constant: -8),
            zoomableImageView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: -8),
            
            // 基本信息容器约束
            basicInfoContainerView.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: Constants.UI.standardSpacing),
            basicInfoContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            basicInfoContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            
            // 患者姓名标签约束
            patientNameLabel.topAnchor.constraint(equalTo: basicInfoContainerView.topAnchor, constant: 16),
            patientNameLabel.leadingAnchor.constraint(equalTo: basicInfoContainerView.leadingAnchor, constant: 16),
            patientNameLabel.trailingAnchor.constraint(equalTo: basicInfoContainerView.trailingAnchor, constant: -16),
            
            // 报告时间标签约束
            reportTimeLabel.topAnchor.constraint(equalTo: patientNameLabel.bottomAnchor, constant: 8),
            reportTimeLabel.leadingAnchor.constraint(equalTo: basicInfoContainerView.leadingAnchor, constant: 16),
            reportTimeLabel.trailingAnchor.constraint(equalTo: basicInfoContainerView.trailingAnchor, constant: -16),
            
            // 医生标签约束
            doctorLabel.topAnchor.constraint(equalTo: reportTimeLabel.bottomAnchor, constant: 8),
            doctorLabel.leadingAnchor.constraint(equalTo: basicInfoContainerView.leadingAnchor, constant: 16),
            doctorLabel.trailingAnchor.constraint(equalTo: basicInfoContainerView.trailingAnchor, constant: -16),
            
            // 医院标签约束
            hospitalLabel.topAnchor.constraint(equalTo: doctorLabel.bottomAnchor, constant: 8),
            hospitalLabel.leadingAnchor.constraint(equalTo: basicInfoContainerView.leadingAnchor, constant: 16),
            hospitalLabel.trailingAnchor.constraint(equalTo: basicInfoContainerView.trailingAnchor, constant: -16),
            hospitalLabel.bottomAnchor.constraint(equalTo: basicInfoContainerView.bottomAnchor, constant: -16),
            
            // 化验条目容器约束
            itemsContainerView.topAnchor.constraint(equalTo: basicInfoContainerView.bottomAnchor, constant: Constants.UI.standardSpacing),
            itemsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            itemsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            
            // TableView约束
            itemsTableView.topAnchor.constraint(equalTo: itemsContainerView.topAnchor, constant: 8),
            itemsTableView.leadingAnchor.constraint(equalTo: itemsContainerView.leadingAnchor, constant: 8),
            itemsTableView.trailingAnchor.constraint(equalTo: itemsContainerView.trailingAnchor, constant: -8),
            itemsTableView.bottomAnchor.constraint(equalTo: itemsContainerView.bottomAnchor, constant: -8),
            
            // 保存按钮约束
            saveButton.topAnchor.constraint(equalTo: itemsContainerView.bottomAnchor, constant: Constants.UI.standardSpacing),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            saveButton.heightAnchor.constraint(equalToConstant: Constants.UI.buttonHeight),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Constants.UI.standardSpacing),
            
            // 加载指示器约束
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupBindings() {
        // 绑定实验室报告数据
        viewModel.$labReport
            .receive(on: DispatchQueue.main)
            .sink { [weak self] labReport in
                self?.updateUI(with: labReport)
            }
            .store(in: &cancellables)
        
        // 绑定加载状态
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
                }
            }
            .store(in: &cancellables)
        
        // 绑定保存状态
        viewModel.$isSaving
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isSaving in
                self?.saveButton.isEnabled = !isSaving
                if isSaving {
                    self?.saveButton.setTitle("保存中...", for: .normal)
                } else {
                    self?.saveButton.setTitle("保存修改", for: .normal)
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
        
        // 绑定是否有未保存的修改
        viewModel.$hasUnsavedChanges
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasUnsavedChanges in
                self?.saveButton.isHidden = !hasUnsavedChanges
            }
            .store(in: &cancellables)
        
        // 绑定是否有图片
        viewModel.$hasImage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasImage in
                self?.imageContainerView.isHidden = !hasImage
                self?.updateItemsEditability(hasImage: hasImage)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - UI Updates
    
    private func updateUI(with labReport: LabReport?) {
        guard let labReport = labReport else { return }
        
        // 更新基本信息
        patientNameLabel.text = "患者姓名: \(labReport.patient)"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        dateFormatter.locale = Locale(identifier: "zh_CN")
        reportTimeLabel.text = "检验日期: \(dateFormatter.string(from: labReport.reportTime))"
        
        doctorLabel.text = "医生: \(labReport.doctor)"
        hospitalLabel.text = "医院: \(labReport.hospital)"
        
        // 更新图片
        if let ocrdataId = labReport.ocrdataId,
           let image = ImageStorageManager.shared.getImage(for: ocrdataId) {
            zoomableImageView.setImage(image)
        } else {
            zoomableImageView.setImage(nil)
        }
        
        // 刷新TableView
        itemsTableView.reloadData()
        
        // 更新TableView高度约束
        updateTableViewHeight()
    }
    
    private func updateTableViewHeight() {
        guard let currentLabReport = viewModel.labReport else { return }
        let itemsCount = currentLabReport.items?.count ?? 0
        let cellHeight: CGFloat = 80
        let totalHeight = CGFloat(itemsCount) * cellHeight
        
        // 更新TableView高度约束
        itemsTableView.heightAnchor.constraint(equalToConstant: totalHeight).isActive = true
    }
    
    private func updateItemsEditability(hasImage: Bool) {
        // 根据是否有图片更新条目的可编辑性
        itemsTableView.reloadData()
    }
    
    // MARK: - Actions
    
    @objc private func backButtonTapped() {
        if viewModel.hasUnsavedChanges {
            showUnsavedChangesAlert()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    @objc private func saveButtonTapped() {
        Task {
            let success = await viewModel.saveChanges()
            if success {
                await MainActor.run {
                    showSuccessAlert()
                    navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    // MARK: - Alerts
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "错误", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAlert() {
        let alert = UIAlertController(title: "成功", message: "化验单校核完成，图片资源已释放", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showUnsavedChangesAlert() {
        let alert = UIAlertController(
            title: "未保存的修改",
            message: "您有未保存的修改，确定要离开吗？",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "离开", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension LabReportDetailViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.labReport?.items?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LabReportItemCell", for: indexPath) as! LabReportItemCell
        
        guard let items = viewModel.labReport?.items else { return cell }
        let item = items[indexPath.row]
        
        cell.configure(with: item, isEditable: viewModel.hasImage) { [weak self] item, newResult in
            self?.viewModel.updateLabReportItem(item, newResult: newResult)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension LabReportDetailViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}
