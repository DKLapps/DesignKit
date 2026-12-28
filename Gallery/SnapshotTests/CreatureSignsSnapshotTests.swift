//
//  CreatureSignsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The signs `ParticleCreature` draws with few dots (9.26.1): every body in a 100 pt hero, and the
//  bodies that have few at any size, large. €, $, ₽ and ₸ have shapes of their own
//  (`CreatureSign`), £ and ¥ are taken from the typeface.
//

import SwiftUI
import Testing
import DesignTokens
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Creature signs")
    struct CreatureSigns {
        /// One sign of six is half a percent of the picture.
        private static let precision: Float = 0.999

        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark, .particles]) func signs(body: CreatureBody) async {
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(100), spacing: AppSpacing.md), count: 3), spacing: AppSpacing.md) {
                    ForEach(["€", "$", "₽", "₸", "£", "¥"], id: \.self) { sign in
                        ParticleCreature(mood: .glyph(sign)).frame(width: 100, height: 100)
                    }
                }
                .padding(.vertical, AppSpacing.lg)
                .creatureBody(body),
                named: body.rawValue,
                precision: Self.precision
            )
        }

        @Test func signsLarge() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    ForEach([CreatureBody.slime, .aquarium, .spark, .drop], id: \.self) { body in
                        HStack(spacing: AppSpacing.md) {
                            ForEach(["€", "₽"], id: \.self) { sign in
                                ParticleCreature(mood: .glyph(sign)).frame(width: 170, height: 170).creatureBody(body)
                            }
                        }
                    }
                }
                .padding(.vertical, AppSpacing.lg),
                appearances: [.light],
                precision: Self.precision
            )
        }

        /// Every sign in a large Drop, whose swarm is the largest.
        @Test func dropLarge() async {
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(170), spacing: AppSpacing.md), count: 2), spacing: AppSpacing.md) {
                    ForEach(["€", "$", "₽", "₸", "£", "¥"], id: \.self) { sign in
                        ParticleCreature(mood: .glyph(sign)).frame(width: 170, height: 170)
                    }
                }
                .padding(.vertical, AppSpacing.lg)
                .creatureBody(.drop),
                precision: Self.precision
            )
        }
    }
}
