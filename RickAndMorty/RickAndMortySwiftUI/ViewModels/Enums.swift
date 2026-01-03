import Foundation

public enum ListState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

public enum DetailState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}
