import UIKit
import SnapKit

final class TVRemoteViewController: UIViewController {
    // MARK: - Background layers
    private let linear = CAGradientLayer()
    private let radial = CAGradientLayer()

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let panelView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.60)
        v.layer.cornerRadius = 22
        v.layer.masksToBounds = true
        return v
    }()

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        return v
    }()

    private let statusCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.65)
        v.layer.cornerRadius = 18
        v.layer.masksToBounds = true
        return v
    }()

    private let statusTitle = UILabel()
    private let statusValue = UILabel()

    private lazy var powerButton = makePrimaryButton(title: "电源", systemImage: "power")

    private lazy var dpadUp = makeSquareIconButton(systemImage: "chevron.up")
    private lazy var dpadDown = makeSquareIconButton(systemImage: "chevron.down")
    private lazy var dpadLeft = makeSquareIconButton(systemImage: "chevron.left")
    private lazy var dpadRight = makeSquareIconButton(systemImage: "chevron.right")
    private lazy var dpadCenter = makeRoundCenterButton()

    private lazy var homeButton = makePillButton(title: "主页", systemImage: "house")
    private lazy var menuButton = makePillButton(title: "菜单", systemImage: "line.3.horizontal")
    private lazy var backButton = makePillButton(title: "返回", systemImage: "arrow.uturn.left")

    private lazy var volDownButton = makePillButton(title: "音量-", systemImage: "speaker.wave.1")
    private lazy var volButton = makePillButton(title: "音量", systemImage: "speaker.wave.2")
    private lazy var volUpButton = makePillButton(title: "音量+", systemImage: "speaker.wave.3")

    private lazy var gridRows: [UIStackView] = {
        let row1 = makeTripleRow(["1", "2", "3"])
        let row2 = makeTripleRow(["4", "5", "6"])
        let row3 = makeTripleRow(["7", "8", "9"])
        let row4 = makeTripleRow(["CH-", "0", "CH+"])
        return [row1, row2, row3, row4]
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "电视"
        view.backgroundColor = SmartTheme.backgroundBase
        configureCloseIfNeeded()
        setupBackground()
        setupUI()
        setupActions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        linear.frame = view.bounds
        radial.frame = view.bounds
    }

    private func setupBackground() {
        SmartTheme.applySkydivingBackground(to: view, linear: linear, radial: radial)
    }

    private func configureCloseIfNeeded() {
        guard navigationController?.viewControllers.first === self,
              presentingViewController != nil || navigationController?.presentingViewController != nil
        else { return }

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceVertical = false

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        contentView.addSubview(panelView)
        panelView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(12)
            make.leading.trailing.equalToSuperview().inset(18)
            make.bottom.equalToSuperview().inset(18)
        }

        panelView.addSubview(cardView)
        cardView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(18)
            make.leading.trailing.equalToSuperview().inset(0)
            make.bottom.equalToSuperview().inset(0)
        }

        cardView.addSubview(statusCard)
        statusCard.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(18)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(120)
        }

        statusTitle.text = "状态"
        statusTitle.textColor = SmartTheme.textMuted
        statusTitle.font = .systemFont(ofSize: 16, weight: .regular)

        statusValue.text = "关闭"
        statusValue.textColor = SmartTheme.textPrimary
        statusValue.font = .systemFont(ofSize: 22, weight: .semibold)

        let statusStack = UIStackView(arrangedSubviews: [statusTitle, statusValue])
        statusStack.axis = .vertical
        statusStack.spacing = 6
        statusStack.alignment = .center
        statusCard.addSubview(statusStack)
        statusStack.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        cardView.addSubview(powerButton)
        powerButton.snp.makeConstraints { make in
            make.top.equalTo(statusCard.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(58)
        }

        let dpadContainer = UIView()
        cardView.addSubview(dpadContainer)
        dpadContainer.snp.makeConstraints { make in
            make.top.equalTo(powerButton.snp.bottom).offset(18)
            make.leading.trailing.equalToSuperview().inset(18)
        }

        let upDownSize = CGSize(width: 64, height: 64)
        dpadContainer.addSubview(dpadUp)
        dpadUp.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.size.equalTo(upDownSize)
        }

        dpadContainer.addSubview(dpadCenter)
        dpadCenter.snp.makeConstraints { make in
            make.top.equalTo(dpadUp.snp.bottom).offset(14)
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: 76, height: 76))
        }

        dpadContainer.addSubview(dpadLeft)
        dpadLeft.snp.makeConstraints { make in
            make.centerY.equalTo(dpadCenter)
            make.trailing.equalTo(dpadCenter.snp.leading).offset(-14)
            make.size.equalTo(upDownSize)
        }

        dpadContainer.addSubview(dpadRight)
        dpadRight.snp.makeConstraints { make in
            make.centerY.equalTo(dpadCenter)
            make.leading.equalTo(dpadCenter.snp.trailing).offset(14)
            make.size.equalTo(upDownSize)
        }

        dpadContainer.addSubview(dpadDown)
        dpadDown.snp.makeConstraints { make in
            make.top.equalTo(dpadCenter.snp.bottom).offset(14)
            make.centerX.equalToSuperview()
            make.size.equalTo(upDownSize)
            make.bottom.equalToSuperview()
        }

        let row1 = UIStackView(arrangedSubviews: [homeButton, menuButton, backButton])
        row1.axis = .horizontal
        row1.spacing = 12
        row1.distribution = .fillEqually
        cardView.addSubview(row1)
        row1.snp.makeConstraints { make in
            make.top.equalTo(dpadContainer.snp.bottom).offset(18)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(54)
        }

        let row2 = UIStackView(arrangedSubviews: [volDownButton, volButton, volUpButton])
        row2.axis = .horizontal
        row2.spacing = 12
        row2.distribution = .fillEqually
        cardView.addSubview(row2)
        row2.snp.makeConstraints { make in
            make.top.equalTo(row1.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(54)
        }

        var previous: UIView = row2
        for row in gridRows {
            cardView.addSubview(row)
            row.snp.makeConstraints { make in
                make.top.equalTo(previous.snp.bottom).offset(12)
                make.leading.trailing.equalToSuperview().inset(18)
                make.height.equalTo(56)
            }
            previous = row
        }

        previous.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(18)
        }
    }

    private func setupActions() {
        [
            powerButton,
            dpadUp, dpadDown, dpadLeft, dpadRight, dpadCenter,
            homeButton, menuButton, backButton,
            volDownButton, volButton, volUpButton,
        ].forEach { $0.addTarget(self, action: #selector(onButtonTapped(_:)), for: .touchUpInside) }

        for row in gridRows {
            row.arrangedSubviews
                .compactMap { $0 as? UIButton }
                .forEach { $0.addTarget(self, action: #selector(onButtonTapped(_:)), for: .touchUpInside) }
        }
    }

    @objc private func onButtonTapped(_ sender: UIButton) {
        let id = sender.accessibilityIdentifier ?? sender.currentTitle ?? "unknown"
        print("TVRemote tap:", id)
    }
}

private extension TVRemoteViewController {
    func makePrimaryButton(title: String, systemImage: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        b.backgroundColor = SmartTheme.primaryBlue
        b.layer.cornerRadius = 18
        b.contentEdgeInsets = UIEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.tintColor = .white
        b.semanticContentAttribute = .forceLeftToRight
        b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -2, bottom: 0, right: 12)
        b.layer.shadowColor = SmartTheme.primaryBlue.cgColor
        b.layer.shadowOpacity = 0.18
        b.layer.shadowRadius = 14
        b.layer.shadowOffset = CGSize(width: 0, height: 10)
        b.layer.masksToBounds = false
        b.accessibilityIdentifier = "tv.primary.\(title)"
        return b
    }

    func makePillButton(title: String, systemImage: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        b.tintColor = SmartTheme.textMuted
        b.setTitleColor(SmartTheme.textMuted, for: .normal)
        b.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        b.layer.cornerRadius = 16
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.60).cgColor
        b.semanticContentAttribute = .forceLeftToRight
        b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -2, bottom: 0, right: 8)
        b.accessibilityIdentifier = "tv.pill.\(title)"
        return b
    }

    func makeSquareIconButton(systemImage: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.tintColor = SmartTheme.primaryBlue
        b.backgroundColor = UIColor.white.withAlphaComponent(0.78)
        b.layer.cornerRadius = 18
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.65).cgColor
        b.accessibilityIdentifier = "tv.dpad.\(systemImage)"
        return b
    }

    func makeRoundCenterButton() -> UIButton {
        let b = UIButton(type: .system)
        b.backgroundColor = SmartTheme.primaryBlue
        b.layer.cornerRadius = 38
        b.setImage(UIImage(systemName: "circle.fill"), for: .normal)
        b.tintColor = UIColor.white.withAlphaComponent(0.95)
        b.layer.shadowColor = SmartTheme.primaryBlue.cgColor
        b.layer.shadowOpacity = 0.18
        b.layer.shadowRadius = 12
        b.layer.shadowOffset = CGSize(width: 0, height: 10)
        b.layer.masksToBounds = false
        b.accessibilityIdentifier = "tv.dpad.center"
        return b
    }

    func makeKeyButton(title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(title == "0" || Int(title) != nil ? SmartTheme.primaryBlue : SmartTheme.textMuted, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        b.backgroundColor = UIColor.white.withAlphaComponent(0.78)
        b.layer.cornerRadius = 18
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.65).cgColor
        b.accessibilityIdentifier = "tv.key.\(title)"
        return b
    }

    func makeTripleRow(_ titles: [String]) -> UIStackView {
        let buttons = titles.map { makeKeyButton(title: $0) }
        let stack = UIStackView(arrangedSubviews: buttons)
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually
        return stack
    }
}
