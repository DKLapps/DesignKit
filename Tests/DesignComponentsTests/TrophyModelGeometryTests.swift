//
//  TrophyModelGeometryTests.swift
//  DesignKit
//
//  The meshes of the 3D medal and cup (TrophyRendering.model): they close, face out and fit
//  their box.
//

import Testing
import simd
@testable import DesignComponents

@Suite("Trophy model geometry")
struct TrophyModelGeometryTests {
    private func checkWellFormed(_ mesh: TrophyMeshData) {
        #expect(!mesh.positions.isEmpty)
        #expect(mesh.positions.count == mesh.normals.count)
        #expect(mesh.positions.count == mesh.uvs.count)
        #expect(mesh.indices.count % 3 == 0)
        #expect(mesh.indices.allSatisfy { Int($0) < mesh.positions.count })
        #expect(mesh.normals.allSatisfy { abs(simd_length($0) - 1) < 0.001 })
        #expect(mesh.positions.allSatisfy { $0.x.isFinite && $0.y.isFinite && $0.z.isFinite })
    }

    private func fitsTheBox(_ mesh: TrophyMeshData) -> Bool {
        mesh.positions.allSatisfy { abs($0.x) <= 0.51 && abs($0.y) <= 0.51 && abs($0.z) <= 0.51 }
    }

    @Test func theCoinIsWellFormedAndFitsItsBox() {
        let coin = TrophyModelGeometry.coin()
        checkWellFormed(coin)
        #expect(fitsTheBox(coin))
        checkWellFormed(TrophyModelGeometry.coinSymbol())
    }

    @Test func theCupIsWellFormedAndFitsItsBox() {
        for mesh in [TrophyModelGeometry.cupMetal(), TrophyModelGeometry.cupPlinth(),
                     TrophyModelGeometry.cupPlaque(), TrophyModelGeometry.cupSymbol()] {
            checkWellFormed(mesh)
            #expect(fitsTheBox(mesh))
        }
    }

    @Test func theOrbIsWellFormedAndFitsItsBox() {
        for mesh in [TrophyModelGeometry.orbMetal(), TrophyModelGeometry.orbGlass(), TrophyModelGeometry.orbSymbol()] {
            checkWellFormed(mesh)
            #expect(fitsTheBox(mesh))
        }
    }

    /// The owner's limit (2026-12-17): about 10 000 triangles a cup, 3 000 to 5 000 a coin.
    @Test func theObjectsAreLight() {
        let cup = TrophyModelGeometry.parts(of: .cup).values.map(\.triangleCount).reduce(0, +)
        let coin = TrophyModelGeometry.parts(of: .coin).values.map(\.triangleCount).reduce(0, +)
        let orb = TrophyModelGeometry.parts(of: .orb).values.map(\.triangleCount).reduce(0, +)
        #expect(cup <= 12_000)
        #expect(orb <= 10_000)
        #expect(coin <= 5_000)
    }

    @Test func aLathesOutsideFacesOutAndItsTopFacesUp() {
        // A cylinder walked across its top, down its side and in across its bottom.
        let profile: [SIMD2<Float>] = [[0, 0.5], [0.4, 0.5]]
        let side: [SIMD2<Float>] = [[0.4, 0.5], [0.4, 0], [0.4, -0.5]]
        let top = TrophyMeshData.lathe(profile, segments: 32)
        let wall = TrophyMeshData.lathe(side, segments: 32)
        #expect(top.normals.allSatisfy { $0.y > 0.99 })
        for (point, normal) in zip(wall.positions, wall.normals) {
            let outward = simd_normalize(SIMD3(point.x, 0, point.z))
            #expect(simd_dot(outward, normal) > 0.99)
        }
    }

    @Test func theFrontOfTheCupFacesTheViewer() {
        let cup = TrophyModelGeometry.cupMetal()
        // The point of the bowl nearest the viewer faces it.
        let index = cup.positions.indices.max { cup.positions[$0].z < cup.positions[$1].z }!
        #expect(cup.normals[index].z > 0.5)
    }

    @Test func theFlutesCutIntoTheBowlOnlyBetweenTheirEnds() {
        let middle = TrophyModelGeometry.modelY((TrophyCupMetrics.fluteTop + TrophyCupMetrics.fluteBottom) / 2)
        #expect(TrophyModelGeometry.fluted(radius: 0.3, y: middle, angle: 0) < 0.3)
        #expect(TrophyModelGeometry.fluted(radius: 0.3, y: middle, angle: .pi / Float(TrophyCupMetrics.flutes)) == 0.3)
        let rim = TrophyModelGeometry.modelY(TrophyCupGeometry.rimTop)
        #expect(TrophyModelGeometry.fluted(radius: 0.3, y: rim, angle: 0) == 0.3)
    }

    @Test func thePlinthIsItsOwnPart() {
        let sections = TrophyModelGeometry.cupSections()
        let plinthTop = TrophyModelGeometry.modelY(TrophyCupGeometry.plinthTop)
        #expect(!sections.plinth.isEmpty)
        #expect(sections.plinth.allSatisfy { $0.allSatisfy { $0.y <= plinthTop + 0.001 } })
        #expect(sections.outside.allSatisfy { $0.allSatisfy { $0.y >= plinthTop - 0.001 } })
    }

    @Test func theInsideOfTheBowlStaysInsideIt() {
        for y in stride(from: TrophyCupGeometry.rimTop, through: 0.42, by: 0.02) {
            #expect(TrophyModelGeometry.innerRadius(at: y) < TrophyCupGeometry.radius(at: y))
        }
    }

    @Test func theStudioHasLightsInADarkRoom() {
        let width = 64
        let bytes = TrophyModelGeometry.studio(width: width)
        #expect(bytes.count == width * width / 2 * 4)
        let levels = stride(from: 0, to: bytes.count, by: 4).map { bytes[$0] }
        #expect(levels.max() ?? 0 > 240)
        #expect(levels.min() ?? 255 < 60)
    }

    /// The still pictures (`TrophyStillRenderer`): the object in the middle, clear round it,
    /// lit metal rather than black.
    @Test(arguments: [TrophyModel.Kind.coin, .cup, .orb])
    func aStillShowsTheObjectOnClear(kind: TrophyModel.Kind) {
        let look = TrophyStillLook(metal: [0.9, 0.65, 0.2], struck: [0.3, 0.2, 0.05], lacquer: [0.03, 0.03, 0.04],
                                   roughness: 0.2)
        let side = 48
        let bytes = TrophyStillRenderer.render(kind: kind, look: look, pixels: side)
        #expect(bytes.count == side * side * 4)
        func alpha(_ x: Int, _ y: Int) -> UInt8 { bytes[(y * side + x) * 4 + 3] }
        #expect(alpha(side / 2, side * 2 / 5) == 255)
        #expect(alpha(1, 1) == 0)
        #expect(alpha(side - 2, side - 2) == 0)
        let centre = (side * 2 / 5 * side + side / 2) * 4
        #expect(Int(bytes[centre]) + Int(bytes[centre + 1]) + Int(bytes[centre + 2]) > 150)
    }

    @Test func aStillCarriesItsSymbol() {
        var look = TrophyStillLook(metal: [0.9, 0.9, 0.9], struck: [0.05, 0.05, 0.05], lacquer: [0.03, 0.03, 0.04],
                                   roughness: 0.2)
        let plain = TrophyStillRenderer.render(kind: .coin, look: look, pixels: 32)
        look.symbol = [UInt8](repeating: 255, count: 16 * 16)
        look.symbolSide = 16
        let struck = TrophyStillRenderer.render(kind: .coin, look: look, pixels: 32)
        let centre = (16 * 32 + 16) * 4
        #expect(struck[centre] < plain[centre])
    }
}
