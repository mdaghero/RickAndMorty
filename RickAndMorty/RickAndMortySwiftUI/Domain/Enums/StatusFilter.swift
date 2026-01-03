import Foundation

public enum StatusFilter: String, CaseIterable, Identifiable {
    case all
    case alive
    case dead
    case unknown

    public var id: String { rawValue }

    public var queryValue: String? {
        switch self {
        case .all: return nil
        case .alive, .dead, .unknown: return rawValue
        }
    }

    public var displayName: String {
        switch self {
        case .all: return "All"
        case .alive: return "Alive"
        case .dead: return "Dead"
        case .unknown: return "Unknown"
        }
    }
}
