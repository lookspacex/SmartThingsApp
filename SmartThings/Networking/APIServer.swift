import Foundation
import Alamofire

enum APIServer {
    static let baseURL = "https://glowlabwall.com"
    static let APISingup = "/users/signup"
}

extension APIServer {
    /// 登陆/注册：获取 `apiKey`
    /// cURL:
    /// POST /users/signup
    /// { "email": "xxx@gmail.com" }
    static func signup(
        email: String,
        completion: @escaping (Result<SignupData, NetworkError>) -> Void
    ) {
        let url = baseURL + APISingup
        let request = SignupRequest(email: email)
        let headers: HTTPHeaders = ["Content-Type": "application/json"]
        NetworkClient.shared.postData(url, body: request, headers: headers, completion: completion)
    }
}
