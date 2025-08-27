import UIKit

class ProcessingLabReportCell: UITableViewCell {
    
    // MARK: - UI Components
    private let thumbnailImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let processingIndicator = UIActivityIndicatorView(style: .medium)
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        accessoryType = .none // 不显示导航箭头
        
        // 设置缩略图
        thumbnailImageView.backgroundColor = Constants.Colors.lightGray
        thumbnailImageView.layer.cornerRadius = 8
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true
        
        // 设置标题标签
        titleLabel.font = Constants.Fonts.title
        titleLabel.textColor = Constants.Colors.text
        titleLabel.numberOfLines = 1
        titleLabel.text = "正在提取中"
        
        // 设置副标题标签
        subtitleLabel.font = Constants.Fonts.subtitle
        subtitleLabel.textColor = Constants.Colors.secondaryText
        subtitleLabel.numberOfLines = 1
        
        // 设置处理指示器
        processingIndicator.color = Constants.Colors.primary
        processingIndicator.startAnimating()
        
        // 添加子视图
        contentView.addSubview(thumbnailImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(processingIndicator)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        thumbnailImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        processingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 缩略图约束
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            thumbnailImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            thumbnailImageView.widthAnchor.constraint(equalToConstant: 50),
            thumbnailImageView.heightAnchor.constraint(equalToConstant: 50),
            
            // 标题标签约束
            titleLabel.leadingAnchor.constraint(equalTo: thumbnailImageView.trailingAnchor, constant: Constants.UI.standardSpacing),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: processingIndicator.leadingAnchor, constant: -Constants.UI.standardSpacing),
            
            // 副标题标签约束
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            // 处理指示器约束
            processingIndicator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            processingIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            processingIndicator.widthAnchor.constraint(equalToConstant: 20),
            processingIndicator.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    // MARK: - Configuration
    func configure(with processingReport: ProcessingLabReport) {
        // 格式化创建时间
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        dateFormatter.locale = Locale(identifier: "zh_CN")
        
        subtitleLabel.text = dateFormatter.string(from: processingReport.createdAt)
        
        // 从本地获取图片
        if let image = ImageStorageManager.shared.getImage(for: processingReport.ocrDataId) {
            thumbnailImageView.image = image
            thumbnailImageView.contentMode = .scaleAspectFill
        } else {
            // 如果本地没有图片，显示默认图标
            thumbnailImageView.image = UIImage(systemName: "doc.text")
            thumbnailImageView.tintColor = Constants.Colors.primary
        }
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = "正在提取中"
        subtitleLabel.text = nil
        thumbnailImageView.image = nil
        processingIndicator.startAnimating()
    }
}
