//
//  Avatar.swift
//  DesignKit
//
//  Round avatar: a photo when there is one, otherwise the name's initials on a tint.
//  From Dalada's PersonAvatar (friends, profiles, trip owners).
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Round person avatar.
///
/// ```swift
/// Avatar(name: "Ayan Seitkali")                 // "AS" on a 15 % accent tint
/// Avatar(name: profile.displayName ?? profile.username, size: 64)
/// Avatar(name: "Ayan", image: Image(uiImage: photo))
/// Avatar(name: friend.name, status: friend.isOnline ? .online : nil)   // a dot on its edge
/// ```
///
/// Initials are the first letters of the first two words, upper-cased; an empty name shows "?".
/// The circle keeps its size at every text size, and so do its letters (9.26.1); two wide ones in a
/// small circle are drawn smaller, never "…".
/// The avatar is decorative for VoiceOver: the row next to it carries the name. A status
/// (8.27.0) is a dot on its lower trailing edge, and VoiceOver reads it ("Online").
public struct Avatar: View {
    let name: String?
    let image: Image?
    let size: CGFloat
    let tint: Color
    let status: AvatarStatus?

    public init(
        name: String?,
        image: Image? = nil,
        size: CGFloat = AppIconSize.xxl,
        tint: Color = AppColors.accent,
        status: AvatarStatus? = nil
    ) {
        self.name = name
        self.image = image
        self.size = size
        self.tint = tint
        self.status = status
    }

    public var body: some View {
        Group {
            if let image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(AppColors.pale(tint))
                    .overlay {
                        Text(verbatim: Self.initials(from: name))
                            .font(size > 48 ? AppTypography.h3 : AppTypography.bodyEmphasis)
                            .foregroundStyle(tint)
                            .fittedInAvatar(width: size * AvatarMetrics.lettersWidth)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
        .avatarStatus(status)
    }

    /// "Ayan Seitkali" → "AS", "ayan" → "A", nil / "" → "?".
    public static func initials(from name: String?) -> String {
        let words = (name ?? "").split(separator: " ").prefix(2)
        let letters = words.compactMap(\.first).map(String.init).joined().uppercased()
        return letters.isEmpty ? "?" : letters
    }
}

extension View {
    /// An avatar's letters, or a group's "+N" (9.26.1), in the `width` the circle has for them: it does
    /// not grow with the text size, so they do not either, and what is wider is drawn smaller.
    func fittedInAvatar(width: CGFloat) -> some View {
        lineLimit(1)
            .minimumScaleFactor(AvatarMetrics.smallestLetters)
            .frame(width: width)
            .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

enum AvatarMetrics {
    /// The letters' room, a share of the circle: its width at the height of a capital's corners.
    static let lettersWidth: CGFloat = 0.84
    static let smallestLetters: CGFloat = 0.3
    /// How much of a group's avatar the one before it covers, a share of the circle.
    static let overlap: CGFloat = 1 / 3
    /// The air on each side of a group's "+N", a share of the circle.
    static let countInset: CGFloat = 0.04
    /// How much wider the "+N" gets with each digit after the second, a share of the circle.
    static let countDigit: CGFloat = 0.18
}

// MARK: - Skeleton

/// Placeholder of an `Avatar`: a circle of its size.
public struct AvatarSkeleton: View {
    let size: CGFloat

    public init(size: CGFloat = AppIconSize.xxl) {
        self.size = size
    }

    public var body: some View {
        Skeleton.circle(size)
            .skeletonLoadingLabel()
    }
}
