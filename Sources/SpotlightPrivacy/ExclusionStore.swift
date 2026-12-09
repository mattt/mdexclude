/// Reads and changes the Spotlight Search Privacy exclusion list.
public protocol ExclusionStore {
    /// Returns the paths in the exclusion list.
    func exclusions() throws(SpotlightPrivacyError) -> [String]

    /// Adds `path` to the exclusion list when `excluded` is true,
    /// and removes it when `excluded` is false.
    func setExclusion(_ path: String, excluded: Bool) throws(SpotlightPrivacyError)
}
