import UIKit

class LabReportItemCell: UITableViewCell {
    
    // MARK: - UI Components
    private let itemNameLabel = UILabel()
    private let resultTextField = UITextField()
    private let unitLabel = UILabel()
    private let referenceValueLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    private let modifiedIndicator = UIView()
    
    // MARK: - Properties
    private var item: LabReportItem?
    private var isEditable: Bool = false
    private var onSave: ((LabReportItem, String) -> Void)?
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        backgroundColor = .white
        selectionStyle = .none
        
        // 配置项目名称标签
        itemNameLabel.font = Constants.Fonts.title
        itemNameLabel.textColor = Constants.Colors.text
        itemNameLabel.numberOfLines = 0
        
        // 配置结果输入框
        resultTextField.font = Constants.Fonts.body
        resultTextField.textColor = Constants.Colors.text
        resultTextField.borderStyle = .none
        resultTextField.backgroundColor = Constants.Colors.background
        resultTextField.layer.cornerRadius = 4
        resultTextField.layer.borderWidth = 1
        resultTextField.layer.borderColor = Constants.Colors.lightGray.cgColor
        resultTextField.textAlignment = .center
        resultTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        // 配置单位标签
        unitLabel.font = Constants.Fonts.caption
        unitLabel.textColor = Constants.Colors.secondaryText
        unitLabel.textAlignment = .center
        
        // 配置参考值标签
        referenceValueLabel.font = Constants.Fonts.caption
        referenceValueLabel.textColor = Constants.Colors.secondaryText
        referenceValueLabel.textAlignment = .center
        
        // 配置保存按钮
        saveButton.setTitle("保存", for: .normal)
        saveButton.titleLabel?.font = Constants.Fonts.caption
        saveButton.backgroundColor = Constants.Colors.primary
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 12
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.isHidden = true
        
        // 配置修改指示器
        modifiedIndicator.backgroundColor = Constants.Colors.primary
        modifiedIndicator.layer.cornerRadius = 4
        modifiedIndicator.isHidden = true
        
        // 添加子视图
        contentView.addSubview(itemNameLabel)
        contentView.addSubview(resultTextField)
        contentView.addSubview(unitLabel)
        contentView.addSubview(referenceValueLabel)
        contentView.addSubview(saveButton)
        contentView.addSubview(modifiedIndicator)
        
        // 设置约束
        setupConstraints()
    }
    
    private func setupConstraints() {
        itemNameLabel.translatesAutoresizingMaskIntoConstraints = false
        resultTextField.translatesAutoresizingMaskIntoConstraints = false
        unitLabel.translatesAutoresizingMaskIntoConstraints = false
        referenceValueLabel.translatesAutoresizingMaskIntoConstraints = false
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        modifiedIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 修改指示器
            modifiedIndicator.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            modifiedIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            modifiedIndicator.widthAnchor.constraint(equalToConstant: 8),
            modifiedIndicator.heightAnchor.constraint(equalToConstant: 8),
            
            // 项目名称标签
            itemNameLabel.leadingAnchor.constraint(equalTo: modifiedIndicator.trailingAnchor, constant: 12),
            itemNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            itemNameLabel.trailingAnchor.constraint(lessThanOrEqualTo: resultTextField.leadingAnchor, constant: -16),
            
            // 结果输入框
            resultTextField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            resultTextField.trailingAnchor.constraint(equalTo: saveButton.leadingAnchor, constant: -12),
            resultTextField.widthAnchor.constraint(equalToConstant: 80),
            resultTextField.heightAnchor.constraint(equalToConstant: 32),
            
            // 保存按钮
            saveButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            saveButton.widthAnchor.constraint(equalToConstant: 50),
            saveButton.heightAnchor.constraint(equalToConstant: 24),
            
            // 单位标签
            unitLabel.topAnchor.constraint(equalTo: resultTextField.bottomAnchor, constant: 4),
            unitLabel.centerXAnchor.constraint(equalTo: resultTextField.centerXAnchor),
            
            // 参考值标签
            referenceValueLabel.topAnchor.constraint(equalTo: unitLabel.bottomAnchor, constant: 2),
            referenceValueLabel.centerXAnchor.constraint(equalTo: resultTextField.centerXAnchor),
            referenceValueLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    // MARK: - Configuration
    
    /// 配置单元格
    func configure(with item: LabReportItem, isEditable: Bool, onSave: @escaping (LabReportItem, String) -> Void) {
        self.item = item
        self.isEditable = isEditable
        self.onSave = onSave
        
        // 设置内容
        itemNameLabel.text = item.itemName
        resultTextField.text = item.result
        unitLabel.text = item.unit
        referenceValueLabel.text = "参考值: \(item.referenceValue)"
        
        // 设置编辑状态
        updateEditState()
        
        // 设置修改指示器
        modifiedIndicator.isHidden = !item.isModified
    }
    
    /// 更新编辑状态
    private func updateEditState() {
        if isEditable {
            resultTextField.isEnabled = true
            resultTextField.backgroundColor = Constants.Colors.background
            resultTextField.layer.borderColor = Constants.Colors.border.cgColor
            saveButton.isHidden = false
        } else {
            resultTextField.isEnabled = false
            resultTextField.backgroundColor = .clear
            resultTextField.layer.borderColor = UIColor.clear.cgColor
            saveButton.isHidden = true
        }
    }
    
    // MARK: - Actions
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        // 文本变化时的处理
        if let text = textField.text, !text.isEmpty {
            saveButton.isEnabled = true
        } else {
            saveButton.isEnabled = false
        }
    }
    
    @objc private func saveButtonTapped() {
        guard let item = item,
              let newResult = resultTextField.text,
              !newResult.isEmpty else { return }
        
        // 调用保存回调
        onSave?(item, newResult)
        
        // 更新UI状态
        saveButton.isEnabled = false
    }
    
    // MARK: - Public Methods
    
    /// 设置修改状态
    func setModified(_ isModified: Bool) {
        modifiedIndicator.isHidden = !isModified
    }
    
    /// 获取当前输入的结果值
    var currentResult: String? {
        return resultTextField.text
    }
    
    /// 重置为原始值
    func resetToOriginal() {
        guard let item = item else { return }
        resultTextField.text = item.originalResult
        saveButton.isEnabled = false
    }
}

// MARK: - UITextFieldDelegate
extension LabReportItemCell: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // 允许输入数字、小数点和负号
        let allowedCharacters = CharacterSet(charactersIn: "0123456789.-")
        let characterSet = CharacterSet(charactersIn: string)
        return allowedCharacters.isSuperset(of: characterSet)
    }
}
