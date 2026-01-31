import UIKit

final class VerticalIconTitleButton: UIButton {
    var spacing: CGFloat = 8

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        titleLabel?.textAlignment = .center
        titleLabel?.lineBreakMode = .byTruncatingTail
        imageView?.contentMode = .scaleAspectFit
        adjustsImageWhenHighlighted = false
        contentEdgeInsets = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        guard let imageView, let titleLabel else { return }

        let contentRect = bounds.inset(by: contentEdgeInsets)
        let imageSize = imageView.intrinsicContentSize
        let titleSize = titleLabel.intrinsicContentSize

        let totalHeight = imageSize.height + spacing + titleSize.height
        let imageY = contentRect.midY - totalHeight / 2

        imageView.frame = CGRect(
            x: contentRect.midX - imageSize.width / 2,
            y: imageY,
            width: imageSize.width,
            height: imageSize.height
        ).integral

        titleLabel.frame = CGRect(
            x: contentRect.midX - titleSize.width / 2,
            y: imageView.frame.maxY + spacing,
            width: titleSize.width,
            height: titleSize.height
        ).integral
    }
}

