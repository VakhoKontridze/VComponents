//
//  VRollingCounterFactoryTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

struct VRollingCounterFactoryTests {
    // MARK: Tests - Components
    @Test
    func buildsDigitsSeparatorsAndFractionDigitsInOrder() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 1_234.5,
                appearance: VRollingCounterAppearance()
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 1",
                "grouping ,",
                "digit 2",
                "digit 3",
                "digit 4",
                "decimal .",
                "fraction 5",
                "fraction 0"
            ]
        )
    }

    @Test
    func omitsFractionPartWhenFractionDigitsAreOff() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 1_234,
                appearance: VRollingCounterAppearance { $0.hasFractionDigits = false }
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 1",
                "grouping ,",
                "digit 2",
                "digit 3",
                "digit 4"
            ]
        )
    }

    @Test
    func omitsGroupingSeparatorWhenItIsOff() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 1_234.5,
                appearance: VRollingCounterAppearance { $0.hasGroupingSeparator = false }
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 1",
                "digit 2",
                "digit 3",
                "digit 4",
                "decimal .",
                "fraction 5",
                "fraction 0"
            ]
        )
    }

    @Test
    func usesCustomSeparators() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 1_234.5,
                appearance: VRollingCounterAppearance {
                    $0.groupingSeparator = " "
                    $0.decimalSeparator = ","
                }
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 1",
                "grouping  ",
                "digit 2",
                "digit 3",
                "digit 4",
                "decimal ,",
                "fraction 5",
                "fraction 0"
            ]
        )
    }

    @Test
    func honorsFractionDigitCounts() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 7.25,
                appearance: VRollingCounterAppearance {
                    $0.minFractionDigits = 3
                    $0.maxFractionDigits = 3
                }
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 7",
                "decimal .",
                "fraction 2",
                "fraction 5",
                "fraction 0"
            ]
        )
    }

    @Test
    func buildsMinusSignBeforeDigitsOfNegativeValue() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: -1_234.5,
                appearance: VRollingCounterAppearance()
            )
        )

        #expect(
            Self.descriptions(output) == [
                "sign -",
                "digit 1",
                "grouping ,",
                "digit 2",
                "digit 3",
                "digit 4",
                "decimal .",
                "fraction 5",
                "fraction 0"
            ]
        )
    }

    @Test
    func buildsMinusSignForNegativeValueWithoutFractionDigits() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: -7,
                appearance: VRollingCounterAppearance { $0.hasFractionDigits = false }
            )
        )

        #expect(Self.descriptions(output) == ["sign -", "digit 7"])
    }

    @Test
    func startsWithNoHighlightedComponents() throws {
        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                value: 1_234.5,
                appearance: VRollingCounterAppearance()
            )
        )

        #expect(output.allSatisfy { !$0.isHighlighted })
    }

    @Test(
        arguments: [
            Double.nan,
            Double.infinity,
            -Double.infinity
        ]
    )
    func givesNoComponentsForNonFiniteValue(value: Double) {
        let appearance: VRollingCounterAppearance = .init()

        #expect(VRollingCounterFactory.components(value: value, appearance: appearance) == nil)
    }

    // MARK: Tests - Components - Changes
    @Test
    func highlightsDigitsFromFirstChangedCharacter() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 1_234.5,
                oldComponents: oldComponents,
                newValue: 1_235.5,
                appearance: appearance
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 1",
                "grouping ,",
                "digit 2",
                "digit 3",
                "digit 5",
                "decimal .",
                "fraction 5",
                "fraction 0"
            ]
        )

        #expect(output.map { $0.isHighlighted } == [false, false, false, false, true, false, true, true])
    }

    @Test
    func reusesIdsOfUnchangedCharactersOnly() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 1_234.5,
                oldComponents: oldComponents,
                newValue: 1_235.5,
                appearance: appearance
            )
        )

        let reusesIDs: [Bool] = zip(output, oldComponents).map { $0.id == $1.id }

        #expect(reusesIDs == [true, true, true, true, false, true, false, false])
    }

    @Test
    func keepsMinusSignAndHighlightsOnlyChangedDigitsBetweenNegativeValues() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: -1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: -1_234.5,
                oldComponents: oldComponents,
                newValue: -1_235.5,
                appearance: appearance
            )
        )

        let reusesIDs: [Bool] = zip(output, oldComponents).map { $0.id == $1.id }

        #expect(
            Self.descriptions(output) == [
                "sign -",
                "digit 1",
                "grouping ,",
                "digit 2",
                "digit 3",
                "digit 5",
                "decimal .",
                "fraction 5",
                "fraction 0"
            ]
        )

        #expect(output.map { $0.isHighlighted } == [false, false, false, false, false, true, false, true, true])
        #expect(reusesIDs == [true, true, true, true, true, false, true, false, false])
    }

    @Test
    func highlightsEveryDigitWhenValueBecomesNegative() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 5,
                oldComponents: oldComponents,
                newValue: -5,
                appearance: appearance
            )
        )

        #expect(
            Self.descriptions(output) == [
                "sign -",
                "digit 5",
                "decimal .",
                "fraction 0",
                "fraction 0"
            ]
        )

        #expect(output.map { $0.isHighlighted } == [true, true, false, true, true])
        #expect(Set(output.map { $0.id }).count == output.count)
    }

    @Test
    func highlightsEveryDigitWhenValueBecomesPositive() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: -5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: -5,
                oldComponents: oldComponents,
                newValue: 5,
                appearance: appearance
            )
        )

        #expect(
            Self.descriptions(output) == [
                "digit 5",
                "decimal .",
                "fraction 0",
                "fraction 0"
            ]
        )

        #expect(output.map { $0.isHighlighted } == [true, false, true, true])
        #expect(Set(output.map { $0.id }).count == output.count)
    }

    @Test
    func highlightsNothingWhenValueIsUnchanged() throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 1_234.5,
                oldComponents: oldComponents,
                newValue: 1_234.5,
                appearance: appearance
            )
        )

        #expect(output.allSatisfy { !$0.isHighlighted })
        #expect(output.map { $0.id } == oldComponents.map { $0.id })
    }

    @Test
    func highlightsEveryDigitWhenNotLimitedToAffectedCharacters() throws {
        let appearance: VRollingCounterAppearance = .init {
            $0.highlightsOnlyTheAffectedCharacters = false
        }

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 1_234.5,
                oldComponents: oldComponents,
                newValue: 1_235.5,
                appearance: appearance
            )
        )

        #expect(output.map { $0.isHighlighted } == [true, false, true, true, true, false, true, true])
    }

    @Test
    func highlightsSeparatorsOnlyWhenTheyAreHighlightable() throws {
        let oldValue: Double = 1_234.5
        let newValue: Double = 1_334.5

        let notHighlightableAppearance: VRollingCounterAppearance = .init()

        let highlightableAppearance: VRollingCounterAppearance = .init {
            $0.groupingSeparatorTextIsHighlightable = true
            $0.decimalSeparatorTextIsHighlightable = true
        }

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: oldValue, appearance: notHighlightableAppearance)
        )

        let notHighlightableOutput: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: oldValue,
                oldComponents: oldComponents,
                newValue: newValue,
                appearance: notHighlightableAppearance
            )
        )

        let highlightableOutput: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: oldValue,
                oldComponents: oldComponents,
                newValue: newValue,
                appearance: highlightableAppearance
            )
        )

        #expect(notHighlightableOutput.map { $0.isHighlighted } == [false, false, true, true, true, false, true, true])
        #expect(highlightableOutput.map { $0.isHighlighted } == [false, true, true, true, true, true, true, true])
    }

    @Test
    func highlightsSeparatorRightBeforeFirstChangedCharacterButNotEarlierOnes() throws {
        let appearance: VRollingCounterAppearance = .init {
            $0.groupingSeparatorTextIsHighlightable = true
            $0.decimalSeparatorTextIsHighlightable = true
        }

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(
                oldValue: 1_234.5,
                oldComponents: oldComponents,
                newValue: 1_234.6,
                appearance: appearance
            )
        )

        #expect(output.map { $0.isHighlighted } == [false, false, false, false, false, true, true, true])
    }

    @Test(
        arguments: [
            Double.nan,
            Double.infinity,
            -Double.infinity
        ]
    )
    func givesNoComponentsWhenNewValueIsNonFinite(newValue: Double) throws {
        let appearance: VRollingCounterAppearance = .init()

        let oldComponents: [any VRollingCounterComponentProtocol] = try #require(
            VRollingCounterFactory.components(value: 1_234.5, appearance: appearance)
        )

        let output: [any VRollingCounterComponentProtocol]? = VRollingCounterFactory.components(
            oldValue: 1_234.5,
            oldComponents: oldComponents,
            newValue: newValue,
            appearance: appearance
        )

        #expect(output == nil)
    }

    @Test(
        arguments: [
            Double.nan,
            Double.infinity,
            -Double.infinity
        ]
    )
    func givesNoComponentsWhenOldValueIsNonFinite(oldValue: Double) {
        let output: [any VRollingCounterComponentProtocol]? = VRollingCounterFactory.components(
            oldValue: oldValue,
            oldComponents: [],
            newValue: 1_234.5,
            appearance: VRollingCounterAppearance()
        )

        #expect(output == nil)
    }

    // MARK: Helpers
    private static func descriptions(_ components: [any VRollingCounterComponentProtocol]) -> [String] {
        components.map { component in
            let kind: String = {
                switch component {
                case is VRollingCounterSignComponent: "sign"
                case is VRollingCounterDigitComponent: "digit"
                case is VRollingCounterFractionDigitComponent: "fraction"
                case is VRollingCounterGroupingSeparatorComponent: "grouping"
                case is VRollingCounterDecimalSeparatorComponent: "decimal"
                default: "unknown"
                }
            }()

            return "\(kind) \(component.stringRepresentation)"
        }
    }
}
