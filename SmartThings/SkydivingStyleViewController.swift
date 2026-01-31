import UIKit
import SnapKit

//private extension UIColor {
//    convenience init(hex: Int, alpha: CGFloat = 1.0) {
//        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
//        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
//        let b = CGFloat(hex & 0xFF) / 255.0
//        self.init(red: r, green: g, blue: b, alpha: alpha)
//    }
//}

final class SkydivingStyleViewController: UIViewController {

    // MARK: - Background layers
    private let linear = CAGradientLayer()
    private let radial = CAGradientLayer()

    // MARK: - Bottom bar container
    private let bottomBar = UIView()

    // MARK: - Buttons
    private let leftButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("不感兴趣", for: .normal)
        b.setTitleColor(UIColor(hex: 0x98A2B3), for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        b.backgroundColor = UIColor.white.withAlphaComponent(0.70)
        b.layer.cornerRadius = 16
        b.contentEdgeInsets = UIEdgeInsets(top: 14, left: 18, bottom: 14, right: 18)
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.65).cgColor
        return b
    }()

    private let rightButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("立即参与", for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        b.backgroundColor = UIColor(hex: 0x6D93EA)
        b.layer.cornerRadius = 16
        b.contentEdgeInsets = UIEdgeInsets(top: 14, left: 18, bottom: 14, right: 18)

        let image = UIImage(systemName: "camera")
        b.setImage(image, for: .normal)
        b.tintColor = .white
        b.semanticContentAttribute = .forceLeftToRight
        b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -2, bottom: 0, right: 10)

        b.layer.shadowColor = UIColor(hex: 0x6D93EA).cgColor
        b.layer.shadowOpacity = 0.22
        b.layer.shadowRadius = 14
        b.layer.shadowOffset = CGSize(width: 0, height: 8)
        b.layer.masksToBounds = false

        return b
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: 0xEEF3FF)
        setupBackground()
        setupBottomBar()
        setupActions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        linear.frame = view.bounds
        radial.frame = view.bounds
    }

    // MARK: - Background (更像抖音那种“柔雾蓝”)
    private func setupBackground() {
        // 1) 线性渐变（更柔、更浅）
        linear.colors = [
            UIColor(hex: 0x6F95E8).cgColor,
            UIColor(hex: 0x86A9F0).cgColor,
            UIColor(hex: 0xB2C7F8).cgColor,
            UIColor(hex: 0xEEF3FF).cgColor
        ]
        linear.locations = [0.0, 0.36, 0.78, 1.0]
        linear.startPoint = CGPoint(x: 0.5, y: 0.0)
        linear.endPoint   = CGPoint(x: 0.5, y: 1.0)

        // 2) 径向高光（关键！让中心更“亮”更有质感）
        // 这层是“白色柔光”叠加，不要太强
        radial.type = .radial
        radial.colors = [
            UIColor.white.withAlphaComponent(0.28).cgColor,
            UIColor.white.withAlphaComponent(0.00).cgColor
        ]
        radial.locations = [0.0, 1.0]
        radial.startPoint = CGPoint(x: 0.55, y: 0.18) // 高光在上中部
        radial.endPoint   = CGPoint(x: 0.55, y: 0.95)

        view.layer.insertSublayer(linear, at: 0)
        view.layer.insertSublayer(radial, at: 1)
    }
    



    // MARK: - Bottom bar
    private func setupBottomBar() {
        view.addSubview(bottomBar)
        bottomBar.backgroundColor = .clear

        bottomBar.addSubview(leftButton)
        bottomBar.addSubview(rightButton)

        bottomBar.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(14)
            make.trailing.equalToSuperview().inset(14)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(10)
            make.height.equalTo(86)
        }

        leftButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.height.equalTo(52)
            make.width.equalTo(bottomBar.snp.width).multipliedBy(0.36)
        }

        rightButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.height.equalTo(52)
            make.width.equalTo(bottomBar.snp.width).multipliedBy(0.54)
            make.leading.greaterThanOrEqualTo(leftButton.snp.trailing).offset(12)
        }
    }

    private func setupActions() {
        leftButton.addTarget(self, action: #selector(onLeft), for: .touchUpInside)
        rightButton.addTarget(self, action: #selector(onRight), for: .touchUpInside)
    }

    @objc private func onLeft() {
        print("不感兴趣")
        let vc = TVRemoteViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
    @objc private func onRight() {
        print("立即参与")
        let vc = AirConditionerViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}
