import Foundation

public struct RMLocationReferenceResponse: Codable, Equatable {
    public let name: String
    public let url: String
}

extension RMLocationReferenceResponse {
  
    public func toDomain() -> RMLocationReference {
        return RMLocationReference(name: name, url: url)
    }
}
