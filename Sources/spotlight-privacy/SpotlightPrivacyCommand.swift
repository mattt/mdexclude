import ArgumentParser
import Foundation
import SpotlightPrivacy

@main
struct SpotlightPrivacyCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "spotlight-privacy",
        abstract: "Manage the folders that Spotlight Search Privacy excludes.",
        discussion: """
            Calls the private CoreServices functions _MDCopyExclusionList and \
            _MDSetExclusion, which System Settings uses. Each change is verified \
            by reading the list back.

            Exit status: 0 on success, 1 on failure, 3 if this macOS version \
            does not provide the functions.
            """,
        subcommands: [List.self, Add.self, Remove.self]
    )
}

extension SpotlightPrivacyCommand {
    struct List: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Print each excluded path on its own line."
        )

        func run() throws {
            do throws(SpotlightPrivacyError) {
                for path in try makeSearchPrivacy().list() {
                    print(path)
                }
            } catch {
                throw reportFailure(error)
            }
        }
    }

    struct Add: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Exclude a folder from Spotlight."
        )

        @Argument(help: "The folder to exclude. Relative paths and ~ are accepted.")
        var path: String

        func run() throws {
            do throws(SpotlightPrivacyError) {
                let resolved = try PathResolver().resolve(path)
                let result = try makeSearchPrivacy().add(resolved)
                print(result == .changed ? "added: \(resolved)" : "already excluded: \(resolved)")
            } catch {
                throw reportFailure(error)
            }
        }
    }

    struct Remove: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Stop excluding a folder from Spotlight."
        )

        @Argument(help: "The folder to remove from the list. The folder must exist.")
        var path: String

        func run() throws {
            do throws(SpotlightPrivacyError) {
                let resolved = try PathResolver().resolve(path)
                let result = try makeSearchPrivacy().remove(resolved)
                print(
                    result == .changed
                        ? "removed: \(resolved)" : "not in the exclusion list: \(resolved)")
            } catch {
                throw reportFailure(error)
            }
        }
    }
}

private func makeSearchPrivacy() throws(SpotlightPrivacyError) -> SearchPrivacy {
    SearchPrivacy(store: try CoreServicesExclusionStore())
}

/// Prints `error` to standard error and returns the matching exit status.
private func reportFailure(_ error: SpotlightPrivacyError) -> ExitCode {
    FileHandle.standardError.write(Data("spotlight-privacy: \(error)\n".utf8))
    return ExitCode(error.isUnsupported ? 3 : 1)
}
