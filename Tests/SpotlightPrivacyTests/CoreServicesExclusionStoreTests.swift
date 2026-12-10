import Testing

@testable import SpotlightPrivacy

/// These tests load frameworks but never read or change the live list.
@Suite struct CoreServicesExclusionStoreTests {
    @Test func missingFrameworkIsUnsupported() {
        do {
            _ = try CoreServicesExclusionStore(frameworkPath: "/nonexistent/CoreServices")
            Issue.record("expected an error")
        } catch {
            #expect(error.isUnsupported)
        }
    }

    @Test func missingSymbolIsUnsupported() {
        let path = "/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation"
        #expect(throws: SpotlightPrivacyError.unavailable("_MDCopyExclusionList is not in \(path)"))
        {
            try CoreServicesExclusionStore(frameworkPath: path)
        }
    }

    @Test func installedCoreServicesProvidesFunctions() throws {
        _ = try CoreServicesExclusionStore()
    }
}
