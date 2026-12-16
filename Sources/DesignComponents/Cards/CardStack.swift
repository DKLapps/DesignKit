//
//  CardStack.swift
//  DesignKit
//
//  Accounts as physical cards in a stack (the wow plan's fifth direction,
//  docs/plans/2026-12-14-wow-ui.md; like Apple Wallet and Starling): each card shows its top edge
//  over the one before it; pulling the stack down fans them apart like a deck in the hand and
//  they spring back on release; a tap lifts a card to the top, the others fold into a deck at
//  its foot; a tap on the lifted card or the deck puts it back.
//
//  The cards are the app's views (a `BalanceCard`, a `HoldingCard`, a picture of a bank card),
//  all of one height. Under Reduce Motion the stack does not fan and the cards move without a
//  bounce.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Cards stacked by their top edges: pull down to fan them, tap one to lift it, tap again to put
/// it back.
///
/// ```swift
/// CardStack(accounts, selection: $picked) { account in
///     BankCardView(account)      // the app's card, 200 pt high
/// }
/// ```
public struct CardStack<Item: Identifiable, Card: View>: View {
    let items: [Item]
    @Binding var selection: Item.ID?
    let cardHeight: CGFloat
    let peek: CGFloat
    let card: (Item) -> Card

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var pull: CGFloat = 0

    /// - Parameters:
    ///   - selection: the lifted card's id; `nil`: the stack.
    ///   - cardHeight: every card's height.
    ///   - peek: how much of each card shows over the one before it.
    ///   - card: the card of an item, filling the width and `cardHeight`.
    public init(
        _ items: [Item],
        selection: Binding<Item.ID?>,
        cardHeight: CGFloat = CardStackMetrics.cardHeight,
        peek: CGFloat = CardStackMetrics.peek,
        @ViewBuilder card: @escaping (Item) -> Card
    ) {
        self.items = items
        self._selection = selection
        self.cardHeight = cardHeight
        self.peek = peek
        self.card = card
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var animation: Animation {
        allowsMotion ? AppAnimation.heroSpring : .easeInOut(duration: AppAnimation.standard)
    }
    private var selectedIndex: Int? {
        guard let selection else { return nil }
        return items.firstIndex { $0.id == selection }
    }

    public var body: some View {
        ZStack(alignment: .top) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                let place = CardStackLayout.place(of: index, count: items.count, selected: selectedIndex,
                                                  cardHeight: cardHeight, peek: peek, pull: pull)
                Button {
                    withAnimation(animation) {
                        selection = (selection == item.id || (selectedIndex != nil && index != selectedIndex)) ? nil : item.id
                    }
                } label: {
                    card(item)
                        .frame(height: cardHeight)
                        .frame(maxWidth: .infinity)
                        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                }
                .buttonStyle(.bounce)
                .scaleEffect(place.scale, anchor: .top)
                .offset(y: place.y)
                .zIndex(place.z)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
            }
        }
        .frame(height: CardStackLayout.height(count: items.count, selected: selectedIndex,
                                              cardHeight: cardHeight, peek: peek),
               alignment: .top)
        .simultaneousGesture(fan)
        .hapticCue(.select, trigger: selectedIndex)
    }

    /// Pulling the stack down spreads the cards, more the further it is pulled, with a give that
    /// grows; letting go springs them back.
    private var fan: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard allowsMotion, selectedIndex == nil, value.translation.height > 0 else { return }
                pull = CardStackLayout.rubber(value.translation.height)
            }
            .onEnded { _ in
                guard pull != 0 else { return }
                withAnimation(AppAnimation.heroSpring) { pull = 0 }
            }
    }
}

/// Where each card goes; pure, so the tests can check it.
enum CardStackLayout {
    struct Place: Equatable {
        var y: CGFloat
        var scale: CGFloat
        var z: Double
    }

    /// Collapsed: each card `peek` below the one before, the extra pull shared out down the stack.
    /// Lifted: the picked card at the top, the rest a deck at its foot, each a little lower and
    /// smaller, the nearest on top.
    static func place(of index: Int, count: Int, selected: Int?, cardHeight: CGFloat, peek: CGFloat, pull: CGFloat) -> Place {
        guard let selected else {
            let spread = count > 1 ? pull / CGFloat(count - 1) : 0
            return Place(y: CGFloat(index) * (peek + spread), scale: 1, z: Double(index))
        }
        if index == selected {
            return Place(y: 0, scale: 1, z: Double(count + 1))
        }
        let rest = index < selected ? index : index - 1
        let deckTop = cardHeight + CardStackMetrics.deckGap
        return Place(
            y: deckTop + CGFloat(rest) * CardStackMetrics.deckStep,
            scale: max(CardStackMetrics.deckMinScale, 1 - CGFloat(count - 2 - rest) * CardStackMetrics.deckShrink),
            z: Double(rest)
        )
    }

    /// The stack's height: the cards' peeks and the last card whole, or the lifted card and the
    /// deck under it.
    static func height(count: Int, selected: Int?, cardHeight: CGFloat, peek: CGFloat) -> CGFloat {
        guard count > 0 else { return 0 }
        if selected != nil, count > 1 {
            return cardHeight + CardStackMetrics.deckGap + CGFloat(count - 2) * CardStackMetrics.deckStep
                + CardStackMetrics.deckPeek
        }
        return cardHeight + CGFloat(count - 1) * peek
    }

    /// A pull that gives less the further it goes.
    static func rubber(_ distance: CGFloat) -> CGFloat {
        let limit = CardStackMetrics.maxPull
        return limit * (1 - 1 / (distance / limit + 1))
    }
}

public enum CardStackMetrics {
    /// A bank card's proportions at a phone's width.
    public static let cardHeight: CGFloat = 200
    /// How much of each card shows over the one before it.
    public static let peek: CGFloat = 56
    /// The furthest a pull spreads the stack in all.
    static let maxPull: CGFloat = 220
    /// Under a lifted card: the gap to the deck, each card of the deck a step lower and a little
    /// smaller, and how much of the last one shows.
    static let deckGap: CGFloat = AppSpacing.lg
    static let deckStep: CGFloat = 10
    static let deckShrink: CGFloat = 0.04
    static let deckMinScale: CGFloat = 0.84
    static let deckPeek: CGFloat = 48
}

// MARK: - Skeleton

/// Placeholder of a `CardStack`: grey cards of the stack's shape.
public struct CardStackSkeleton: View {
    let count: Int
    let cardHeight: CGFloat
    let peek: CGFloat

    public init(count: Int = 3, cardHeight: CGFloat = CardStackMetrics.cardHeight, peek: CGFloat = CardStackMetrics.peek) {
        self.count = max(1, count)
        self.cardHeight = cardHeight
        self.peek = peek
    }

    public var body: some View {
        ZStack(alignment: .top) {
            ForEach(0..<count, id: \.self) { index in
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .fill(Skeleton.fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
                    )
                    .frame(height: cardHeight)
                    .offset(y: CGFloat(index) * peek)
            }
        }
        .frame(height: cardHeight + CGFloat(count - 1) * peek, alignment: .top)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
