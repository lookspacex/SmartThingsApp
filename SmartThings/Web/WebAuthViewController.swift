import UIKit
import WebKit

final class WebAuthViewController: UIViewController {
    enum AuthResult {
        case success(userId: String?, stored: Bool)
        case failure(code: String?, message: String?)
        case cancelled
    }

    private let apiKey: String
    private let startURL: URL
    private let onResult: (AuthResult) -> Void

    private lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.allowsBackForwardNavigationGestures = true
        return view
    }()

    private let spinner = UIActivityIndicatorView(style: .medium)

    init(
        apiKey: String,
        url: URL = URL(string: "https://glowlabwall.com/oauth/smartthings/authorize")!,
        onResult: @escaping (AuthResult) -> Void
    ) {
        self.apiKey = apiKey
        self.startURL = url
        self.onResult = onResult
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "SmartThings"
        view.backgroundColor = .systemBackground

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )

        spinner.hidesWhenStopped = true
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: spinner)

        view.addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        loadAuthorizePage()
    }

    private func loadAuthorizePage() {
        var request = URLRequest(url: startURL)
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        webView.load(request)
    }

    @objc private func closeTapped() {
        onResult(.cancelled)
        dismiss(animated: true)
    }
}

extension WebAuthViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, handleDoneURLIfNeeded(url) {
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        spinner.startAnimating()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        spinner.stopAnimating()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        spinner.stopAnimating()
    }
}

private extension WebAuthViewController {
    func handleDoneURLIfNeeded(_ url: URL) -> Bool {
        guard url.host == "glowlabwall.com", url.path == "/oauth/smartthings/done" else { return false }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = components?.queryItems ?? []
        let status = items.first(where: { $0.name == "status" })?.value

        if status == "ok" {
            let userId = items.first(where: { $0.name == "userId" })?.value
            let storedString = items.first(where: { $0.name == "stored" })?.value ?? "false"
            let stored = (storedString as NSString).boolValue
            onResult(.success(userId: userId, stored: stored))
        } else {
            let code = items.first(where: { $0.name == "code" })?.value
            let message = items.first(where: { $0.name == "message" })?.value
            onResult(.failure(code: code, message: message))
        }

        dismiss(animated: true)
        return true
    }
}
