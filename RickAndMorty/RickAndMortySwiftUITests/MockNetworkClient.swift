import Foundation
import RickAndMorty

final class MockNetworkClient: NetworkClient {

    var data: Data? = nil
    var error: Error? = nil

    func getData(from url: URL) async throws -> Data {
        if let error = error {
            throw error
        }
        return data ?? Data()
    }
}
