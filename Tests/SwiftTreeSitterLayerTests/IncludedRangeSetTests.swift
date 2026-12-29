import Foundation
import SwiftTreeSitter
@testable import SwiftTreeSitterLayer
import Testing

struct IncludedRangeSetTests {
	private func tsRange(_ bytes: Range<UInt32>) -> TSRange {
		let start = Point(row: UInt32(0), column: bytes.lowerBound)
		let end = Point(row: UInt32(0), column: bytes.upperBound)
		return TSRange(points: start..<end, bytes: bytes)
	}

	@Test func coverageUsesUTF16AndKeepsGaps() {
		// Byte endpoints are halved individually, including the odd endpoints.
		let bytes: [Range<UInt32>] = [
			44..<60, 6..<13, 8..<10, 12..<16, 6..<13,
			0..<0, 19..<21, 32..<33, 56..<62,
		]
		let ranges = bytes.map(tsRange)
		let old = ranges.reduce(into: IndexSet()) {
			$0.formUnion(IndexSet(integersIn: $1.bytes.range))
		}
		let coverage = IndexSet(includedRanges: ranges)
		#expect(coverage == old)
		#expect(Array(coverage.rangeView) == [3..<8, 9..<10, 22..<31])
		#expect(IndexSet(includedRanges: []).isEmpty)
	}

	@Test func manySeparatedParagraphsKeepEveryInterval() {
		// The signed one-million-byte Markdown case has 23,256 pairs
		// of heading and paragraph ranges. Compare all intervals, not just the ends.
		let count = 23_256
		let expected = (0..<count).flatMap { i -> [Range<Int>] in
			let start = i * 43
			return [(start + 2)..<(start + 9), (start + 11)..<(start + 41)]
		}
		let ranges = expected.map { tsRange(UInt32($0.lowerBound * 2)..<UInt32($0.upperBound * 2)) }
		let coverage = IndexSet(includedRanges: ranges)
		#expect(coverage.rangeView.elementsEqual(expected))
	}
}
