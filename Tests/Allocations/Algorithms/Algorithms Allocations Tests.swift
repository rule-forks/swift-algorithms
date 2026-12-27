// Counted calls that `rule codes allocations --count` cannot write itself. Each runs one call of this
// package, and the same call of the original it is compared with.
#if (os(macOS) || os(Linux)) && !DEBUG
    import Algorithms
    import Benchmark
    import Testing

    /// A mutable collection that only goes forward, which reaches the rotations and partition of
    /// `MutableCollection` rather than the bidirectional ones.
    private struct Forward: Swift::MutableCollection {
        var elements: [Int]

        init(_ elements: [Int]) { self.elements = elements }

        var startIndex: Int { 0 }
        var endIndex: Int { elements.count }

        func index(after i: Int) -> Int { i + 1 }

        subscript(position: Int) -> Int {
            get { elements[position] }
            set { elements[position] = newValue }
        }
    }

    /// A generator that gives the same numbers at each run.
    private struct Counter: RandomNumberGenerator {
        var state: UInt64 = 0

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            return state
        }
    }

    extension Allocations {
        @Test func adjacentPairsCollectionMembers() {
            let base = [1, 2, 3, 4, 5].adjacentPairs()
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("AdjacentPairsCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("AdjacentPairsCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("AdjacentPairsCollection.Index.hash(into:)", expected: 0) {
                var hasher = Hasher()
                start.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("AdjacentPairsCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("AdjacentPairsCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("AdjacentPairsCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("AdjacentPairsCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("AdjacentPairsCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("AdjacentPairsCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("AdjacentPairsCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("AdjacentPairsCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
            Self.record("AdjacentPairsCollection.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func adjacentPairsSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).adjacentPairs()
            Self.record("AdjacentPairsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("AdjacentPairsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("AdjacentPairsSequence.underestimatedCount", expected: 0) { Benchmark.consume(base.underestimatedCount) }
        }

        @Test func chain2SequenceMembers() {
            let base = chain([1, 2], [3, 4])
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("Chain2Sequence.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("Chain2Sequence.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("Chain2Sequence.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("Chain2Sequence.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("Chain2Sequence.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("Chain2Sequence.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("Chain2Sequence.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("Chain2Sequence.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("Chain2Sequence.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func chain2SequenceSequenceMembers() {
            let base = chain(stride(from: 0, to: 5, by: 1), stride(from: 0, to: 5, by: 1))
            Self.record("Chain2Sequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("Chain2Sequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func chunkedByCollectionMembers() {
            let base = [1, 2, 3, 4, 5].lazy.chunked(by: { $1 == $0 + 1 && $1 != 3 })
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("ChunkedByCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("ChunkedByCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("ChunkedByCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("ChunkedByCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("ChunkedByCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("ChunkedByCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("ChunkedByCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func chunkedOnCollectionMembers() {
            let base = [1, 2, 3, 4, 5].lazy.chunked(on: { $0 / 2 })
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("ChunkedOnCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("ChunkedOnCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("ChunkedOnCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("ChunkedOnCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("ChunkedOnCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func chunksOfCountCollectionMembers() {
            let base = [1, 2, 3, 4, 5].chunks(ofCount: 2)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("ChunksOfCountCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("ChunksOfCountCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("ChunksOfCountCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("ChunksOfCountCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("ChunksOfCountCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("ChunksOfCountCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("ChunksOfCountCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("ChunksOfCountCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("ChunksOfCountCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("ChunksOfCountCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
            Self.record("ChunksOfCountCollection.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func combinationsSequenceSequenceMembers() {
            let base = [1, 2, 3, 4].combinations(ofCount: 2)
            Self.record("CombinationsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("CombinationsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("CombinationsSequence.underestimatedCount", expected: 0) { Benchmark.consume(base.underestimatedCount) }
        }

        @Test func combinationsSequenceCount() {
            let base = [1, 2, 3, 4].combinations(ofCount: 2)
            Self.record("CombinationsSequence.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func compactedCollectionMembers() {
            let base = [1, nil, 2, nil, 3].compacted()
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("CompactedCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("CompactedCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("CompactedCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("CompactedCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("CompactedCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func compactedSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { $0 % 2 == 0 ? $0 : nil }.compacted()
            Self.record("CompactedSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("CompactedSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func cycledSequenceSequenceMembers() {
            let base = [1, 2, 3].cycled()
            Self.record("CycledSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("CycledSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func cycledTimesCollectionMembers() {
            let base = [1, 2, 3].cycled(times: 2)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("CycledTimesCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("CycledTimesCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("CycledTimesCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("CycledTimesCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("CycledTimesCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("CycledTimesCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("CycledTimesCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("CycledTimesCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("CycledTimesCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("CycledTimesCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
            Self.record("CycledTimesCollection.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func evenlyChunkedCollectionMembers() {
            let base = [1, 2, 3, 4, 5].evenlyChunked(in: 2)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("EvenlyChunkedCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("EvenlyChunkedCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("EvenlyChunkedCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("EvenlyChunkedCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("EvenlyChunkedCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("EvenlyChunkedCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("EvenlyChunkedCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("EvenlyChunkedCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("EvenlyChunkedCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("EvenlyChunkedCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func exclusiveReductionsSequenceMembers() {
            let base = [1, 2, 3, 4, 5].lazy.reductions(0, { $0 + $1 })
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("ExclusiveReductionsSequence.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("ExclusiveReductionsSequence.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("ExclusiveReductionsSequence.Index.hash(into:)", expected: 0) {
                var hasher = Hasher()
                start.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("ExclusiveReductionsSequence.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("ExclusiveReductionsSequence.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("ExclusiveReductionsSequence.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("ExclusiveReductionsSequence.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("ExclusiveReductionsSequence.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
        }

        @Test func exclusiveReductionsSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.reductions(0, { $0 + $1 })
            Self.record("ExclusiveReductionsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("ExclusiveReductionsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func inclusiveReductionsSequenceMembers() {
            let base = [1, 2, 3, 4, 5].lazy.reductions({ $0 + $1 })
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("InclusiveReductionsSequence.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("InclusiveReductionsSequence.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("InclusiveReductionsSequence.Index.hash(into:)", expected: 0) {
                var hasher = Hasher()
                start.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("InclusiveReductionsSequence.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("InclusiveReductionsSequence.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("InclusiveReductionsSequence.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("InclusiveReductionsSequence.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("InclusiveReductionsSequence.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
        }

        @Test func inclusiveReductionsSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.reductions({ $0 + $1 })
            Self.record("InclusiveReductionsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("InclusiveReductionsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func indexedCollectionMembers() {
            let base = [1, 2, 3, 4, 5].indexed()
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("IndexedCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("IndexedCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("IndexedCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("IndexedCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("IndexedCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("IndexedCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("IndexedCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("IndexedCollection.indices", expected: 0) { Benchmark.consume(base.indices) }
            Self.record("IndexedCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func interspersedSequenceMembers() {
            let base = [1, 2, 3, 4, 5].interspersed(with: 0)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("InterspersedSequence.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("InterspersedSequence.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("InterspersedSequence.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("InterspersedSequence.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("InterspersedSequence.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("InterspersedSequence.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("InterspersedSequence.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("InterspersedSequence.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("InterspersedSequence.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func interspersedSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).interspersed(with: 0)
            Self.record("InterspersedSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("InterspersedSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func joinedByClosureCollectionMembers() {
            let base = [[1, 2], [3], [4, 5]].lazy.joined(by: { (_: [Int], _: [Int]) in 0 })
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("JoinedByClosureCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("JoinedByClosureCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("JoinedByClosureCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("JoinedByClosureCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("JoinedByClosureCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("JoinedByClosureCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("JoinedByClosureCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("JoinedByClosureCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("JoinedByClosureCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("JoinedByClosureCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func joinedByClosureSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { [$0] }.joined(by: { (_: [Int], _: [Int]) in 0 })
            Self.record("JoinedByClosureSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("JoinedByClosureSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func joinedByCollectionMembers() {
            let base = [[1, 2], [3], [4, 5]].lazy.joined(by: 0)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("JoinedByCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("JoinedByCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("JoinedByCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("JoinedByCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("JoinedByCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("JoinedByCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("JoinedByCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("JoinedByCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("JoinedByCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("JoinedByCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func joinedBySequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { [$0] }.joined(by: 0)
            Self.record("JoinedBySequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("JoinedBySequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func permutationsSequenceSequenceMembers() {
            let base = [1, 2, 3].permutations()
            Self.record("PermutationsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("PermutationsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func permutationsSequenceCount() {
            let base = [1, 2, 3].permutations()
            Self.record("PermutationsSequence.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func product2SequenceMembers() {
            let base = product([1, 2], [3, 4])
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("Product2Sequence.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("Product2Sequence.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("Product2Sequence.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("Product2Sequence.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("Product2Sequence.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("Product2Sequence.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("Product2Sequence.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("Product2Sequence.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("Product2Sequence.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func product2SequenceSequenceMembers() {
            let base = product(stride(from: 0, to: 5, by: 1), [1, 2])
            Self.record("Product2Sequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("Product2Sequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func product2SequenceCount() {
            let base = product([1, 2], [3, 4])
            Self.record("Product2Sequence.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func splitCollectionMembers() {
            let base = [1, 0, 2, 0, 3].lazy.split(separator: 0)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("SplitCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("SplitCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("SplitCollection.Index.hash(into:)", expected: 0) {
                var hasher = Hasher()
                start.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("SplitCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("SplitCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("SplitCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("SplitCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
        }

        @Test func splitSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).lazy.split(separator: 2)
            Self.record("SplitSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("SplitSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func stridingCollectionMembers() {
            let base = [1, 2, 3, 4, 5].striding(by: 2)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("StridingCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("StridingCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("StridingCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("StridingCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("StridingCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("StridingCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("StridingCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("StridingCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("StridingCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
            Self.record("StridingCollection.count", expected: 0) { Benchmark.consume(base.count) }
        }

        @Test func stridingCollectionStriding() {
            let base = [1, 2, 3, 4, 5].striding(by: 2)
            Self.record("StridingCollection.striding(by:)", expected: 0) { Benchmark.consume(base.striding(by: 2)) }
        }

        @Test func stridingSequenceSequenceMembers() {
            let base = stride(from: 0, to: 5, by: 1).striding(by: 2)
            Self.record("StridingSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("StridingSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func stridingSequenceStriding() {
            let base = stride(from: 0, to: 5, by: 1).striding(by: 2)
            Self.record("StridingSequence.striding(by:)", expected: 0) { Benchmark.consume(base.striding(by: 2)) }
        }

        @Test func uniquePermutationsSequenceSequenceMembers() {
            let base = [1, 1, 2].uniquePermutations()
            Self.record("UniquePermutationsSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("UniquePermutationsSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func uniquedSequenceSequenceMembers() {
            let base = [1, 2, 1, 3].uniqued()
            Self.record("UniquedSequence.makeIterator()", expected: 0) { Benchmark.consume(base.makeIterator()) }
            Self.record("UniquedSequence.Iterator.next()", expected: 1) {
                var iterator = base.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test func windowsOfCountCollectionMembers() {
            let base = [1, 2, 3, 4, 5].windows(ofCount: 2)
            let start = base.startIndex
            let second = base.index(after: start)
            let end = base.endIndex
            Self.record("WindowsOfCountCollection.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("WindowsOfCountCollection.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("WindowsOfCountCollection.startIndex", expected: 0) { Benchmark.consume(base.startIndex) }
            Self.record("WindowsOfCountCollection.endIndex", expected: 0) { Benchmark.consume(base.endIndex) }
            Self.record("WindowsOfCountCollection.index(after:)", expected: 0) { Benchmark.consume(base.index(after: start)) }
            Self.record("WindowsOfCountCollection.subscript(_:)", expected: 0) { Benchmark.consume(base[start]) }
            Self.record("WindowsOfCountCollection.index(_:offsetBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1)) }
            Self.record("WindowsOfCountCollection.index(_:offsetBy:limitedBy:)", expected: 0) { Benchmark.consume(base.index(start, offsetBy: 1, limitedBy: end)) }
            Self.record("WindowsOfCountCollection.distance(from:to:)", expected: 0) { Benchmark.consume(base.distance(from: start, to: end)) }
            Self.record("WindowsOfCountCollection.index(before:)", expected: 0) { Benchmark.consume(base.index(before: end)) }
        }

        @Test func trimWhile() {
            let base = [1, 2, 3, 4, 5][...]
            Self.record("BidirectionalCollection.trim(while:)", expected: 0) {
                var copy = base
                copy.trim(while: { $0 == 1 })
                Benchmark.consume(copy)
            }
        }

        @Test func trimSuffixWhile() {
            let base = [1, 2, 3, 4, 5][...]
            Self.record("BidirectionalCollection.trimSuffix(while:)", expected: 0) {
                var copy = base
                copy.trimSuffix(while: { $0 == 5 })
                Benchmark.consume(copy)
            }
        }

        @Test func trimPrefixWhile() {
            let base = [1, 2, 3, 4, 5][...]
            Self.record("Collection.trimPrefix(while:)", expected: 0) {
                var copy = base
                copy.trimPrefix(while: { $0 == 1 })
                Benchmark.consume(copy)
            }
        }

        @Test func collectionJoinedByElement() {
            let base = [[1, 2], [3], [4, 5]]
            Self.record("Collection.joined(by: Element.Element)", expected: 0) { Benchmark.consume(base.joined(by: 0)) }
        }

        @Test func collectionJoinedBySeparator() {
            let base = [[1, 2], [3], [4, 5]]
            Self.record("Collection.joined(by: Separator)", expected: 0) { Benchmark.consume(base.joined(by: [0])) }
        }

        @Test func uniquePermutationsOfRange() {
            let base = [1, 1, 2]
            Self.record("Collection.uniquePermutations(ofCount: R)", expected: 0) { Benchmark.consume(base.uniquePermutations(ofCount: 1...2)) }
        }

        @Test func combinationsOfRange() {
            let base = [1, 2, 3, 4, 5]
            Self.record("Collection.combinations(ofCount: R)", expected: 0) { Benchmark.consume(base.combinations(ofCount: 1...2)) }
        }

        @Test func permutationsOfRange() {
            let base = [1, 2, 3, 4, 5]
            Self.record("Collection.permutations(ofCount: R)", expected: 0) { Benchmark.consume(base.permutations(ofCount: 1...2)) }
        }

        @Test func collectionCompacted() {
            let base = [1, nil, 2]
            Self.record("Collection.compacted()", expected: 0) { Benchmark.consume(base.compacted()) }
        }

        @Test func lazySplitSeparator() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { $0 }
            Self.record("LazySequenceProtocol.split(separator: Element, maxSplits: Int, omittingEmptySubsequences: Bool) where Element: Equatable", expected: 0) { Benchmark.consume(base.split(separator: 2)) }
        }

        @Test func lazyCollectionSplitSeparator() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.split(separator: Element, maxSplits: Int, omittingEmptySubsequences: Bool) where Element: Equatable, Elements: Collection, Self: Collection", expected: 0) { Benchmark.consume(base.split(separator: 2)) }
        }

        @Test func lazySplitWhere() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { $0 }
            Self.record("LazySequenceProtocol.split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator: (Element) -> Bool)", expected: 0) { Benchmark.consume(base.split(whereSeparator: { $0 == 2 })) }
        }

        @Test func lazyCollectionSplitWhere() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator: (Element) -> Bool) where Elements: Collection, Self: Collection", expected: 0) { Benchmark.consume(base.split(whereSeparator: { $0 == 2 })) }
        }

        @Test func lazyJoinedElement() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { [$0] }
            Self.record("LazySequenceProtocol.joined(by: (Element, Element) -> Element.Element) where Element: Sequence", expected: 0) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> Int in 0 })) }
        }

        @Test func lazyJoinedSeparator() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { [$0] }
            Self.record("LazySequenceProtocol.joined(by: (Element, Element) -> Separator) where Element: Sequence", expected: 0) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> [Int] in [] })) }
        }

        @Test func lazyCollectionJoinedElement() {
            let base = [[1, 2], [3], [4, 5]].lazy
            Self.record("LazySequenceProtocol.joined(by: (Element, Element) -> Element.Element) where Element: Collection, Elements: Collection", expected: 0) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> Int in 0 })) }
        }

        @Test func lazyCollectionJoinedSeparator() {
            let base = [[1, 2], [3], [4, 5]].lazy
            Self.record("LazySequenceProtocol.joined(by: (Element, Element) -> Separator) where Element: Collection, Elements: Collection", expected: 0) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> [Int] in [] })) }
        }

        @Test func lazyChunkedBy() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.chunked(by:)", expected: 0) { Benchmark.consume(base.chunked(by: { $0 < $1 })) }
        }

        @Test func lazyChunkedOn() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.chunked(on:)", expected: 0) { Benchmark.consume(base.chunked(on: { $0 / 2 })) }
        }

        @Test func lazyReductionsInitial() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.reductions(_:_:)", expected: 0) { Benchmark.consume(base.reductions(0, { $0 + $1 })) }
        }

        @Test func lazyReductionsInto() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.reductions(into:_:)", expected: 0) { Benchmark.consume(base.reductions(into: 0, { $0 += $1 })) }
        }

        @Test func lazyReductions() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.reductions(_:)", expected: 0) { Benchmark.consume(base.reductions({ $0 + $1 })) }
        }

        @Test func lazyUniquedOn() {
            let base = [1, 2, 3, 4, 5].lazy
            Self.record("LazySequenceProtocol.uniqued(on:)", expected: 0) { Benchmark.consume(base.uniqued(on: { $0 / 2 })) }
        }

        @Test func forwardPartition() {
            let base = Forward([1, 2, 3, 4, 5])
            Self.record("MutableCollection.partition(subrange: Range<Index>, by: (Element) throws -> Bool)", expected: 0) {
                var copy = base
                Benchmark.consume(copy.partition(subrange: 1..<4, by: { $0 % 2 == 0 }))
                Benchmark.consume(copy)
            }
        }

        @Test func forwardRotateSubrange() {
            let base = Forward([1, 2, 3, 4, 5])
            Self.record("MutableCollection.rotate(subrange: Range<Index>, toStartAt: Index)", expected: 0) {
                var copy = base
                Benchmark.consume(copy.rotate(subrange: 1..<4, toStartAt: 2))
                Benchmark.consume(copy)
            }
        }

        @Test func forwardRotate() {
            let base = Forward([1, 2, 3, 4, 5])
            Self.record("MutableCollection.rotate(toStartAt: Index)", expected: 0) {
                var copy = base
                Benchmark.consume(copy.rotate(toStartAt: 2))
                Benchmark.consume(copy)
            }
        }

        @Test func sequenceMin() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.min(count:)", expected: 1) { Benchmark.consume(base.min(count: 2)) }
        }

        @Test func sequenceMax() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.max(count:)", expected: 1) { Benchmark.consume(base.max(count: 2)) }
        }

        @Test func sequenceMinSorted() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.min(count:sortedBy:)", expected: 1) { Benchmark.consume(base.min(count: 2, sortedBy: { $0 < $1 })) }
        }

        @Test func sequenceMaxSorted() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.max(count:sortedBy:)", expected: 1) { Benchmark.consume(base.max(count: 2, sortedBy: { $0 < $1 })) }
        }

        @Test func sequenceJoinedElement() {
            let base = AnySequence([[1, 2], [3], [4, 5]])
            Self.record("Sequence.joined(by: Element.Element)", expected: 0) { Benchmark.consume(base.joined(by: 0)) }
        }

        @Test func sequenceJoinedSeparator() {
            let base = AnySequence([[1, 2], [3], [4, 5]])
            Self.record("Sequence.joined(by: Separator)", expected: 0) { Benchmark.consume(base.joined(by: [0])) }
        }

        @Test func sequenceJoinedClosureElement() {
            let base = AnySequence([[1, 2], [3], [4, 5]])
            Self.record("Sequence.joined(by: (Element, Element) throws -> Element.Element)", expected: 1) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> Int in 0 })) }
        }

        @Test func sequenceJoinedClosureSeparator() {
            let base = AnySequence([[1, 2], [3], [4, 5]])
            Self.record("Sequence.joined(by: (Element, Element) throws -> Separator)", expected: 1) { Benchmark.consume(base.joined(by: { (_: [Int], _: [Int]) -> [Int] in [0] })) }
        }

        @Test func sequenceAdjacentPairs() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.adjacentPairs()", expected: 0) { Benchmark.consume(base.adjacentPairs()) }
        }

        @Test func sequenceCompacted() {
            let base = stride(from: 0, to: 5, by: 1).lazy.map { $0 % 2 == 0 ? $0 : nil }
            Self.record("Sequence.compacted()", expected: 0) { Benchmark.consume(base.compacted()) }
        }

        @Test func sequencePartitioned() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.partitioned(by:)", expected: 2) { Benchmark.consume(base.partitioned(by: { $0 % 2 == 0 })) }
        }

        @Test func sequenceSampleUsing() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.randomSample(count:using:)", expected: 1) {
                var generator = Counter()
                Benchmark.consume(base.randomSample(count: 2, using: &generator))
            }
        }

        @Test func sequenceSample() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.randomSample(count:)", expected: 1) { Benchmark.consume(base.randomSample(count: 2)) }
        }

        @Test func sequenceStriding() {
            let base = stride(from: 0, to: 5, by: 1)
            Self.record("Sequence.striding(by:)", expected: 0) { Benchmark.consume(base.striding(by: 2)) }
        }

        @Test func chainOfTwo() {
            let first = [1, 2]
            let second = [3, 4]
            Self.record("chain(_:_:)", expected: 0) { Benchmark.consume(chain(first, second)) }
        }
    }
#endif
