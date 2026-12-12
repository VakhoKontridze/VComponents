//
//  VCodeEntryViewTextRules.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import VCore

nonisolated struct VCodeEntryViewTextRules {
    // MARK: Properties
    let text: String
    let length: Int
    let placeholder: Character?

    // MARK: Properties - Text
    var truncatedText: String {
        String(text.prefix(length))
    }

    var isFull: Bool {
        text.count == length
    }

    // MARK: Initializers
    init(
        text: String,
        length: Int,
        placeholder: Character?
    ) {
        self.text = text
        self.length = max(0, length) // Negative length acts as `0`
        self.placeholder = placeholder
    }

    // MARK: Characters
    func isPopulated(index: Int) -> Bool {
        index < text.count
    }

    func character(index: Int) -> String {
        if isPopulated(index: index) {
            String(text[index]) // Unsafe (checked above)
        } else if let placeholder {
            String(placeholder)
        } else {
            ""
        }
    }

    func isEditingCurrentCharacter(index: Int) -> Bool {
        index == text.count || (index + 1 == text.count && isFull)
    }
}
