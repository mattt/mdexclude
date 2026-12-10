import Testing

@testable import SpotlightPrivacy

@Suite struct SearchPrivacyTests {
    @Test func addAppendsPathAndKeepsOtherEntries() throws {
        let store = FakeExclusionStore(["/Volumes/Backup", "/Users/me/Private"])
        let result = try SearchPrivacy(store: store).add("/Users/me/Scratch")
        #expect(result == .changed)
        #expect(store.entries == ["/Volumes/Backup", "/Users/me/Private", "/Users/me/Scratch"])
    }

    @Test func addSkipsPathAlreadyInList() throws {
        let store = FakeExclusionStore(["/Users/me/Scratch"])
        let result = try SearchPrivacy(store: store).add("/Users/me/Scratch")
        #expect(result == .unchanged)
        #expect(store.setCalls.isEmpty)
    }

    @Test func removeDeletesOnlyThePath() throws {
        let store = FakeExclusionStore(["/a", "/b", "/c"])
        let result = try SearchPrivacy(store: store).remove("/b")
        #expect(result == .changed)
        #expect(store.entries == ["/a", "/c"])
    }

    @Test func removeSkipsPathNotInList() throws {
        let store = FakeExclusionStore(["/a"])
        let result = try SearchPrivacy(store: store).remove("/b")
        #expect(result == .unchanged)
        #expect(store.setCalls.isEmpty)
    }

    @Test func nonzeroStatusIsReported() {
        let store = FakeExclusionStore([], behavior: .returnStatus(-50))
        #expect(throws: SpotlightPrivacyError.setFailed(path: "/x", excluded: true, status: -50)) {
            try SearchPrivacy(store: store).add("/x")
        }
    }

    @Test func addFailsWhenReadbackLacksPath() {
        let store = FakeExclusionStore(["/a"], behavior: .ignoreChange)
        #expect(throws: SpotlightPrivacyError.notApplied(path: "/x", excluded: true)) {
            try SearchPrivacy(store: store).add("/x")
        }
    }

    @Test func removeFailsWhenReadbackStillHasPath() {
        let store = FakeExclusionStore(["/x"], behavior: .ignoreChange)
        #expect(throws: SpotlightPrivacyError.notApplied(path: "/x", excluded: false)) {
            try SearchPrivacy(store: store).remove("/x")
        }
    }

    @Test func addFailsWhenUnrelatedEntriesDisappear() {
        let store = FakeExclusionStore(["/a", "/b"], behavior: .dropOtherEntries)
        #expect(
            throws: SpotlightPrivacyError.unrelatedEntriesRemoved(
                path: "/x", entries: ["/a", "/b"])
        ) {
            try SearchPrivacy(store: store).add("/x")
        }
    }

    @Test func removeFailsWhenUnrelatedEntriesDisappear() {
        let store = FakeExclusionStore(["/a", "/x"], behavior: .dropOtherEntries)
        #expect(throws: SpotlightPrivacyError.unrelatedEntriesRemoved(path: "/x", entries: ["/a"]))
        {
            try SearchPrivacy(store: store).remove("/x")
        }
    }
}
