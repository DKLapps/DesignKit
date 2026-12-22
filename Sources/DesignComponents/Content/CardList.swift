//
//  CardList.swift
//  DesignKit
//
//  8.0.0 (the owner's review of the app's screens): one way to show a list of things a person
//  keeps (accounts, deposits, loans, categories, trips, gear), with one set of actions on all of
//  them: open, select several and delete them, change their order by dragging. A card per item,
//  or every item a row in one card. Built on a lazy stack, so the cards are Liquid Glass like
//  the rest of the app (a system List draws its own grouped rows).
//  What an item is, what opening it shows and what deleting it does stay in the app.
//

import SwiftUI
import UniformTypeIdentifiers
import DesignTokens
import DesignSupport

/// How the items of a `CardList` sit (8.0.0).
public enum CardListLayout: Hashable, Sendable {
    /// A glass card per item, its content padded on every side (a loan, a goal, a trip).
    case cards
    /// Every item a row in one glass card, a divider under each row's text (subcategories, a
    /// short list of options).
    case section
    /// Every item a card of its own already (a `PayoffProgressCard`, a `RecurringPaymentCard`):
    /// the list spaces them, and the circle and the handle of the modes sit beside the card.
    case stack
    /// A glass card per item as `.cards`, side by side where the width holds more than one
    /// (8.15.0): `AppLayout.cardColumns()`, two or three in a row on an iPad or in a Mac window
    /// under `.readableWidth(AppLayout.wideWidth)`, one in a row on a phone.
    case grid
}

/// What a `CardList` is doing (8.0.0).
public enum CardListMode: Hashable, Sendable {
    /// The items as they are: a tap opens one, a long press shows its menu.
    case browsing
    /// A circle on every item; a tap picks it or leaves it.
    case selecting
    /// A handle on every item; dragging one moves it.
    case reordering
}

/// A list of items on Liquid Glass (8.0.0): a card per item (`.cards`), every item a row
/// in one card with a divider under each row's text (`.section`), items that are cards
/// already (`.stack`), or cards side by side on a large screen (`.grid`, 8.15.0). In
/// `.selecting` a tap picks an
/// item; in `.reordering` an item is dragged to its place (VoiceOver: move up, move down), and
/// `onMove` gets the move as `List`'s `onMove` does.
///
/// ```swift
/// CardList(accounts, mode: mode, selection: $selection, onMove: moveAccounts) { account in
///     NavigationLink(value: account) { AccountCard(account) }
///         .contextMenu { … }
/// }
/// .cardListToolbar(mode: $mode, selection: $selection, allIDs: accounts.map(\.id),
///                  addLabel: "New account", onAdd: addAccount, onDeleteSelected: confirmDelete)
/// ```
public struct CardList<Data: RandomAccessCollection, Card: View>: View where Data.Element: Identifiable {
    let data: Data
    let layout: CardListLayout
    let mode: CardListMode
    @Binding var selection: Set<Data.Element.ID>
    let onMove: ((IndexSet, Int) -> Void)?
    let onOpen: ((Data.Element) -> Void)?
    let card: (Data.Element) -> Card

    @State private var dragging: Data.Element.ID?

    /// - Parameters:
    ///   - mode: What the list is doing; the app keeps it (`cardListToolbar` switches it).
    ///   - selection: The picked items in `.selecting`.
    ///   - onMove: Moves items as `List`'s `onMove` does; `nil` when the order is fixed.
    ///   - onOpen: Opens an item (8.5.0): a tap anywhere on its card or row, the card's padding
    ///     included, calls it while browsing. Without it the item's own button or link takes
    ///     the taps, and the `.cards` padding around it does nothing.
    ///   - card: An item's content. In `.browsing` it is the item as it is (a `NavigationLink`, a
    ///     context menu); in the other modes the list takes its taps.
    public init(
        _ data: Data,
        layout: CardListLayout = .cards,
        mode: CardListMode = .browsing,
        selection: Binding<Set<Data.Element.ID>> = .constant([]),
        onMove: ((IndexSet, Int) -> Void)? = nil,
        onOpen: ((Data.Element) -> Void)? = nil,
        @ViewBuilder card: @escaping (Data.Element) -> Card
    ) {
        self.data = data
        self.layout = layout
        self.mode = mode
        self._selection = selection
        self.onMove = onMove
        self.onOpen = onOpen
        self.card = card
    }

    public var body: some View {
        // The items' ids, once per update and only while an item can be dragged (8.23.0): the
        // drop and VoiceOver's moves need them; browsing, no row maps the whole list.
        let reorders = mode == .reordering && onMove != nil
        let ids = reorders ? data.map(\.id) : []
        switch layout {
        case .cards:
            LazyVStack(spacing: AppSpacing.md) {
                items(reorders) { item in
                    // The padding is inside the item's tap target (8.5.0): the whole card opens
                    // it, picks it or drags it.
                    entry(item, inset: AppSpacing.lg)
                        .cardStyle()
                        .modifier(reorderable(item, ids: ids, isEnabled: reorders))
                }
            }
            .modifier(SystemReorderContainer<Data.Element>(ids: ids, isEnabled: reorders, onMove: onMove))
        case .stack:
            LazyVStack(spacing: AppSpacing.md) {
                items(reorders) { item in
                    entry(item)
                        .modifier(reorderable(item, ids: ids, isEnabled: reorders))
                }
            }
            .modifier(SystemReorderContainer<Data.Element>(ids: ids, isEnabled: reorders, onMove: onMove))
        case .grid:
            LazyVGrid(columns: AppLayout.cardColumns(spacing: AppSpacing.md), spacing: AppSpacing.md) {
                items(reorders) { item in
                    entry(item, inset: AppSpacing.lg)
                        .cardStyle()
                        .modifier(reorderable(item, ids: ids, isEnabled: reorders))
                }
            }
            .modifier(SystemReorderContainer<Data.Element>(ids: ids, isEnabled: reorders, onMove: onMove))
        case .section:
            // Each row draws the divider under itself. Splitting the whole list into rows
            // (`DividedRows`) rebuilt every row on a move, and a drag stopped after the first
            // step (the owner's device check of 8.0.0's probe); here a row keeps its identity
            // while it moves, as a card does. Lazy, as the cards are (8.23.0): a long section
            // makes only the rows on the screen.
            // The last row has no divider; found by its id, so the rows are the data's own
            // elements, as the system's reordering needs (9.3.0).
            let lastID = data.last?.id
            LazyVStack(spacing: 0) {
                items(reorders) { item in
                    SectionRow(showsDivider: item.id != lastID) {
                        entry(item)
                    }
                    .modifier(reorderable(item, ids: ids, isEnabled: reorders))
                }
            }
            .modifier(SystemReorderContainer<Data.Element>(ids: ids, isEnabled: reorders, onMove: onMove))
            .padding(.horizontal, AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    /// The items. While they can be dragged on iOS 27, the system's reordering takes them
    /// (`.reorderable()` under `SystemReorderContainer`, 9.3.0): its own lift, a gap that follows
    /// the finger, scrolling at the edges, one move on the drop. Only then: iOS 27.0's betas
    /// were reported to crash a reorderable item that has a context menu, and an app's card
    /// keeps its menu while browsing.
    @ViewBuilder
    private func items<Row: View>(
        _ reorders: Bool,
        @ViewBuilder row: @escaping (Data.Element) -> Row
    ) -> some View {
        #if compiler(>=6.4)
        if reorders, #available(iOS 27, *) {
            ForEach(data, content: row).reorderable()
        } else {
            ForEach(data, content: row)
        }
        #else
        ForEach(data, content: row)
        #endif
    }

    // MARK: - An item in a mode

    @ViewBuilder
    private func entry(_ item: Data.Element, inset: CGFloat = 0) -> some View {
        switch mode {
        case .browsing:
            if let onOpen {
                Button {
                    onOpen(item)
                } label: {
                    padded(card(item), inset: inset)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                padded(card(item), inset: inset)
            }
        case .selecting:
            let isSelected = selection.contains(item.id)
            padded(CardListEntry(leading: AppIconSize.lg + AppSpacing.md) {
                SelectionIndicator(isSelected: isSelected)
            } content: {
                card(item).allowsHitTesting(false)
            } trailing: {
                EmptyView()
            }, inset: inset)
            .selectableRow(isSelected: isSelected) {
                HapticManager.selection()
                if isSelected {
                    selection.remove(item.id)
                } else {
                    selection.insert(item.id)
                }
            }
        case .reordering:
            padded(CardListEntry(leading: 0) {
                EmptyView()
            } content: {
                card(item).allowsHitTesting(false)
            } trailing: {
                Icon("line.3.horizontal", size: AppIconSize.lg)
                    .foregroundStyle(AppColors.Text.tertiary)
            }, inset: inset)
        }
    }

    /// A `.cards` item's padding inside its card; nothing for the other layouts.
    @ViewBuilder
    private func padded<Content: View>(_ content: Content, inset: CGFloat) -> some View {
        if inset > 0 {
            content
                .padding(inset)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            content
        }
    }

    private func reorderable(
        _ item: Data.Element,
        ids: [Data.Element.ID],
        isEnabled: Bool
    ) -> CardReorderModifier<Data.Element.ID> {
        CardReorderModifier(
            id: item.id,
            ids: ids,
            isEnabled: isEnabled,
            usesSystemReorder: SystemReorder.isAvailable,
            dragging: $dragging,
            onMove: onMove ?? { _, _ in }
        )
    }
}

/// A row of a `.section` list with the divider under it, under the row's text.
private struct SectionRow<Content: View>: View {
    let showsDivider: Bool
    @ViewBuilder let content: Content

    var body: some View {
        Group(subviews: content) { parts in
            let inset = parts.first?.containerValues.rowDividerInset ?? 0
            VStack(spacing: 0) {
                ForEach(parts) { $0 }
                if showsDivider {
                    RowDivider(inset: inset)
                }
            }
        }
    }
}

/// An item with what a mode puts around it: the card's own divider inset is kept and moved by
/// what comes before it.
private struct CardListEntry<Leading: View, Content: View, Trailing: View>: View {
    let leading: CGFloat
    @ViewBuilder let leadingView: Leading
    @ViewBuilder let content: Content
    @ViewBuilder let trailing: Trailing

    init(
        leading: CGFloat,
        @ViewBuilder _ leadingView: () -> Leading,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.leading = leading
        self.leadingView = leadingView()
        self.content = content()
        self.trailing = trailing()
    }

    var body: some View {
        Group(subviews: content) { parts in
            let inset = parts.first?.containerValues.rowDividerInset ?? 0
            HStack(spacing: AppSpacing.md) {
                leadingView
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(parts) { $0 }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
            .rowDividerInset(inset + leading)
        }
    }
}

/// Whether the system reorders a `CardList` (iOS 27, built with its SDK; 9.3.0).
private enum SystemReorder {
    static var isAvailable: Bool {
        #if compiler(>=6.4)
        if #available(iOS 27, *) { return true }
        #endif
        return false
    }
}

/// The system's reordering on iOS 27 (9.3.0): the container of `.reorderable()` items, its move
/// handed on as `List`'s `onMove` does. Nothing on iOS 26 or in an Xcode 26 build.
private struct SystemReorderContainer<Item: Identifiable>: ViewModifier {
    let ids: [Item.ID]
    let isEnabled: Bool
    let onMove: ((IndexSet, Int) -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.4)
        if isEnabled, let onMove, #available(iOS 27, *) {
            content.reorderContainer(for: Item.self, isEnabled: true) { difference in
                let from = IndexSet(difference.sources.compactMap { ids.firstIndex(of: $0) })
                guard !from.isEmpty else { return }
                var to = ids.count
                if case .before(let target) = difference.destination.position {
                    guard !difference.sources.contains(target) else { return }
                    to = ids.firstIndex(of: target) ?? ids.count
                }
                onMove(from, to)
            }
        } else {
            content
        }
        #else
        content
        #endif
    }
}

/// Drag to reorder (8.0.0): a long press lifts the item, moving it over another puts it there;
/// on iOS 27 the system drags it (`SystemReorderContainer`, 9.3.0) and this keeps the drag
/// preview's shape and VoiceOver's moves. VoiceOver moves it up or down.
private struct CardReorderModifier<ID: Hashable>: ViewModifier {
    let id: ID
    let ids: [ID]
    let isEnabled: Bool
    let usesSystemReorder: Bool
    @Binding var dragging: ID?
    let onMove: (IndexSet, Int) -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled, let index = ids.firstIndex(of: id) {
            content
                // The whole item takes the drop: a row of a section has no background, and its
                // content takes no taps while reordering, so only the handle did.
                .contentShape(Rectangle())
                .contentShape(.dragPreview, .rect(cornerRadius: AppRadius.xl))
                .modifier(LegacyDrag(
                    isEnabled: !usesSystemReorder, id: id, index: index, ids: ids,
                    dragging: $dragging, onMove: onMove
                ))
                .accessibilityAction(named: Text(String(localized: "bulk.moveUp", defaultValue: "Move up"))) {
                    guard index > 0 else { return }
                    onMove(IndexSet(integer: index), index - 1)
                }
                .accessibilityAction(named: Text(String(localized: "bulk.moveDown", defaultValue: "Move down"))) {
                    guard index < ids.count - 1 else { return }
                    onMove(IndexSet(integer: index), index + 2)
                }
        } else {
            content
        }
    }
}

/// The drag of iOS 26 (8.0.0): `onDrag` and `onDrop`, the move made as the item passes another.
private struct LegacyDrag<ID: Hashable>: ViewModifier {
    let isEnabled: Bool
    let id: ID
    let index: Int
    let ids: [ID]
    @Binding var dragging: ID?
    let onMove: (IndexSet, Int) -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled {
            content
                .onDrag {
                    dragging = id
                    return NSItemProvider(object: "\(index)" as NSString)
                }
                .onDrop(of: [.text], delegate: CardReorderDropDelegate(
                    target: id, ids: ids, dragging: $dragging, onMove: onMove
                ))
        } else {
            content
        }
    }
}

private struct CardReorderDropDelegate<ID: Hashable>: DropDelegate {
    let target: ID
    let ids: [ID]
    @Binding var dragging: ID?
    let onMove: (IndexSet, Int) -> Void

    func dropEntered(info: DropInfo) {
        guard let dragging, dragging != target,
              let from = ids.firstIndex(of: dragging),
              let to = ids.firstIndex(of: target) else { return }
        HapticManager.selection()
        withAnimation(AppAnimation.contentSpring) {
            onMove(IndexSet(integer: from), to > from ? to + 1 : to)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        dragging = nil
        return true
    }
}

// MARK: - Toolbar

public extension View {
    /// The toolbar of a `CardList` screen (8.0.0), the same on every list:
    /// - browsing: select, change the order (when `canReorder` and there are two items or
    ///   more) and add (when `onAdd` is given);
    /// - selecting: done, select all or none, and "Delete N" under the list while something
    ///   is picked;
    /// - reordering: done.
    ///
    /// `onDeleteSelected` runs when "Delete N" is tapped: the app asks to confirm and deletes.
    func cardListToolbar<ID: Hashable>(
        mode: Binding<CardListMode>,
        selection: Binding<Set<ID>>,
        allIDs: [ID],
        canReorder: Bool = true,
        addLabel: String? = nil,
        onAdd: (() -> Void)? = nil,
        onDeleteSelected: @escaping () -> Void
    ) -> some View {
        modifier(CardListToolbar(
            mode: mode,
            selection: selection,
            allIDs: allIDs,
            canReorder: canReorder,
            addLabel: addLabel,
            onAdd: onAdd,
            onDeleteSelected: onDeleteSelected
        ))
    }
}

private struct CardListToolbar<ID: Hashable>: ViewModifier {
    @Binding var mode: CardListMode
    @Binding var selection: Set<ID>
    let allIDs: [ID]
    let canReorder: Bool
    let addLabel: String?
    let onAdd: (() -> Void)?
    let onDeleteSelected: () -> Void

    private func switchMode(_ new: CardListMode) {
        HapticManager.light()
        withAnimation(AppAnimation.contentSpring) {
            mode = new
            selection.removeAll()
        }
    }

    func body(content: Content) -> some View {
        content
            .toolbar {
                // A system bar's items: iOS draws their symbols (7.0.0, outside the Icon rule).
                if mode == .browsing {
                    if !allIDs.isEmpty {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                switchMode(.selecting)
                            } label: {
                                Image(symbol: "checkmark.circle")
                            }
                            .accessibilityLabel(String(localized: "bulk.select", defaultValue: "Select"))
                        }
                    }
                    if canReorder && allIDs.count > 1 {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                switchMode(.reordering)
                            } label: {
                                Image(symbol: "arrow.up.arrow.down")
                            }
                            .accessibilityLabel(String(localized: "bulk.reorder", defaultValue: "Change order"))
                        }
                    }
                    if let onAdd {
                        ToolbarSpacer(.fixed, placement: .topBarTrailing)
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                HapticManager.light()
                                onAdd()
                            } label: {
                                Image(symbol: "plus")
                            }
                            .dsButton()
                            .accessibilityLabel(addLabel ?? String(localized: "bulk.add", defaultValue: "Add"))
                        }
                    }
                } else if mode == .selecting {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            HapticManager.selection()
                            if selection.count == allIDs.count {
                                selection.removeAll()
                            } else {
                                selection = Set(allIDs)
                            }
                        } label: {
                            Text(selection.count == allIDs.count
                                 ? String(localized: "bulk.deselectAll", defaultValue: "Deselect All")
                                 : String(localized: "bulk.selectAll", defaultValue: "Select All"))
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            switchMode(.browsing)
                        } label: {
                            Text(String(localized: "bulk.done", defaultValue: "Done"))
                        }
                        .dsButton()
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            switchMode(.browsing)
                        } label: {
                            Image(symbol: "checkmark")
                        }
                        .dsButton()
                        .accessibilityLabel(String(localized: "bulk.done", defaultValue: "Done"))
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if mode == .selecting && !selection.isEmpty {
                    DSButton(
                        String(format: String(localized: "bulk.deleteCount", defaultValue: "Delete (%d)"), selection.count),
                        role: .destructive,
                        shape: .capsule,
                        fullWidth: true,
                        action: onDeleteSelected
                    )
                    .screenPadding()
                    .padding(.bottom, AppSpacing.sm)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(AppAnimation.contentSpring, value: selection.isEmpty)
    }
}

// MARK: - Skeleton

/// Placeholder of a `CardList` (8.0.0): its cards (side by side for `.grid`, 8.15.0), or its one
/// card of rows, with grey rows of an icon, a title and a value.
public struct CardListSkeleton: View {
    let layout: CardListLayout
    let count: Int

    public init(layout: CardListLayout = .cards, count: Int = 3) {
        self.layout = layout
        self.count = count
    }

    public var body: some View {
        Group {
            switch layout {
            case .cards, .stack:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<count, id: \.self) { _ in
                        card
                    }
                }
            case .grid:
                LazyVGrid(columns: AppLayout.cardColumns(spacing: AppSpacing.md), spacing: AppSpacing.md) {
                    ForEach(0..<count, id: \.self) { _ in
                        card
                    }
                }
            case .section:
                DividedRows {
                    ForEach(0..<count, id: \.self) { _ in
                        row.rowDividerInset(AppIconSize.Tile.sm + AppSpacing.md)
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
        .shimmer()
        .skeletonLoadingLabel()
    }

    private var row: some View {
        UniversalRowSkeleton(config: .standard, iconStyle: .circle(size: AppIconSize.Tile.sm), trailing: .value)
    }

    private var card: some View {
        row
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
    }
}
