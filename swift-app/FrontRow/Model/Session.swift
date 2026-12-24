import Foundation
import Observation

nonisolated enum BackupStatus: Equatable, Sendable {
    case upToDate
    case uploading(photos: Int)
    case waiting(changes: Int)

    var title: String {
        switch self {
        case .upToDate: "Everything is backed up"
        case .uploading(let count): "Backing up \(count) \(count == 1 ? "photo" : "photos")"
        case .waiting(let count): "\(count) \(count == 1 ? "change" : "changes") waiting"
        }
    }

    var detail: String {
        switch self {
        case .upToDate: "Events and photos"
        case .uploading: "You can keep using the app"
        case .waiting: "They'll back up when you're online"
        }
    }
}

/// Who is using the app. Accounts aren't connected yet, so this only lives in
/// memory and everyone starts as a guest.
@Observable
final class Session {
    nonisolated enum User: Equatable, Sendable {
        case guest
        case member(name: String)
    }

    private(set) var user: User
    private(set) var backup: BackupStatus

    init(user: User = .guest, backup: BackupStatus = .upToDate) {
        self.user = user
        self.backup = backup
    }

    func signOut() { user = .guest }
}
