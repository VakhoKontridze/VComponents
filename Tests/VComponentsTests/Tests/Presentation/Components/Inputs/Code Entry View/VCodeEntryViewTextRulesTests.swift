//
//  VCodeEntryViewTextRulesTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

nonisolated struct VCodeEntryViewTextRulesTests {
    // MARK: Tests - Text
    @Test(
        arguments: [
            (
                text: "12",
                expectedOutput: "12"
            ),
            (
                text: "1234",
                expectedOutput: "1234"
            ),
            (
                text: "123456",
                expectedOutput: "1234"
            ),
            (
                text: "",
                expectedOutput: ""
            )
        ]
    )
    func truncatesTextToLength(
        text: String,
        expectedOutput: String
    ) {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: text)

        #expect(rules.truncatedText == expectedOutput)
    }

    @Test
    func detectsFullText() {
        #expect(Self.makeRules(text: "1234").isFull)
        #expect(!Self.makeRules(text: "123").isFull)
        #expect(!Self.makeRules(text: "").isFull)
    }

    @Test(
        arguments: [
            -4,
            -1,
            0
        ]
    )
    func treatsNegativeAndZeroLengthAsNoCharacters(length: Int) {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: "1234", length: length)

        #expect(rules.length == 0)
        #expect(rules.truncatedText == "")
    }

    @Test
    func treatsEmptyTextAsFullForZeroLength() {
        #expect(Self.makeRules(text: "", length: 0).isFull)
        #expect(Self.makeRules(text: "", length: -3).isFull)
    }

    // MARK: Tests - Characters
    @Test
    func populatesOnlyIndicesBeforeTextEnd() {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: "12")

        #expect(rules.isPopulated(index: 0))
        #expect(rules.isPopulated(index: 1))
        #expect(!rules.isPopulated(index: 2))
        #expect(!rules.isPopulated(index: 3))
    }

    @Test
    func showsTypedCharacterThenPlaceholderThenNothing() {
        let withPlaceholder: VCodeEntryViewTextRules = Self.makeRules(text: "12", placeholder: "*")
        let withoutPlaceholder: VCodeEntryViewTextRules = Self.makeRules(text: "12")

        #expect(withPlaceholder.character(index: 0) == "1")
        #expect(withPlaceholder.character(index: 1) == "2")
        #expect(withPlaceholder.character(index: 2) == "*")
        #expect(withPlaceholder.character(index: 3) == "*")

        #expect(withoutPlaceholder.character(index: 2) == "")
        #expect(withoutPlaceholder.character(index: 3) == "")
    }

    // MARK: Tests - Editing
    @Test
    func editsTheCharacterAfterTheLastOneWhileTextIsNotFull() {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: "12")

        #expect(!rules.isEditingCurrentCharacter(index: 0))
        #expect(!rules.isEditingCurrentCharacter(index: 1))
        #expect(rules.isEditingCurrentCharacter(index: 2))
        #expect(!rules.isEditingCurrentCharacter(index: 3))
    }

    @Test
    func editsTheEmptyFirstCharacterForEmptyText() {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: "")

        #expect(rules.isEditingCurrentCharacter(index: 0))
        #expect(!rules.isEditingCurrentCharacter(index: 1))
    }

    @Test
    func editsTheLastCharacterOnceTextIsFull() {
        let rules: VCodeEntryViewTextRules = Self.makeRules(text: "1234")

        #expect(!rules.isEditingCurrentCharacter(index: 0))
        #expect(!rules.isEditingCurrentCharacter(index: 2))
        #expect(rules.isEditingCurrentCharacter(index: 3))
    }

    // MARK: Helpers
    private static func makeRules(
        text: String,
        length: Int = 4,
        placeholder: Character? = nil
    ) -> VCodeEntryViewTextRules {
        .init(
            text: text,
            length: length,
            placeholder: placeholder
        )
    }
}
