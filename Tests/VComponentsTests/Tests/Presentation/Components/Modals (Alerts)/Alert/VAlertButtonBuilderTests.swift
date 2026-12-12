//
//  VAlertButtonBuilderTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if !(os(tvOS) || os(watchOS) || os(visionOS))

import Testing
@testable import VComponents

struct VAlertButtonBuilderTests {
    // MARK: Tests
    @Test
    func keepsOnlyLastCancelButton() {
        let output: [any VAlertButtonProtocol] = VAlertButtonBuilder.process([
            Self.button("first cancel", .cancel),
            Self.button("primary", .primary),
            Self.button("last cancel", .cancel)
        ])

        #expect(Self.titles(output) == ["primary", "last cancel"])
    }

    @Test
    func movesCancelButtonToEnd() {
        let output: [any VAlertButtonProtocol] = VAlertButtonBuilder.process([
            Self.button("cancel", .cancel),
            Self.button("primary", .primary),
            Self.button("destructive", .destructive)
        ])

        #expect(Self.titles(output) == ["primary", "destructive", "cancel"])
    }

    @Test
    func keepsOrderOfOtherButtons() {
        let output: [any VAlertButtonProtocol] = VAlertButtonBuilder.process([
            Self.button("destructive", .destructive),
            Self.button("primary", .primary),
            Self.button("secondary", .secondary)
        ])

        #expect(Self.titles(output) == ["destructive", "primary", "secondary"])
    }

    @Test
    func addsSecondaryButtonWhenThereAreNoButtons() throws {
        let output: [any VAlertButtonProtocol] = VAlertButtonBuilder.process([])

        let button: VAlertButton = try #require(output.first as? VAlertButton)

        #expect(output.count == 1)
        #expect(button.role == .secondary)
    }

    // MARK: Helpers
    private static func titles(_ buttons: [any VAlertButtonProtocol]) -> [String?] {
        buttons.map { ($0 as? VAlertButton)?.title }
    }

    // MARK: Fixtures
    private static func button(
        _ title: String,
        _ role: VAlertButton.Role
    ) -> VAlertButton {
        VAlertButton(
            action: nil,
            title: title,
            role: role
        )
    }
}

#endif
