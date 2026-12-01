//
//  VRollingCounterFactory.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 25.08.23.
//

import Foundation
import OSLog
import VCore

struct VRollingCounterFactory {
    // MARK: Initializers
    private init() {}

    // MARK: Components
    static func components(
        value: Double,
        appearance: VRollingCounterAppearance
    ) -> [any VRollingCounterComponentProtocol]? {
        let numberFormatter: NumberFormatter = numberFormatter(appearance: appearance)

        guard
            let valueString: String = numberFormatter.string(fromDouble: value)
        else {
            Logger.default.critical("Failed to convert '\(String(describing: type(of: value)))' to 'String' in 'VRollingCounter'")
            return nil
        }

        var components: [any VRollingCounterComponentProtocol] = []
        var hasPassedDecimalSeparator: Bool = false

        for char in valueString {
            let charStr: String = .init(char)

            if charStr == appearance.groupingSeparator {
                components.append(
                    VRollingCounterGroupingSeparatorComponent(id: nil, value: charStr)
                )

            } else if charStr == appearance.decimalSeparator {
                guard !hasPassedDecimalSeparator else {
                    Logger.default.critical("Multiple decimal separators used in 'VRollingCounter'")
                    return nil
                }

                components.append(
                    VRollingCounterDecimalSeparatorComponent(id: nil, value: charStr)
                )
                hasPassedDecimalSeparator = true

            } else if
                char.isNumber,
                let digit: Int = .init(charStr)
            {
                if hasPassedDecimalSeparator {
                    components.append(
                        VRollingCounterFractionDigitComponent(id: nil, digit: digit)
                    )

                } else {
                    components.append(
                        VRollingCounterDigitComponent(id: nil, digit: digit)
                    )
                }

            } else {
                Logger.default.critical("Invalid 'Character' '\(char)' used in 'VRollingCounter'")
                return nil
            }
        }

        return components
    }

    static func components(
        oldValue: Double,
        oldComponents: [any VRollingCounterComponentProtocol],
        newValue: Double,
        appearance: VRollingCounterAppearance
    ) -> [any VRollingCounterComponentProtocol]? {
        let numberFormatter: NumberFormatter = numberFormatter(appearance: appearance)

        guard
            let oldString: String = numberFormatter.string(fromDouble: oldValue),
            let newString: String = numberFormatter.string(fromDouble: newValue)
        else {
            return []
        }

        let firstChangedIndex: Int = {
            if
                let firstChangedIndex: Int = zip(oldString, newString)
                    .enumerated()
                    .first(where: { (_, chars) in chars.0 != chars.1 })?
                    .offset
            {
                firstChangedIndex
            } else {
                min(oldString.count, newString.count)
            }
        }()

        var components: [any VRollingCounterComponentProtocol] = []
        var hasPassedDecimalSeparator: Bool = false

        for (i, char) in newString.enumerated() {
            let charStr: String = .init(char)

            if charStr == appearance.groupingSeparator {
                let isHighlighted: Bool = {
                    if !appearance.groupingSeparatorTextIsHighlightable {
                        false
                    } else if appearance.highlightsOnlyTheAffectedCharacters {
                        i+1 >= firstChangedIndex
                    } else {
                        true
                    }
                }()

                components.append(
                    VRollingCounterGroupingSeparatorComponent(
                        id: {
                            if isHighlighted {
                                nil
                            } else {
                                oldComponents[safe: i]?.id
                            }
                        }(),
                        value: charStr,
                        isHighlighted: isHighlighted
                    )
                )

            } else if charStr == appearance.decimalSeparator {
                guard !hasPassedDecimalSeparator else {
                    Logger.default.critical("Multiple decimal separators used in 'VRollingCounter'")
                    return nil
                }

                let isHighlighted: Bool = {
                    if !appearance.decimalSeparatorTextIsHighlightable {
                        false
                    } else if appearance.highlightsOnlyTheAffectedCharacters {
                        i+1 >= firstChangedIndex
                    } else {
                        true
                    }
                }()

                components.append(
                    VRollingCounterDecimalSeparatorComponent(
                        id: {
                            if isHighlighted {
                                nil
                            } else {
                                oldComponents[safe: i]?.id
                            }
                        }(),
                        value: charStr,
                        isHighlighted: isHighlighted
                    )
                )

                hasPassedDecimalSeparator = true

            } else if
                char.isNumber,
                let digit: Int = .init(charStr)
            {
                let isHighlighted: Bool = {
                    if appearance.highlightsOnlyTheAffectedCharacters {
                        i >= firstChangedIndex
                    } else {
                        true
                    }
                }()

                let id: String? = {
                    if isHighlighted {
                        nil
                    } else {
                        oldComponents[safe: i]?.id
                    }
                }()

                if hasPassedDecimalSeparator {
                    components.append(
                        VRollingCounterFractionDigitComponent(
                            id: id,
                            digit: digit,
                            isHighlighted: isHighlighted
                        )
                    )

                } else {
                    components.append(
                        VRollingCounterDigitComponent(
                            id: id,
                            digit: digit,
                            isHighlighted: isHighlighted
                        )
                    )
                }

            } else {
                Logger.default.critical("Invalid 'Character' '\(char)' used in 'VRollingCounter'")
                return nil
            }
        }

        return components
    }

    // MARK: Number Formatter
    private static func numberFormatter(
        appearance: VRollingCounterAppearance
    ) -> NumberFormatter {
        let formatter: NumberFormatter = .init()

        formatter.locale = Locale(identifier: "en") // Prevents issues when casting non-Arabic numbers to `Int`

        formatter.numberStyle = .decimal
        formatter.generatesDecimalNumbers = true

        formatter.minimumFractionDigits = appearance.hasFractionDigits ? appearance.minFractionDigits : 0
        formatter.maximumFractionDigits = appearance.hasFractionDigits ? appearance.maxFractionDigits : 0

        formatter.usesGroupingSeparator = appearance.hasGroupingSeparator
        formatter.groupingSeparator = appearance.hasGroupingSeparator ? appearance.groupingSeparator : nil

        formatter.decimalSeparator = appearance.hasFractionDigits ? appearance.decimalSeparator : nil

        return formatter
    }
}

nonisolated extension NumberFormatter {
    fileprivate func string(
        fromDouble double: Double
    ) -> String? {
        string(
            from: NSDecimalNumber(decimal: Decimal(double))
        )
    }
}
