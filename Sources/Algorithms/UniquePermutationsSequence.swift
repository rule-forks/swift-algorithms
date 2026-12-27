// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Algorithms open source project
//
// Copyright (c) 2020-2021 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Collection

public struct UniquePermutationsSequence<Base: Swift::Collection> {
    @usableFromInline
    internal let base: Base
    @usableFromInline
    internal let inner: Collection.Permutations<[Base.Index]>
}

extension UniquePermutationsSequence where Base.Element: Swift::Hashable {
    @inlinable
    internal init(_ base: Base, _ range: (some RangeExpression<Int>)?) {
        var sizes: [Base.Element: Int] = [:]
        sizes.reserveCapacity(base.count)
        for element in base {
            sizes[element, default: 0] += 1
        }
        var twins: [Base.Index] = []
        twins.reserveCapacity(base.count)
        for index in base.indices {
            if let size = sizes.updateValue(0, forKey: base[index]) {
                twins.append(contentsOf: repeatElement(index, count: size))
            }
        }
        self.base = base
        self.inner =
            range.map { Collection.Permutations(distinct: twins, lengths: Range(counts: $0)) }
            ?? Collection.Permutations(distinct: twins)
    }
}

extension UniquePermutationsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(base: base, inner: inner.makeIterator())
    }
}

extension UniquePermutationsSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
