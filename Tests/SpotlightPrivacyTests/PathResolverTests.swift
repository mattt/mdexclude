import Foundation
import Testing

@testable import SpotlightPrivacy

/// Swift Testing creates a new instance, and so a new directory, for each test.
@Suite final class PathResolverTests {
    /// A temporary directory with symlinks resolved, because `/var` is a link on macOS.
    let root: String

    init() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("spotlight-privacy-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        // `resolvingSymlinksInPath()` strips `/private`, so use realpath(3).
        let resolved = try #require(realpath(url.path, nil))
        defer { free(resolved) }
        root = String(cString: resolved)
        try FileManager.default.createDirectory(
            atPath: root + "/home/My Folder", withIntermediateDirectories: true)
        try FileManager.default.createDirectory(
            atPath: root + "/work", withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(atPath: root)
    }

    var resolver: PathResolver {
        PathResolver(currentDirectory: root + "/work", homeDirectory: root + "/home")
    }

    @Test func expandsTilde() throws {
        #expect(try resolver.resolve("~") == root + "/home")
        #expect(try resolver.resolve("~/My Folder") == root + "/home/My Folder")
    }

    @Test func resolvesRelativePathsAndDots() throws {
        #expect(try resolver.resolve(".") == root + "/work")
        #expect(try resolver.resolve("../home/./My Folder/") == root + "/home/My Folder")
    }

    @Test func resolvesSymlinkedParent() throws {
        try FileManager.default.createSymbolicLink(
            atPath: root + "/link", withDestinationPath: root + "/home")
        #expect(try resolver.resolve(root + "/link/My Folder") == root + "/home/My Folder")
    }

    @Test func resolvesPrivateTmp() throws {
        let name = "spotlight-privacy-tests-\(UUID().uuidString)"
        try FileManager.default.createDirectory(
            atPath: "/tmp/" + name, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(atPath: "/tmp/" + name) }
        #expect(try resolver.resolve("/tmp/" + name) == "/private/tmp/" + name)
    }

    @Test func refusesSymlinkedTarget() throws {
        try FileManager.default.createSymbolicLink(
            atPath: root + "/link", withDestinationPath: root + "/home")
        #expect(throws: SpotlightPrivacyError.invalidPath("refusing symbolic link: \(root)/link/"))
        {
            try resolver.resolve(root + "/link/")
        }
    }

    @Test func refusesMissingPath() {
        #expect(throws: SpotlightPrivacyError.invalidPath("directory does not exist: missing")) {
            try resolver.resolve("missing")
        }
    }

    @Test func refusesFile() throws {
        FileManager.default.createFile(atPath: root + "/work/file.txt", contents: Data())
        #expect(throws: SpotlightPrivacyError.invalidPath("not a directory: file.txt")) {
            try resolver.resolve("file.txt")
        }
    }

    @Test func refusesEmptyPath() {
        #expect(throws: SpotlightPrivacyError.invalidPath("path must not be empty")) {
            try resolver.resolve("  ")
        }
    }
}
