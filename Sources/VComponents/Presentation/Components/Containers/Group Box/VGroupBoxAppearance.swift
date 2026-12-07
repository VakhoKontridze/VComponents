//
//  VGroupBoxAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12/22/20.
//

public import SwiftUI
public import VCore

/// Model that describes appearance.
public struct VGroupBoxAppearance {
    // MARK: Properties - Corners
    /// Corner radii.
    public var cornerRadii: RectangleCornerRadii = {
#if os(iOS)
        RectangleCornerRadii(15)
#elseif os(macOS)
        RectangleCornerRadii(7.5)
#elseif os(tvOS)
        RectangleCornerRadii(20)
#elseif os(watchOS)
        RectangleCornerRadii(10)
#elseif os(visionOS)
        RectangleCornerRadii(15)
#else
        fatalError()
#endif
    }()

    /// Indicates if horizontal corners should switch to support RTL languages.
    public var reversesHorizontalCornersForRTLLanguages: Bool = true

    // MARK: Properties - Background
    /// Background surface style.
    ///
    /// To draw background with Liquid Glass, call `applyGlassBackgroundStyle()`.
    public var backgroundSurfaceStyle: SurfaceStyle = {
#if os(iOS)
        .color(Color(uiColor: .secondarySystemBackground))
#elseif os(macOS)
        .color(.dynamic(Color.black.opacity(0.03), Color.black.opacity(0.15)))
#elseif os(tvOS)
        .color(.dynamic(Color.black.opacity(0.05), Color.white.opacity(0.1)))
#elseif os(watchOS)
        .color(Color.white.opacity(0.1))
#elseif os(visionOS)
        .color(Color.white.opacity(0.2))
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Border
    /// Border width.
    ///
    /// To hide border, set to `0`.
    public var borderWidth: PointPixelMeasurement = {
#if os(iOS)
        .points(0)
#elseif os(macOS)
        .pixels(1)
#elseif os(tvOS)
        .points(0)
#elseif os(watchOS)
        .points(0)
#elseif os(visionOS)
        .points(0)
#else
        fatalError()
#endif
    }()

    /// Border color.
    public var borderColor: Color = {
#if os(iOS)
        .clear
#elseif os(macOS)
        .dynamic(Color(200, 200, 200), Color(100, 100, 100))
#elseif os(tvOS)
        .clear
#elseif os(watchOS)
        .clear
#elseif os(visionOS)
        .clear
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Content
    /// Content margins.
    public var contentMargins: EdgeInsets = {
#if os(iOS)
        EdgeInsets(15)
#elseif os(macOS)
        EdgeInsets(7.5)
#elseif os(tvOS)
        EdgeInsets(20)
#elseif os(watchOS)
        EdgeInsets(10)
#elseif os(visionOS)
        EdgeInsets(15)
#else
        fatalError()
#endif
    }()

    // MARK: Initializers
    /// Initializes appearance with default values.
    public init() {}

    /// Initializes appearance from the given base instance and applies the given configuration.
    public init(
        _ base: Self = .init(),
        _ configure: (inout Self) -> Void
    ) {
        self = base
        configure(&self)
    }
}

extension VGroupBoxAppearance {
    /// Applies `UIColor.systemBackground`, to be used on `UIColor.secondarySystemBackground`.
    @available(macOS, unavailable)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    @available(visionOS, unavailable)
    public mutating func applySystemBackgroundStyle() {
#if os(iOS)
        backgroundSurfaceStyle = .color(Color(uiColor: .systemBackground))
#endif
    }

    /// Draws background with untinted Liquid Glass.
    @available(anyAppleOS 26.0, *)
    @available(visionOS, unavailable)
    public mutating func applyGlassBackgroundStyle() {
        backgroundSurfaceStyle = .glass(.regular) // Untinted, as opaque background color would turn glass into a solid slab
    }
}
