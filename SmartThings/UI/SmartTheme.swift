import UIKit

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}

enum SmartTheme {
    static let backgroundBase = UIColor(hex: 0xEEF3FF)
    static let primaryBlue = UIColor(hex: 0x6D93EA)
    static let textMuted = UIColor(hex: 0x98A2B3)
    static let textPrimary = UIColor(hex: 0x6D93EA)

    static func applySkydivingBackground(to view: UIView, linear: CAGradientLayer, radial: CAGradientLayer) {
        view.backgroundColor = backgroundBase

        linear.colors = [
            UIColor(hex: 0x6F95E8).cgColor,
            UIColor(hex: 0x86A9F0).cgColor,
            UIColor(hex: 0xB2C7F8).cgColor,
            UIColor(hex: 0xEEF3FF).cgColor
        ]
        linear.locations = [0.0, 0.36, 0.78, 1.0]
        linear.startPoint = CGPoint(x: 0.5, y: 0.0)
        linear.endPoint = CGPoint(x: 0.5, y: 1.0)

        radial.type = .radial
        radial.colors = [
            UIColor.white.withAlphaComponent(0.28).cgColor,
            UIColor.white.withAlphaComponent(0.00).cgColor
        ]
        radial.locations = [0.0, 1.0]
        radial.startPoint = CGPoint(x: 0.55, y: 0.18)
        radial.endPoint = CGPoint(x: 0.55, y: 0.95)

        if linear.superlayer == nil { view.layer.insertSublayer(linear, at: 0) }
        if radial.superlayer == nil { view.layer.insertSublayer(radial, at: 1) }
    }
}
