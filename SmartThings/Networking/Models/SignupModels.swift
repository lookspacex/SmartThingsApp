import Foundation

struct SignupRequest: Encodable {
    let email: String
}

struct SignupData: Decodable {
    let userId: String
    let apiKey: String
}

