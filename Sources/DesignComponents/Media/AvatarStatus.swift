//
//  AvatarStatus.swift
//  DesignKit
//
//  A dot on the edge of a round avatar for whether the person is there (8.27.0): online, away,
//  busy, offline, or a colour and a word of the app's own ("Playing"). `Avatar(status:)` draws
//  it; `.avatarStatus(_:)` puts it on an app's own round picture.
//

import SwiftUI
import DesignTokens

/// Whether a person is there, as a dot on their avatar and a word for VoiceOver.
///
/// ```swift
/// Avatar(name: friend.name, status: friend.isOnline ? .online : nil)
/// RemotePhoto(friend.avatarURL).frame(width: 40, height: 40).clipShape(Circle())
///     .avatarStatus(AvatarStatus(color: PlatinaColors.playing, label: "Playing"))
/// ```
///
/// No status draws no dot: an app that only knows "online" shows `.online` and nothing
/// otherwise, the way messengers do.
public struct AvatarStatus: Hashable, Sendable {
    /// The dot's colour.
    public let color: Color
    /// What VoiceOver reads with the avatar: "Online".
    public let label: String

    public init(color: Color, label: String) {
        self.color = color
        self.label = label
    }

    /// There now: the positive colour.
    public static var online: AvatarStatus {
        AvatarStatus(color: AppColors.Status.positive,
                     label: String(localized: "avatar.status.online", defaultValue: "Online"))
    }

    /// Signed in but not at the device: the warning colour.
    public static var away: AvatarStatus {
        AvatarStatus(color: AppColors.Status.warning,
                     label: String(localized: "avatar.status.away", defaultValue: "Away"))
    }

    /// Asked not to be disturbed: the negative colour.
    public static var busy: AvatarStatus {
        AvatarStatus(color: AppColors.Status.negative,
                     label: String(localized: "avatar.status.busy", defaultValue: "Do not disturb"))
    }

    /// Not there: grey, for a list where everyone has a dot.
    public static var offline: AvatarStatus {
        AvatarStatus(color: AppColors.Text.tertiary,
                     label: String(localized: "avatar.status.offline", defaultValue: "Offline"))
    }
}

public extension View {
    /// A status dot on the lower trailing edge of this round avatar, ringed in the surface's
    /// colour so it cuts into the picture; nil draws nothing. VoiceOver reads the status with
    /// the avatar ("Online"), or with its own label when it has one.
    func avatarStatus(_ status: AvatarStatus?) -> some View {
        modifier(AvatarStatusModifier(status: status))
    }
}

struct AvatarStatusModifier: ViewModifier {
    let status: AvatarStatus?

    func body(content: Content) -> some View {
        if let status {
            content
                .overlay {
                    GeometryReader { proxy in
                        let side = min(proxy.size.width, proxy.size.height)
                        // Its centre on the circle, 45° below the trailing side.
                        let inset = side * AvatarStatusMetrics.edgeInset
                        ZStack(alignment: .bottomTrailing) {
                            Color.clear
                            AvatarStatusDot(color: status.color, side: side)
                                .alignmentGuide(.trailing) { $0[HorizontalAlignment.center] + inset }
                                .alignmentGuide(.bottom) { $0[VerticalAlignment.center] + inset }
                        }
                        .frame(width: proxy.size.width, height: proxy.size.height)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(status.label)
        } else {
            content
        }
    }
}

/// The dot: the status colour in a ring of the surface it stands on.
struct AvatarStatusDot: View {
    let color: Color
    /// The avatar's diameter.
    let side: CGFloat

    var body: some View {
        let dot = AvatarStatusMetrics.dot(for: side)
        let ring = AvatarStatusMetrics.ring(for: side)
        Circle()
            .fill(color)
            .frame(width: dot, height: dot)
            .padding(ring)
            .background(Circle().fill(.surfaceBackground))
            .accessibilityHidden(true)
    }
}

enum AvatarStatusMetrics {
    /// From the corner of the avatar's square to a point on its circle at 45°: (1 − 1/√2) / 2.
    static let edgeInset: CGFloat = (1 - 1 / 2.squareRoot()) / 2

    /// A quarter of the avatar, 8 to 16 pt: 10 pt on a 40 pt avatar.
    static func dot(for side: CGFloat) -> CGFloat {
        min(max(side * 0.25, 8), 16)
    }

    /// The ring that cuts the dot out of the picture: 2 pt, 3 pt from a 64 pt avatar.
    static func ring(for side: CGFloat) -> CGFloat {
        side >= 64 ? 3 : 2
    }
}
