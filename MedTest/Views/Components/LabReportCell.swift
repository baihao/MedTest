import UIKit

class LabReportCell: UITableViewCell {
    
    // MARK: - UI Components
    private let thumbnailImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusIndicator = UIView()
    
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
        accessoryType = .disclosureIndicator // 使用系统默认导航箭头
        
        // 设置缩略图
        thumbnailImageView.backgroundColor = Constants.Colors.lightGray
        thumbnailImageView.layer.cornerRadius = 8
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true
        
        // 设置标题标签
        titleLabel.font = Constants.Fonts.title
        titleLabel.textColor = Constants.Colors.text
        titleLabel.numberOfLines = 1
        
        // 设置副标题标签
        subtitleLabel.font = Constants.Fonts.subtitle
        subtitleLabel.textColor = Constants.Colors.secondaryText
        subtitleLabel.numberOfLines = 1
        
        // 设置状态指示器
        statusIndicator.backgroundColor = Constants.Colors.success
        statusIndicator.layer.cornerRadius = 10
        
        // 添加子视图
        contentView.addSubview(thumbnailImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(statusIndicator)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        thumbnailImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        statusIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 缩略图约束
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            thumbnailImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            thumbnailImageView.widthAnchor.constraint(equalToConstant: 50),
            thumbnailImageView.heightAnchor.constraint(equalToConstant: 50),
            
            // 标题标签约束
            titleLabel.leadingAnchor.constraint(equalTo: thumbnailImageView.trailingAnchor, constant: Constants.UI.standardSpacing),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: statusIndicator.leadingAnchor, constant: -Constants.UI.standardSpacing),
            
            // 副标题标签约束
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            // 状态指示器约束
            statusIndicator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            statusIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            statusIndicator.widthAnchor.constraint(equalToConstant: 20),
            statusIndicator.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    // MARK: - Configuration
    func configure(with labReport: LabReport) {
        titleLabel.text = labReport.patient
        
        // 格式化报告时间
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        dateFormatter.locale = Locale(identifier: "zh_CN")
        
        let reportDate = labReport.reportTime
        subtitleLabel.text = dateFormatter.string(from: reportDate)
        
        // 设置缩略图（这里使用默认图片，实际应用中应该显示真实的报告图片）
        thumbnailImageView.image = UIImage(systemName: "doc.text")
        thumbnailImageView.tintColor = Constants.Colors.primary
        
        // 设置状态指示器（可以根据报告状态设置不同颜色）
        statusIndicator.backgroundColor = Constants.Colors.success
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        subtitleLabel.text = nil
        thumbnailImageView.image = nil
        statusIndicator.backgroundColor = Constants.Colors.success
    }
}
