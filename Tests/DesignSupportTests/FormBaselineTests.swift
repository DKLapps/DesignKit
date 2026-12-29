//
//  FormBaselineTests.swift
//  DesignKit
//
//  9.29.0: what a form opened with, and whether it holds something else now.
//

import Testing
import DesignSupport

@Suite("A form's baseline")
struct FormBaselineTests {
    @Test("Before the form has filled itself in, nothing counts as a change")
    func unset() {
        #expect(!FormBaseline<String>().isChanged("Kaspi"))
    }

    @Test("The same fields are no change, others are, and typing them back is none again")
    func compares() {
        var baseline = FormBaseline<String>()
        baseline.set("Kaspi")
        #expect(!baseline.isChanged("Kaspi"))
        #expect(baseline.isChanged("Kaspi Gold"))
        #expect(!baseline.isChanged("Kaspi"))
    }

    @Test("Setting it again takes what the app filled in later as the start")
    func setsAgain() {
        var baseline = FormBaseline<[Int]>()
        baseline.set([])
        baseline.set([1])
        #expect(!baseline.isChanged([1]))
        #expect(baseline.isChanged([]))
    }

    @Test("Coming back from a pushed screen keeps the first start")
    func setsOnce() {
        var baseline = FormBaseline<String>()
        baseline.setIfNeeded("Kaspi")
        baseline.setIfNeeded("Kaspi Gold")
        #expect(baseline.isChanged("Kaspi Gold"))
        #expect(!baseline.isChanged("Kaspi"))
    }
}
