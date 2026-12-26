//
//  GenericStateEnabledFocusedDisabledEmptyFilledTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

nonisolated struct GenericStateEnabledFocusedDisabledEmptyFilledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: true,
                isFocused: false,
                isFilled: false,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.enabledEmpty
            ),
            (
                isEnabled: true,
                isFocused: false,
                isFilled: true,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.enabledFilled
            ),
            (
                isEnabled: true,
                isFocused: true,
                isFilled: false,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.focusedEmpty
            ),
            (
                isEnabled: true,
                isFocused: true,
                isFilled: true,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.focusedFilled
            ),
            (
                isEnabled: false,
                isFocused: false,
                isFilled: false,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.disabled
            ),
            (
                isEnabled: false,
                isFocused: false,
                isFilled: true,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.disabled
            ),
            (
                isEnabled: false,
                isFocused: true,
                isFilled: false,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.disabled
            ),
            (
                isEnabled: false,
                isFocused: true,
                isFilled: true,
                expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled.disabled
            )
        ]
    )
    func derivesStateFromFlagsWithDisabledWinning(
        isEnabled: Bool,
        isFocused: Bool,
        isFilled: Bool,
        expectedState: GenericState_EnabledFocusedDisabled_EmptyFilled
    ) {
        let state: GenericState_EnabledFocusedDisabled_EmptyFilled = .init(
            isEnabled: isEnabled,
            isFocused: isFocused,
            isFilled: isFilled
        )

        #expect(state == expectedState)
    }
}
