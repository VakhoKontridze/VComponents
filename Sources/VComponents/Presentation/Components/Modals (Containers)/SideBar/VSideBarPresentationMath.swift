//
//  VSideBarPresentationMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import OSLog
import SwiftUI

nonisolated struct VSideBarPresentationMath {
    // MARK: Properties
    let presentationEdge: Edge
    let layoutDirection: LayoutDirection

    // MARK: Swipe
    func isDraggedInCorrectDirection(translation: CGSize) -> Bool {
        switch presentationEdge {
        case .leading:
            switch layoutDirection {
            case .leftToRight:
                return translation.width <= 0

            case .rightToLeft:
                return translation.width >= 0

            @unknown default:
                Logger.default.fault(
                    "Unhandled 'LayoutDirection' '\(String(describing: layoutDirection))' in 'VSideBar'"
                )
                return false
            }

        case .trailing:
            switch layoutDirection {
            case .leftToRight:
                return translation.width >= 0

            case .rightToLeft:
                return translation.width <= 0

            @unknown default:
                Logger.default.fault(
                    "Unhandled 'LayoutDirection' '\(String(describing: layoutDirection))' in 'VSideBar'"
                )
                return false
            }

        case .top:
            return translation.height <= 0

        case .bottom:
            return translation.height >= 0
        }
    }

    func didExceedSwipeDismissDistance(
        translation: CGSize,
        horizontalDistance: CGFloat,
        verticalDistance: CGFloat
    ) -> Bool {
        switch presentationEdge {
        case .leading: abs(translation.width) >= horizontalDistance
        case .trailing: abs(translation.width) >= horizontalDistance
        case .top: abs(translation.height) >= verticalDistance
        case .bottom: abs(translation.height) >= verticalDistance
        }
    }

    // MARK: Offset
    func initialOffset(
        width: CGFloat,
        height: CGFloat,
        safeAreaInsets: EdgeInsets
    ) -> CGSize {
        let x: CGFloat = {
            switch presentationEdge {
            case .leading: -(width + safeAreaInsets.leading)
            case .trailing: width + safeAreaInsets.trailing
            case .top: 0
            case .bottom: 0
            }
        }()

        let y: CGFloat = {
            switch presentationEdge {
            case .leading: 0
            case .trailing: 0
            case .top: -(height + safeAreaInsets.top)
            case .bottom: height + safeAreaInsets.bottom
            }
        }()

        return CGSize(
            width: x,
            height: y
        )
    }
}
