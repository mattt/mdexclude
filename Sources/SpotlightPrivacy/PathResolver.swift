import Foundation

/// Converts a path from the command line into the absolute,
/// symlink-free form that Spotlight stores in its exclusion list.
public struct PathResolver: Sendable {
    public var currentDirectory: String
    public var homeDirectory: String

    public init(
        currentDirectory: String = FileManager.default.currentDirectoryPath,
        homeDirectory: String = NSHomeDirectory()
    ) {
        self.currentDirectory = currentDirectory
        self.homeDirectory = homeDirectory
    }

    /// Resolves `rawPath` to a canonical absolute path.
    ///
    /// The resolver expands `~`, makes relative paths absolute against
    /// `currentDirectory`, and resolves symbolic links in parent directories.
    /// It refuses a path whose last component is a symbolic link,
    /// because Spotlight would exclude the link target instead.
    /// The path must name an existing directory.
    public func resolve(_ rawPath: String) throws(SpotlightPrivacyError) -> String {
        guard !rawPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw .invalidPath("path must not be empty")
        }
        let absolute = makeAbsolute(expandTilde(rawPath))

        var info = stat()
        let leaf =
            absolute.count > 1 && absolute.hasSuffix("/")
            ? String(absolute.reversed().drop(while: { $0 == "/" }).reversed())
            : absolute
        if lstat(leaf, &info) == 0 {
            if info.st_mode & S_IFMT == S_IFLNK {
                throw .invalidPath("refusing symbolic link: \(rawPath)")
            }
            guard info.st_mode & S_IFMT == S_IFDIR else {
                throw .invalidPath("not a directory: \(rawPath)")
            }
            guard let resolved = realPath(absolute) else {
                throw .invalidPath("cannot resolve \(rawPath): \(String(cString: strerror(errno)))")
            }
            return resolved
        }

        throw .invalidPath("directory does not exist: \(rawPath)")
    }

    private func expandTilde(_ path: String) -> String {
        if path == "~" {
            return homeDirectory
        }
        if path.hasPrefix("~/") {
            return homeDirectory + path.dropFirst()
        }
        if path.hasPrefix("~") {
            return (path as NSString).expandingTildeInPath
        }
        return path
    }

    private func makeAbsolute(_ path: String) -> String {
        path.hasPrefix("/") ? path : currentDirectory + "/" + path
    }

    private func realPath(_ path: String) -> String? {
        guard let pointer = realpath(path, nil) else { return nil }
        defer { free(pointer) }
        return String(cString: pointer)
    }
}
