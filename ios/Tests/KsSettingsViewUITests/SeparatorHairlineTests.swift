// SeparatorHairlineTests.swift
// KsSettingsViewUITests
//
// 区切り線の矩形を 1 物理 px へ縮める計算と、区切り線の見分けを検証する。
// UIKit が 1pt の線を描かない環境でも補正の計算を確かめられるよう、矩形を直接渡す。

#if canImport(UIKit)
import XCTest
import UIKit
@testable import KsSettingsViewUI

@MainActor
final class SeparatorHairlineTests: XCTestCase {

    private let thick = CGRect(x: 16, y: 47, width: 300, height: 1)

    func test_下端の線は下端を保って1物理pxになる() throws {
        for scale: CGFloat in [2, 3] {
            let frame = try XCTUnwrap(
                SeparatorHairline.thinnedFrame(thick, keeping: .bottom, displayScale: scale)
            )
            XCTAssertEqual(frame.height, 1 / scale, accuracy: 0.0001)
            XCTAssertEqual(frame.maxY, thick.maxY, accuracy: 0.0001)
            XCTAssertEqual(frame.minX, thick.minX)
            XCTAssertEqual(frame.width, thick.width)
        }
    }

    func test_上端の線は上端を保って1物理pxになる() throws {
        for scale: CGFloat in [2, 3] {
            let frame = try XCTUnwrap(
                SeparatorHairline.thinnedFrame(thick, keeping: .top, displayScale: scale)
            )
            XCTAssertEqual(frame.height, 1 / scale, accuracy: 0.0001)
            XCTAssertEqual(frame.minY, thick.minY, accuracy: 0.0001)
        }
    }

    func test_既に1物理pxの線は変えない() {
        for scale: CGFloat in [1, 2, 3] {
            let hairline = CGRect(x: 0, y: 10, width: 300, height: 1 / scale)
            XCTAssertNil(SeparatorHairline.thinnedFrame(hairline, keeping: .bottom, displayScale: scale))
        }
        let hidden = CGRect(x: 0, y: 10, width: 300, height: 0)
        XCTAssertNil(SeparatorHairline.thinnedFrame(hidden, keeping: .bottom, displayScale: 3))
    }

    func test_1ptより高いものは変えない() {
        let tall = CGRect(x: 0, y: 0, width: 300, height: 2)
        XCTAssertNil(SeparatorHairline.thinnedFrame(tall, keeping: .bottom, displayScale: 3))
    }

    func test_displayScaleが未確定の間は変えない() {
        for scale: CGFloat in [0, -1, .nan, .infinity] {
            XCTAssertNil(SeparatorHairline.thinnedFrame(thick, keeping: .bottom, displayScale: scale))
        }
    }

    func test_揃える計算は1物理pxより細い線も端を保って太くする() throws {
        let thin = CGRect(x: 16, y: 47, width: 300, height: 1.0 / 3)
        let bottom = try XCTUnwrap(SeparatorHairline.hairlineFrame(thin, keeping: .bottom, displayScale: 2))
        XCTAssertEqual(bottom.height, 0.5, accuracy: 0.0001)
        XCTAssertEqual(bottom.maxY, thin.maxY, accuracy: 0.0001)
        let top = try XCTUnwrap(SeparatorHairline.hairlineFrame(thin, keeping: .top, displayScale: 2))
        XCTAssertEqual(top.height, 0.5, accuracy: 0.0001)
        XCTAssertEqual(top.minY, thin.minY, accuracy: 0.0001)
        XCTAssertNil(
            SeparatorHairline.thinnedFrame(thin, keeping: .bottom, displayScale: 2),
            "縮める計算は細い線を太くしない"
        )
    }

    func test_揃える計算は高さの無いものと1ptより高いものと揃っている線を変えない() {
        for height: CGFloat in [0, 0.5, 2] {
            let frame = CGRect(x: 0, y: 10, width: 300, height: height)
            XCTAssertNil(SeparatorHairline.hairlineFrame(frame, keeping: .bottom, displayScale: 2))
        }
        for scale: CGFloat in [0, -1, .nan, .infinity] {
            XCTAssertNil(SeparatorHairline.hairlineFrame(thick, keeping: .bottom, displayScale: scale))
        }
    }

    func test_線が接している端を見分ける() {
        let row = CGRect(x: 0, y: 0, width: 375, height: 48)
        XCTAssertEqual(SeparatorHairline.edge(of: CGRect(x: 20, y: 0, width: 355, height: 1), touching: row), .top)
        XCTAssertEqual(SeparatorHairline.edge(of: CGRect(x: 20, y: 47, width: 355, height: 1), touching: row), .bottom)
        XCTAssertNil(
            SeparatorHairline.edge(of: CGRect(x: 20, y: 20, width: 355, height: 1), touching: row),
            "端に接していないものは区切り線とみなさない"
        )
        XCTAssertNil(
            SeparatorHairline.edge(of: row, touching: row),
            "両端に接するものはどちらの線か決められない"
        )
    }

    func test_区切り線以外のdecorationは対象にしない() {
        XCTAssertNil(SectionBoxLayout.separatorEdge(ofKind: SectionBoxLayout.decorationKind))
        XCTAssertNil(SectionBoxLayout.separatorEdge(ofKind: "SwipeActions"))
        XCTAssertEqual(SectionBoxLayout.separatorEdge(ofKind: "ListTopSeparator"), .top)
        XCTAssertEqual(SectionBoxLayout.separatorEdge(ofKind: "ListBottomSeparator"), .bottom)
    }
}
#endif
