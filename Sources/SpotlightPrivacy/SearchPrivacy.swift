/// The result of an `add` or `remove` request.
public enum ChangeResult: Equatable, Sendable {
    /// The list changed and the readback confirmed the change.
    case changed
    /// The list already had the requested state, so nothing was called.
    case unchanged
}

/// Changes the Spotlight Search Privacy list and verifies each change
/// by reading the list back.
public struct SearchPrivacy {
    public let store: any ExclusionStore

    public init(store: any ExclusionStore) {
        self.store = store
    }

    public func list() throws(SpotlightPrivacyError) -> [String] {
        try store.exclusions()
    }

    /// Adds `path`, which must already be canonical.
    public func add(_ path: String) throws(SpotlightPrivacyError) -> ChangeResult {
        let before = try store.exclusions()
        if before.contains(path) {
            return .unchanged
        }
        try store.setExclusion(path, excluded: true)
        let after = try store.exclusions()
        guard after.contains(path) else {
            throw .notApplied(path: path, excluded: true)
        }
        try checkPreserved(before, in: after, changing: path)
        return .changed
    }

    /// Removes `path`, which must already be canonical.
    public func remove(_ path: String) throws(SpotlightPrivacyError) -> ChangeResult {
        let before = try store.exclusions()
        guard before.contains(path) else {
            return .unchanged
        }
        try store.setExclusion(path, excluded: false)
        let after = try store.exclusions()
        guard !after.contains(path) else {
            throw .notApplied(path: path, excluded: false)
        }
        try checkPreserved(before.filter { $0 != path }, in: after, changing: path)
        return .changed
    }

    private func checkPreserved(
        _ expected: [String],
        in after: [String],
        changing path: String
    ) throws(SpotlightPrivacyError) {
        let remaining = Set(after)
        let dropped = expected.filter { !remaining.contains($0) }
        if !dropped.isEmpty {
            throw .unrelatedEntriesRemoved(path: path, entries: dropped)
        }
    }
}
