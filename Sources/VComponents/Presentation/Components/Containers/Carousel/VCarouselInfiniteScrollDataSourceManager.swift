//
//  VCarouselInfiniteScrollDataSourceManager.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 26.07.24.
//

public import Foundation
import OSLog
import VCore

/// Object that inflates data source to create an illusion of infinite scroll when using `VCarousel`.
///
/// If `data` is represented as `[1, 2, 3]` and `numberOfDuplicateGroups` equals `3`,
/// `dataInflated` will be `[1, 2, 3, 1, 2, 3, 1, 2, 3]`.
///
/// If, with the same data, `initialSelection` is `2`, and `initialGroupIndex` equals `1`,
/// `selectedIndexInflated` will be calculated from the group at index `1`, plus the index of `2` in original `data`, which is `1`.
/// As a result, `selectedIndexInflated` will be `4`, which is in the middle of the `dataInflated`.
///
/// `selection` and `element(atInflatedIndex:)` require `data` to be non-empty.
///
///     nonisolated private enum RGBColor: Int, Hashable, Identifiable, CaseIterable {
///         case red, green, blue
///
///         var id: Int { rawValue }
///
///         var color: Color {
///             switch self {
///             case .red: Color.red
///             case .green: Color.green
///             case .blue: Color.blue
///             }
///         }
///     }
///
///     @State private var dataSourceManager: VCarouselInfiniteScrollDataSourceManager = .init(
///         data: RGBColor.allCases,
///         numberOfDuplicateGroups: 9,
///         initialGroupIndex: 4,
///         initialSelection: RGBColor.red
///     )
///
///     var body: some View {
///         VStack(spacing: 15) {
///             VCarousel(
///                 selection: $dataSourceManager.selectedIndexInflated,
///                 data: 0..<dataSourceManager.countInflated,
///                 id: \.self
///             ) {
///                 dataSourceManager.element(atInflatedIndex: $0)
///                     .color
///                     .clipShape(.rect(cornerRadius: 15))
///             }
///             .frame(height: 200)
///
///             VCompactPageIndicator(
///                 current: dataSourceManager.selectedIndexInflated,
///                 total: dataSourceManager.countInflated
///             )
///         }
///     }
///
@available(tvOS, unavailable)
@Observable
public final class VCarouselInfiniteScrollDataSourceManager<Element> where Element: Hashable {
    // MARK: Properties - Parameters
    /// Original data.
    public var data: [Element]

    /// Inflated data.
    public var dataInflated: [Element] {
        Array(repeating: data, count: numberOfDuplicateGroups)
            .flatMap { $0 }
    }

    /// Number of duplicate groups.
    ///
    /// Negative value is treated as `0`.
    public var numberOfDuplicateGroups: Int {
        get { _numberOfDuplicateGroups }
        set { _numberOfDuplicateGroups = Self.nonNegativeNumberOfDuplicateGroups(newValue) }
    }
    private var _numberOfDuplicateGroups: Int

    // MARK: Properties - Count
    /// Count of original data.
    public var count: Int { data.count }

    /// Count of inflated data.
    public var countInflated: Int {
        Self.countInflated(count: count, numberOfDuplicateGroups: numberOfDuplicateGroups)
    }

    // MARK: Properties - Selected Index
    /// Index of selected element in original data.
    public var selectedIndex: Int {
        Self.index(count: count, indexInflated: selectedIndexInflated)
    }

    /// Index of selected element in inflated data.
    public var selectedIndexInflated: Int

    // MARK: Properties - Selection
    /// Selected element.
    public var selection: Element {
        element(atInflatedIndex: selectedIndexInflated)
    }

    // MARK: Initializers
    /// Initializes `VCarouselInfiniteScrollDataSourceManager` with data and inflation parameters.
    ///
    /// Negative `initialGroupIndex` is treated as `0`, and one past the last group as the last.
    public init(
        data: [Element],
        numberOfDuplicateGroups: Int,
        initialGroupIndex: Int,
        initialSelection: Element
    ) {
        self.data = data

        let numberOfDuplicateGroups: Int = Self.nonNegativeNumberOfDuplicateGroups(numberOfDuplicateGroups)
        self._numberOfDuplicateGroups = numberOfDuplicateGroups

        self.selectedIndexInflated = Self.indexInflated(
            count: data.count,
            groupIndex: initialGroupIndex.clamped(to: 0...max(0, numberOfDuplicateGroups-1)), // Keeps the start on an item
            index: {
                guard let index: Int = data.firstIndex(of: initialSelection) else {
                    Logger.default.error("Initial selection isn't contained in data in 'VCarouselInfiniteScrollDataSourceManager'")
                    return 0
                }

                return index
            }()
        )
    }

    // MARK: Accessors
    /// Retrieves element at an inflated index.
    public func element(atInflatedIndex indexInflated: Int) -> Element {
        guard !data.isEmpty else {
            Logger.default.critical("Element retrieved from empty data in 'VCarouselInfiniteScrollDataSourceManager'")
            fatalError()
        }

        return data[Self.index(count: count, indexInflated: indexInflated)] // Unsafe (checked above)
    }

    // MARK: Helpers
    private static func nonNegativeNumberOfDuplicateGroups(_ numberOfDuplicateGroups: Int) -> Int {
        max(0, numberOfDuplicateGroups)
    }

    private static func countInflated(count: Int, numberOfDuplicateGroups: Int) -> Int {
        count * numberOfDuplicateGroups
    }

    private static func index(count: Int, indexInflated: Int) -> Int {
        guard count > 0 else { return 0 }

        let index: Int = (indexInflated % count + count) % count // Unsafe (checked above), wraps a negative index too

        return index
    }

    private static func indexInflated(
        count: Int,
        groupIndex: Int,
        index: Int
    ) -> Int {
        groupIndex * count + index
    }
}
