import Foundation


public struct URLSessionNetworkClient: NetworkClient {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func getData(from url: URL) async throws -> Data {
        do {
            let (data, response) = try await session.data(from: url)
            if let httpResponse = response as? HTTPURLResponse,
               !(200..<300).contains(httpResponse.statusCode) {
                throw NetworkError.invalidStatusCode(httpResponse.statusCode)
            }
            return data
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.other(error)
        }
    }
}
