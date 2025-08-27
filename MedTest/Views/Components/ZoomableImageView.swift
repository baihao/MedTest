import UIKit

class ZoomableImageView: UIView {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()
    
    // MARK: - Properties
    private var image: UIImage?
    private var doubleTapGesture: UITapGestureRecognizer!
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupGestures()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        backgroundColor = .clear
        
        // 配置ScrollView
        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.minimumZoomScale = 0.5
        scrollView.maximumZoomScale = 3.0
        scrollView.zoomScale = 1.0
        scrollView.backgroundColor = .clear
        
        // 配置ImageView
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .clear
        imageView.isUserInteractionEnabled = true
        
        // 添加子视图
        addSubview(scrollView)
        scrollView.addSubview(imageView)
        
        // 设置约束
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            imageView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            imageView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }
    
    private func setupGestures() {
        // 双击手势
        doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap))
        doubleTapGesture.numberOfTapsRequired = 2
        imageView.addGestureRecognizer(doubleTapGesture)
    }
    
    // MARK: - Public Methods
    
    /// 设置图片
    func setImage(_ image: UIImage?) {
        self.image = image
        imageView.image = image
        
        if let image = image {
            updateZoomConstraints(for: image)
        }
        
        // 重置缩放
        scrollView.zoomScale = 1.0
        scrollView.contentOffset = .zero
    }
    
    /// 更新缩放约束
    private func updateZoomConstraints(for image: UIImage) {
        let imageSize = image.size
        let viewSize = scrollView.bounds.size
        
        // 计算合适的缩放比例
        let widthRatio = viewSize.width / imageSize.width
        let heightRatio = viewSize.height / imageSize.height
        let minScale = min(widthRatio, heightRatio)
        
        // 设置最小缩放比例，确保图片完全显示
        scrollView.minimumZoomScale = min(minScale, 0.5)
        
        // 设置初始缩放比例
        scrollView.zoomScale = minScale
    }
    
    // MARK: - Gesture Handlers
    
    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        if scrollView.zoomScale > scrollView.minimumZoomScale {
            // 如果已经放大，则缩小到最小
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
        } else {
            // 如果是最小，则放大到2倍
            let zoomScale = min(2.0, scrollView.maximumZoomScale)
            scrollView.setZoomScale(zoomScale, animated: true)
        }
    }
    
    // MARK: - Public Methods
    
    /// 重置缩放
    func resetZoom() {
        scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
        scrollView.contentOffset = .zero
    }
    
    /// 获取当前缩放比例
    var currentZoomScale: CGFloat {
        return scrollView.zoomScale
    }
    
    /// 获取当前偏移
    var currentOffset: CGPoint {
        return scrollView.contentOffset
    }
}

// MARK: - UIScrollViewDelegate
extension ZoomableImageView: UIScrollViewDelegate {
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        // 居中显示图片
        centerImageView()
    }
    
    private func centerImageView() {
        let boundsSize = scrollView.bounds.size
        var frameToCenter = imageView.frame
        
        // 水平居中
        if frameToCenter.size.width < boundsSize.width {
            frameToCenter.origin.x = (boundsSize.width - frameToCenter.size.width) / 2
        } else {
            frameToCenter.origin.x = 0
        }
        
        // 垂直居中
        if frameToCenter.size.height < boundsSize.height {
            frameToCenter.origin.y = (boundsSize.height - frameToCenter.size.height) / 2
        } else {
            frameToCenter.origin.y = 0
        }
        
        imageView.frame = frameToCenter
    }
}
