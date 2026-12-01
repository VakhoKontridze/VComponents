//
//  TextConfiguration.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 22/3/26.
//

public import SwiftUI
public import VCore

/// Model that describes text configuration.
///
/// `fontWeight`, `italic`, `bold`, `monospaced`, `monospacedDigit`, and `fontDesign` are omitted.
/// Instead, configure them via `font`.
@MemberwiseInitializable(comment: "/// Initializes `TextConfiguration`.")
public struct TextConfiguration {
    // MARK: Properties - Line Type
    /// Line type.
    public var lineType: TextLineType?

    // MARK: Properties - Color
    /// Color.
    public var color: Color?

    // MARK: Properties - Font
    /// Font.
    public var font: Font?

    /// Text case.
    public var textCase: Text.Case?

    /// Dynamic type size type.
    public var dynamicTypeSizeType: DynamicTypeSizeType?

    // MARK: Properties - Layout
    /// Line spacing.
    public var lineSpacing: CGFloat?

    /// Truncation mode.
    public var truncationMode: Text.TruncationMode?

    /// Minimum scale factor.
    public var minimumScaleFactor: CGFloat?

    /// Allows tightening.
    public var allowsTightening: Bool?

    /// Kerning.
    public var kerning: CGFloat?

    /// Tracking.
    public var tracking: CGFloat?

    /// Baseline offset.
    public var baselineOffset: CGFloat?

    // MARK: Properties - Misc
    /// Strike-through.
    public var strikeThrough: StrikeThrough?

    /// Underline.
    public var underline: Underline?

    // MARK: Types
    /// Model that describes strike-through.
    @MemberwiseInitializable(
        parameterDefaultValues: ["pattern": .value(Text.LineStyle.Pattern.solid)],
        comment: "/// Initializes `StrikeThrough`."
    )
    nonisolated public struct StrikeThrough {
        /// Pattern.
        public var pattern: Text.LineStyle.Pattern

        /// Color.
        public var color: Color?
    }

    /// Model that describes underline.
    public typealias Underline = StrikeThrough
}

extension View {
    /// Applies `TextConfiguration`.
    ///
    ///     let configuration: TextConfiguration = ...
    ///
    ///     var body: some View {
    ///         Text(...)
    ///             .textConfiguration(configuration)
    ///     }
    ///
    public func textConfiguration(
        _ configuration: TextConfiguration
    ) -> some View {
        self
            .lineLimit(type: (configuration.lineType ?? .singleLine).textLineLimitType)
            .multilineTextAlignment((configuration.lineType ?? .singleLine).textAlignment ?? .leading)

            .applyIfLet(configuration.color) { $0.foregroundStyle($1) }

            .font(configuration.font)
            .textCase(configuration.textCase)
            .applyIfLet(configuration.dynamicTypeSizeType) { $0.dynamicTypeSize(type: $1) }

            .lineSpacing(configuration.lineSpacing ?? 0)
            .truncationMode(configuration.truncationMode ?? .tail)
            .minimumScaleFactor(configuration.minimumScaleFactor ?? 1)
            .allowsTightening(configuration.allowsTightening ?? false)
            .kerning(configuration.kerning ?? 0)
            .tracking(configuration.tracking ?? 0)
            .baselineOffset(configuration.baselineOffset ?? 0)

            .applyIfLet(configuration.strikeThrough) { $0.strikethrough(pattern: $1.pattern, color: $1.color) }

            .applyIfLet(configuration.underline) { $0.underline(pattern: $1.pattern, color: $1.color) }
    }
}
