//
//  NotifiedIdsTests.swift
//  AppleRSSFeedWatcherTests
//

import Testing
@testable import AppleRSSFeedWatcher

@Suite("Notified IDs tests") struct NotifiedIdsTests {

	private let current = (0..<273).map { "current-\($0)" }
	private let stale = (0..<300).map { "stale-\($0)" }

	@MainActor @Test func keepsAllCurrentIdsWhenOverCap() {
		// Stored list already mixes stale and current IDs, as it does after months of use.
		let stored = stale + current.dropLast(5)

		let result = FeedProvider.mergedNotifiedIds(stored: stored, current: current)

		#expect(Set(current).isSubset(of: Set(result)))
	}

	@MainActor @Test func capsAndDropsOldestStaleIdsFirst() {
		let result = FeedProvider.mergedNotifiedIds(stored: stale, current: current)

		#expect(result.count == current.count + 200)
		#expect(Array(result.prefix(200)) == Array(stale.suffix(200)))
	}

	@MainActor @Test func containsNoDuplicates() {
		let result = FeedProvider.mergedNotifiedIds(stored: current + stale.prefix(10), current: current)

		#expect(result.count == Set(result).count)
	}
}
