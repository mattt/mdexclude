@testable import SpotlightPrivacy

/// An in-memory exclusion store that can simulate CoreServices failures.
final class FakeExclusionStore: ExclusionStore {
    enum Behavior {
        case normal
        case returnStatus(Int32)
        case ignoreChange
        case dropOtherEntries
    }

    var entries: [String]
    var behavior: Behavior
    private(set) var setCalls: [(path: String, excluded: Bool)] = []

    init(_ entries: [String], behavior: Behavior = .normal) {
        self.entries = entries
        self.behavior = behavior
    }

    func exclusions() throws(SpotlightPrivacyError) -> [String] {
        entries
    }

    func setExclusion(_ path: String, excluded: Bool) throws(SpotlightPrivacyError) {
        setCalls.append((path, excluded))
        switch behavior {
        case .returnStatus(let status):
            throw .setFailed(path: path, excluded: excluded, status: status)
        case .ignoreChange:
            return
        case .dropOtherEntries:
            entries = excluded ? [path] : []
        case .normal:
            if excluded {
                entries.append(path)
            } else {
                entries.removeAll { $0 == path }
            }
        }
    }
}
