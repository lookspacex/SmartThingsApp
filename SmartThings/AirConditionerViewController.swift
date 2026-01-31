import UIKit
import SnapKit

final class AirConditionerViewController: UIViewController {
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

    private lazy var powerButton = makePrimaryButton(title: "开启", systemImage: "power")

    private let tempCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.65)
        v.layer.cornerRadius = 20
        v.layer.masksToBounds = true
        return v
    }()

    private let tempLabel = UILabel()
    private let tempSubLabel = UILabel()

    private lazy var coolDownButton = makeSecondaryButton(title: "降温", systemImage: "minus")
    private lazy var warmUpButton = makePrimaryButton(title: "升温", systemImage: "plus")

    private let modeTitle = UILabel()
    private let fanTitle = UILabel()

    private lazy var modeCool = makeSquareOptionButton(title: "制冷", systemImage: "snowflake", selected: true)
    private lazy var modeHeat = makeSquareOptionButton(title: "制热", systemImage: "sun.max", selected: false)
    private lazy var modeDry = makeSquareOptionButton(title: "除湿", systemImage: "drop", selected: false)
    private lazy var modeFan = makeSquareOptionButton(title: "送风", systemImage: "wind", selected: false)

    private lazy var fanLow = makeSquareOptionButton(title: "低速", systemImage: "fan", selected: false)
    private lazy var fanMid = makeSquareOptionButton(title: "中速", systemImage: "fan", selected: false)
    private lazy var fanHigh = makeSquareOptionButton(title: "高速", systemImage: "fan", selected: false)
    private lazy var fanAuto = makeSquareOptionButton(title: "自动", systemImage: "fan", selected: true)

    private lazy var timerButton = makeWideButton(title: "定时")
    private lazy var sleepButton = makeWideButton(title: "睡眠模式")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "空调"
        view.backgroundColor = SmartTheme.backgroundBase
        configureCloseIfNeeded()
        setupBackground()
        setupUI()
        setupSelectionActions()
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
            make.bottom.equalToSuperview().inset(22)
        }

        cardView.addSubview(statusCard)
        statusCard.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(18)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(110)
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
            make.top.equalTo(statusCard.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(58)
        }

        cardView.addSubview(tempCard)
        tempCard.snp.makeConstraints { make in
            make.top.equalTo(powerButton.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview().inset(18)
        }

        tempLabel.text = "24°C"
        tempLabel.textColor = SmartTheme.primaryBlue
        tempLabel.font = .systemFont(ofSize: 56, weight: .bold)

        tempSubLabel.text = "目标温度"
        tempSubLabel.textColor = SmartTheme.textMuted
        tempSubLabel.font = .systemFont(ofSize: 16, weight: .regular)

        let tempStack = UIStackView(arrangedSubviews: [tempLabel, tempSubLabel])
        tempStack.axis = .vertical
        tempStack.spacing = 6
        tempStack.alignment = .center
        tempCard.addSubview(tempStack)
        tempStack.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(18)
            make.centerX.equalToSuperview()
        }

        let adjustRow = UIStackView(arrangedSubviews: [coolDownButton, warmUpButton])
        adjustRow.axis = .horizontal
        adjustRow.spacing = 12
        adjustRow.distribution = .fillEqually
        tempCard.addSubview(adjustRow)
        adjustRow.snp.makeConstraints { make in
            make.top.equalTo(tempStack.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(56)
            make.bottom.equalToSuperview().inset(18)
        }

        modeTitle.text = "模式选择"
        modeTitle.textColor = SmartTheme.textMuted
        modeTitle.font = .systemFont(ofSize: 16, weight: .regular)

        cardView.addSubview(modeTitle)
        modeTitle.snp.makeConstraints { make in
            make.top.equalTo(tempCard.snp.bottom).offset(18)
            make.leading.equalToSuperview().inset(18)
        }

        let modeRow = UIStackView(arrangedSubviews: [modeCool, modeHeat, modeDry, modeFan])
        modeRow.axis = .horizontal
        modeRow.spacing = 12
        modeRow.distribution = .fillEqually
        cardView.addSubview(modeRow)
        modeRow.snp.makeConstraints { make in
            make.top.equalTo(modeTitle.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(78)
        }

        fanTitle.text = "风速"
        fanTitle.textColor = SmartTheme.textMuted
        fanTitle.font = .systemFont(ofSize: 16, weight: .regular)

        cardView.addSubview(fanTitle)
        fanTitle.snp.makeConstraints { make in
            make.top.equalTo(modeRow.snp.bottom).offset(18)
            make.leading.equalToSuperview().inset(18)
        }

        let fanRow = UIStackView(arrangedSubviews: [fanLow, fanMid, fanHigh, fanAuto])
        fanRow.axis = .horizontal
        fanRow.spacing = 12
        fanRow.distribution = .fillEqually
        cardView.addSubview(fanRow)
        fanRow.snp.makeConstraints { make in
            make.top.equalTo(fanTitle.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(78)
        }

        let bottomRow = UIStackView(arrangedSubviews: [timerButton, sleepButton])
        bottomRow.axis = .horizontal
        bottomRow.spacing = 12
        bottomRow.distribution = .fillEqually
        cardView.addSubview(bottomRow)
        bottomRow.snp.makeConstraints { make in
            make.top.equalTo(fanRow.snp.bottom).offset(18)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(60)
            make.bottom.equalToSuperview().inset(18)
        }
    }

    private func setupSelectionActions() {
        [modeCool, modeHeat, modeDry, modeFan].forEach { $0.addTarget(self, action: #selector(onMode(_:)), for: .touchUpInside) }
        [fanLow, fanMid, fanHigh, fanAuto].forEach { $0.addTarget(self, action: #selector(onFan(_:)), for: .touchUpInside) }
    }

    private func setupActions() {
        [
            powerButton,
            coolDownButton,
            warmUpButton,
            timerButton,
            sleepButton,
        ].forEach { $0.addTarget(self, action: #selector(onButtonTapped(_:)), for: .touchUpInside) }
    }

    @objc private func onButtonTapped(_ sender: UIButton) {
        let id = sender.accessibilityIdentifier ?? sender.currentTitle ?? "unknown"
        print("AirConditioner tap:", id)
    }

    @objc private func onMode(_ sender: UIButton) {
        setSelected(sender, in: [modeCool, modeHeat, modeDry, modeFan])
    }

    @objc private func onFan(_ sender: UIButton) {
        setSelected(sender, in: [fanLow, fanMid, fanHigh, fanAuto])
    }
}

private extension AirConditionerViewController {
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
        b.accessibilityIdentifier = "ac.primary.\(title)"
        return b
    }

    func makeSecondaryButton(title: String, systemImage: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(SmartTheme.primaryBlue, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        b.backgroundColor = UIColor.white.withAlphaComponent(0.78)
        b.layer.cornerRadius = 18
        b.contentEdgeInsets = UIEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.tintColor = SmartTheme.primaryBlue
        b.semanticContentAttribute = .forceLeftToRight
        b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -2, bottom: 0, right: 12)
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.60).cgColor
        b.accessibilityIdentifier = "ac.secondary.\(title)"
        return b
    }

    func makeWideButton(title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(SmartTheme.textMuted, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        b.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        b.layer.cornerRadius = 18
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.60).cgColor
        b.accessibilityIdentifier = "ac.wide.\(title)"
        return b
    }

    func makeSquareOptionButton(title: String, systemImage: String, selected: Bool) -> UIButton {
        let b = VerticalIconTitleButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setImage(UIImage(systemName: systemImage), for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        b.layer.cornerRadius = 18
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.60).cgColor
        b.spacing = 8
        b.accessibilityIdentifier = "ac.option.\(title)"
        applySelectedStyle(selected, to: b)
        return b
    }

    func setSelected(_ selectedButton: UIButton, in group: [UIButton]) {
        for button in group {
            applySelectedStyle(button === selectedButton, to: button)
        }
    }

    func applySelectedStyle(_ selected: Bool, to button: UIButton) {
        if selected {
            button.backgroundColor = SmartTheme.primaryBlue
            button.tintColor = .white
            button.setTitleColor(.white, for: .normal)
            button.layer.shadowColor = SmartTheme.primaryBlue.cgColor
            button.layer.shadowOpacity = 0.16
            button.layer.shadowRadius = 12
            button.layer.shadowOffset = CGSize(width: 0, height: 10)
            button.layer.masksToBounds = false
        } else {
            button.backgroundColor = UIColor.white.withAlphaComponent(0.72)
            button.tintColor = SmartTheme.textMuted
            button.setTitleColor(SmartTheme.textMuted, for: .normal)
            button.layer.shadowOpacity = 0
            button.layer.masksToBounds = true
        }
    }
}
