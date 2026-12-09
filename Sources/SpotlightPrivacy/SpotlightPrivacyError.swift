/// An error from reading or changing the Spotlight Search Privacy list.
public enum SpotlightPrivacyError: Error, Equatable, CustomStringConvertible {
    /// The host does not provide a framework or function that the tool needs.
    case unavailable(String)
    /// A CoreServices function returned an unusable value.
    case readFailed(String)
    /// `_MDSetExclusion` returned a nonzero status.
    case setFailed(path: String, excluded: Bool, status: Int32)
    /// The path argument cannot be used.
    case invalidPath(String)
    /// The list read back after a change does not show the change.
    case notApplied(path: String, excluded: Bool)
    /// Entries that the change did not target disappeared from the list.
    case unrelatedEntriesRemoved(path: String, entries: [String])

    /// Whether the error means that the host does not support the private API.
    public var isUnsupported: Bool {
        if case .unavailable = self { return true }
        return false
    }

    public var description: String {
        switch self {
        case .unavailable(let message):
            return "unsupported: \(message)"
        case .readFailed(let message):
            return message
        case .setFailed(let path, let excluded, let status):
            let action = excluded ? "add" : "remove"
            return "_MDSetExclusion failed to \(action) \(path) (status \(status))"
        case .invalidPath(let message):
            return message
        case .notApplied(let path, let excluded):
            return excluded
                ? "Spotlight did not keep \(path) in the exclusion list on readback"
                : "Spotlight kept \(path) in the exclusion list after removal"
        case .unrelatedEntriesRemoved(let path, let entries):
            return "unrelated Search Privacy entries disappeared after changing \(path): "
                + entries.joined(separator: ", ")
        }
    }
}
