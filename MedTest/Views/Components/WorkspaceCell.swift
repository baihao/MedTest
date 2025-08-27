import UIKit

class WorkspaceCell: UITableViewCell {
    
    // MARK: - UI Components
    private let nameLabel = UILabel()
    private let infoLabel = UILabel()
    
    // MARK: - Lifecycle
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        infoLabel.text = nil
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // 设置名称标签
        nameLabel.font = Constants.Fonts.button
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 1
        
        // 设置信息标签
        infoLabel.font = Constants.Fonts.caption
        infoLabel.textColor = Constants.Colors.secondary
        infoLabel.numberOfLines = 1
        
        // 设置系统默认的导航箭头
        accessoryType = .disclosureIndicator
        
        // 添加子视图
        contentView.addSubview(nameLabel)
        contentView.addSubview(infoLabel)
    }
    
    private func setupConstraints() {
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 名称标签约束
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.standardSpacing),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.standardSpacing),
            
            // 信息标签约束
            infoLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            infoLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            infoLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            infoLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    // MARK: - Configuration
    func configure(with workspace: Workspace) {
        // 设置名称
        nameLabel.text = workspace.name
        
        // 设置信息（报告数量和创建时间）
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        if let date = ISO8601DateFormatter().date(from: workspace.createdAt) {
            let dateString = dateFormatter.string(from: date)
            infoLabel.text = "\(workspace.reportCount)个化验单 • \(dateString)"
        } else {
            infoLabel.text = "\(workspace.reportCount)个化验单"
        }
    }
    
}
