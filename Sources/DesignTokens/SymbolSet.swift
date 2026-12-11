//
//  SymbolSet.swift
//  DesignKit
//
//  The icons an app draws its symbols with (8.29.0, docs/archive/plans/2026-12-09-phosphor-rollout.md):
//  Apple's SF Symbols or the Phosphor set DesignKit carries as custom symbols. The names stay
//  Apple's either way; `DesignKitSymbols.resolve` (DesignSupport) picks the drawing.
//

public enum SymbolSet: String, CaseIterable, Sendable {
    /// Apple's SF Symbols, as the name says.
    case apple
    /// Phosphor (MIT) where it has a pair for the name, Apple's symbol where it has none.
    case phosphor
}
