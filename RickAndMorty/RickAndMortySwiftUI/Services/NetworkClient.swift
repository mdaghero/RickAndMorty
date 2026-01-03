import Foundation


public protocol NetworkClient {
  
    func getData(from url: URL) async throws -> Data
}

public enum NetworkError: Error {
    case invalidStatusCode(Int)
    case invalidURL
    case other(Error)
}


extension NetworkError: Equatable {
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidStatusCode(let a), .invalidStatusCode(let b)):
            return a == b
        case (.invalidURL, .invalidURL):
            return true
        case (.other, .other):
            return true
        default:
            return false
        }
    }
}
