import Foundation
import SwiftTreeSitter

extension IndexSet {
	// Build one UTF-16 set in place. Repeated unions copy the accumulated
	// disjoint ranges when a document contains many inline paragraphs.
	init(includedRanges: [TSRange]) {
		self.init()
		for range in includedRanges {
			insert(integersIn: Range(range.bytes.range) ?? 0..<0)
		}
	}

	init(integersIn nsRange: NSRange) {
		self.init(integersIn: Range(nsRange) ?? 0..<0)
	}
}
