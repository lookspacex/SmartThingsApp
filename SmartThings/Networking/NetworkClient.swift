import Foundation
import Alamofire

enum NetworkError: Error {
    case requestFailed(underlying: AFError, statusCode: Int?, data: Data?)
    case apiError(code: Int, message: String?)
    case decodingFailed(underlying: Error, data: Data)
    case emptyResponse(statusCode: Int?)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case let .requestFailed(underlying, statusCode, _):
            if let statusCode {
                return "Request failed (status: \(statusCode)): \(underlying.localizedDescription)"
            }
            return "Request failed: \(underlying.localizedDescription)"
        case let .apiError(code, message):
            if let message, !message.isEmpty {
                return "API error (code: \(code)): \(message)"
            }
            return "API error (code: \(code))"
        case let .decodingFailed(underlying, _):
            return "Decoding failed: \(underlying.localizedDescription)"
        case let .emptyResponse(statusCode):
            if let statusCode {
                return "Empty response (status: \(statusCode))"
            }
            return "Empty response"
        }
    }
}

struct EmptyResponse: Decodable {
    init() {}
}

/// Backend 通用包裹：`code` / `msg` / `data`
struct APIResponse<Payload: Decodable>: Decodable {
    let code: Int
    let msg: String?
    let data: Payload?
}

final class NetworkClient {
    static let shared = NetworkClient()
    private init() {}

    private let session: Session = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 30
        return Session(configuration: configuration)
    }()

    func get<Response: Decodable>(
        _ url: URLConvertible,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        request(
            url,
            method: .get,
            parameters: parameters,
            encoding: URLEncoding.default,
            headers: headers,
            decoder: decoder,
            queue: queue,
            completion: completion
        )
    }

    /// GET：自动解析后端通用包裹，只把 `data`（范型）返回
    func getData<Payload: Decodable>(
        _ url: URLConvertible,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        successCode: Int = 200,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Payload, NetworkError>) -> Void
    ) {
        requestEnvelope(
            url,
            method: .get,
            parameters: parameters,
            encoding: URLEncoding.default,
            headers: headers,
            successCode: successCode,
            decoder: decoder,
            queue: queue,
            completion: completion
        )
    }

    func post<Response: Decodable>(
        _ url: URLConvertible,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        request(
            url,
            method: .post,
            parameters: parameters,
            encoding: JSONEncoding.default,
            headers: headers,
            decoder: decoder,
            queue: queue,
            completion: completion
        )
    }

    /// POST(JSON 字典)：自动解析后端通用包裹，只把 `data`（范型）返回
    func postData<Payload: Decodable>(
        _ url: URLConvertible,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        successCode: Int = 200,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Payload, NetworkError>) -> Void
    ) {
        requestEnvelope(
            url,
            method: .post,
            parameters: parameters,
            encoding: JSONEncoding.default,
            headers: headers,
            successCode: successCode,
            decoder: decoder,
            queue: queue,
            completion: completion
        )
    }

    func post<Response: Decodable, Body: Encodable>(
        _ url: URLConvertible,
        body: Body,
        headers: HTTPHeaders? = nil,
        encoder: ParameterEncoder = JSONParameterEncoder.default,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        session
            .request(url, method: .post, parameters: body, encoder: encoder, headers: headers)
            .validate()
            .responseData(queue: queue) { response in
                self.handleResponse(response, decoder: decoder, completion: completion)
            }
    }

    /// POST(JSON Encodable body)：自动解析后端通用包裹，只把 `data`（范型）返回
    func postData<Payload: Decodable, Body: Encodable>(
        _ url: URLConvertible,
        body: Body,
        headers: HTTPHeaders? = nil,
        successCode: Int = 200,
        encoder: ParameterEncoder = JSONParameterEncoder.default,
        decoder: JSONDecoder = JSONDecoder(),
        queue: DispatchQueue = .main,
        completion: @escaping (Result<Payload, NetworkError>) -> Void
    ) {
        session
            .request(url, method: .post, parameters: body, encoder: encoder, headers: headers)
            .validate()
            .responseData(queue: queue) { response in
                self.handleEnvelopeResponse(response, successCode: successCode, decoder: decoder, completion: completion)
            }
    }

    private func request<Response: Decodable>(
        _ url: URLConvertible,
        method: HTTPMethod,
        parameters: Parameters?,
        encoding: ParameterEncoding,
        headers: HTTPHeaders?,
        decoder: JSONDecoder,
        queue: DispatchQueue,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        session
            .request(url, method: method, parameters: parameters, encoding: encoding, headers: headers)
            .validate()
            .responseData(queue: queue) { response in
                self.handleResponse(response, decoder: decoder, completion: completion)
            }
    }

    private func requestEnvelope<Payload: Decodable>(
        _ url: URLConvertible,
        method: HTTPMethod,
        parameters: Parameters?,
        encoding: ParameterEncoding,
        headers: HTTPHeaders?,
        successCode: Int,
        decoder: JSONDecoder,
        queue: DispatchQueue,
        completion: @escaping (Result<Payload, NetworkError>) -> Void
    ) {
        session
            .request(url, method: method, parameters: parameters, encoding: encoding, headers: headers)
            .validate()
            .responseData(queue: queue) { response in
                self.handleEnvelopeResponse(response, successCode: successCode, decoder: decoder, completion: completion)
            }
    }

    private func handleResponse<Response: Decodable>(
        _ response: AFDataResponse<Data>,
        decoder: JSONDecoder,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        switch response.result {
        case let .success(data):
            if data.isEmpty {
                if Response.self == EmptyResponse.self, let empty = EmptyResponse() as? Response {
                    completion(.success(empty))
                    return
                }
                completion(.failure(.emptyResponse(statusCode: response.response?.statusCode)))
                return
            }

            do {
                let value = try decoder.decode(Response.self, from: data)
                completion(.success(value))
            } catch {
                completion(.failure(.decodingFailed(underlying: error, data: data)))
            }

        case let .failure(error):
            completion(.failure(.requestFailed(underlying: error, statusCode: response.response?.statusCode, data: response.data)))
        }
    }

    private func handleEnvelopeResponse<Payload: Decodable>(
        _ response: AFDataResponse<Data>,
        successCode: Int,
        decoder: JSONDecoder,
        completion: @escaping (Result<Payload, NetworkError>) -> Void
    ) {
        switch response.result {
        case let .success(data):
            if data.isEmpty {
                completion(.failure(.emptyResponse(statusCode: response.response?.statusCode)))
                return
            }

            do {
                let envelope = try decoder.decode(APIResponse<Payload>.self, from: data)
                guard envelope.code == successCode else {
                    completion(.failure(.apiError(code: envelope.code, message: envelope.msg)))
                    return
                }

                if let payload = envelope.data {
                    completion(.success(payload))
                    return
                }

                if Payload.self == EmptyResponse.self, let empty = EmptyResponse() as? Payload {
                    completion(.success(empty))
                    return
                }

                completion(.failure(.emptyResponse(statusCode: response.response?.statusCode)))
            } catch {
                completion(.failure(.decodingFailed(underlying: error, data: data)))
            }

        case let .failure(error):
            completion(.failure(.requestFailed(underlying: error, statusCode: response.response?.statusCode, data: response.data)))
        }
    }
}
