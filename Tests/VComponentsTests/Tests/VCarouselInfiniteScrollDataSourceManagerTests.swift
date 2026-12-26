//
//  VCarouselInfiniteScrollDataSourceManagerTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if !os(tvOS)

import Testing
import VComponents

struct VCarouselInfiniteScrollDataSourceManagerTests {
    // MARK: Tests - Inflation
    @Test
    func repeatsDataForEveryGroup() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager()

        #expect(manager.count == 3)
        #expect(manager.countInflated == 9)
        #expect(manager.dataInflated == [1, 2, 3, 1, 2, 3, 1, 2, 3])
    }

    @Test
    func givesNoInflatedDataForEmptyData() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(data: [])

        #expect(manager.countInflated == 0)
        #expect(manager.dataInflated.isEmpty)
    }

    @Test(
        arguments: [
            -5,
            -1,
            0
        ]
    )
    func treatsNegativeAndZeroNumberOfDuplicateGroupsAsNoGroups(numberOfDuplicateGroups: Int) {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(
            numberOfDuplicateGroups: numberOfDuplicateGroups
        )

        #expect(manager.numberOfDuplicateGroups == 0)
        #expect(manager.countInflated == 0)
        #expect(manager.dataInflated.isEmpty)
    }

    @Test
    func treatsNegativeNumberOfDuplicateGroupsSetLaterAsNoGroups() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager()

        manager.numberOfDuplicateGroups = -2

        #expect(manager.numberOfDuplicateGroups == 0)
        #expect(manager.countInflated == 0)
        #expect(manager.dataInflated.isEmpty)

        manager.numberOfDuplicateGroups = 2

        #expect(manager.countInflated == 6)
        #expect(manager.dataInflated == [1, 2, 3, 1, 2, 3])
    }

    // MARK: Tests - Selection
    @Test
    func startsInInitialGroupAtIndexOfInitialSelection() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(
            initialGroupIndex: 1,
            initialSelection: 2
        )

        #expect(manager.selectedIndexInflated == 4)
        #expect(manager.selectedIndex == 1)
        #expect(manager.selection == 2)
    }

    @Test
    func startsAtFirstElementOfInitialGroupWhenInitialSelectionIsMissing() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(
            initialGroupIndex: 2,
            initialSelection: 99
        )

        #expect(manager.selectedIndexInflated == 6)
        #expect(manager.selectedIndex == 0)
        #expect(manager.selection == 1)
    }

    @Test(
        arguments: [
            (
                initialGroupIndex: -5,
                expectedIndexInflated: 1
            ),
            (
                initialGroupIndex: -1,
                expectedIndexInflated: 1
            ),
            (
                initialGroupIndex: 2,
                expectedIndexInflated: 7
            ),
            (
                initialGroupIndex: 3,
                expectedIndexInflated: 7
            ),
            (
                initialGroupIndex: Int.max,
                expectedIndexInflated: 7
            )
        ]
    )
    func startsInNearestGroupWhenInitialGroupIndexIsOutOfBounds(
        initialGroupIndex: Int,
        expectedIndexInflated: Int
    ) {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(
            initialGroupIndex: initialGroupIndex,
            initialSelection: 2
        )

        #expect(manager.selectedIndexInflated == expectedIndexInflated)
        #expect(manager.selection == 2)
    }

    @Test(
        arguments: [
            -2,
            0
        ]
    )
    func startsInFirstGroupWhenThereAreNoGroups(numberOfDuplicateGroups: Int) {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(
            numberOfDuplicateGroups: numberOfDuplicateGroups,
            initialGroupIndex: 1,
            initialSelection: 2
        )

        #expect(manager.selectedIndexInflated == 1)
        #expect(manager.selection == 2)
    }

    @Test
    func givesZeroSelectedIndexForEmptyData() {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager(data: [])

        #expect(manager.selectedIndex == 0)
    }

    @Test(
        arguments: [
            (
                indexInflated: -4,
                expectedIndex: 2,
                expectedElement: 3
            ),
            (
                indexInflated: -1,
                expectedIndex: 2,
                expectedElement: 3
            ),
            (
                indexInflated: 0,
                expectedIndex: 0,
                expectedElement: 1
            ),
            (
                indexInflated: 3,
                expectedIndex: 0,
                expectedElement: 1
            ),
            (
                indexInflated: 7,
                expectedIndex: 1,
                expectedElement: 2
            ),
            (
                indexInflated: 100,
                expectedIndex: 1,
                expectedElement: 2
            )
        ]
    )
    func wrapsInflatedIndexIntoOriginalData(
        indexInflated: Int,
        expectedIndex: Int,
        expectedElement: Int
    ) {
        let manager: VCarouselInfiniteScrollDataSourceManager<Int> = Self.makeManager()

        manager.selectedIndexInflated = indexInflated

        #expect(manager.selectedIndex == expectedIndex)
        #expect(manager.selection == expectedElement)
        #expect(manager.element(atInflatedIndex: indexInflated) == expectedElement)
    }

    // MARK: Helpers
    private static func makeManager(
        data: [Int] = [1, 2, 3],
        numberOfDuplicateGroups: Int = 3,
        initialGroupIndex: Int = 1,
        initialSelection: Int = 1
    ) -> VCarouselInfiniteScrollDataSourceManager<Int> {
        .init(
            data: data,
            numberOfDuplicateGroups: numberOfDuplicateGroups,
            initialGroupIndex: initialGroupIndex,
            initialSelection: initialSelection
        )
    }
}

#endif
