// MainRowWidthSplitTests.swift
// KsSettingsViewUITests
//
// 主行の幅を title と行内の値に分ける計算を、入力と期待値の表で検証する。
// Android の同じ計算のテストも、同じ入力と期待値の表を使う。

import XCTest
@testable import KsSettingsViewUI

final class MainRowWidthSplitTests: XCTestCase {

    /// title と `valueText` の分け方。
    func test_titleとvalueTextの分け方() {
        // title の幅の期待値が nil の行は「分けない（比率を指定しないときと同じ配分）」。
        let cases: [(name: String, available: CGFloat, title: CGFloat, value: CGFloat, ratio: CGFloat, titleWidth: CGFloat?)] = [
            ("余裕を持って並ぶ", 300, 100, 50, 0.7, nil),
            ("ちょうど並ぶ", 300, 200, 100, 0.5, nil),
            ("並ぶなら title が比率の取り分を超えても分けない", 300, 200, 50, 0.3, nil),
            ("並ぶなら値が比率の取り分を超えても分けない", 300, 50, 200, 0.7, nil),
            ("わずかに並ばない", 300, 200, 101, 0.5, 199),
            ("両方が取り分を超える", 300, 400, 500, 0.7, 210),
            ("両方が取り分を超える (title 側が狭い)", 300, 400, 500, 0.3, 90),
            ("値だけが余る", 300, 400, 60, 0.5, 240),
            ("値が取り分にちょうど収まる", 300, 400, 150, 0.5, 150),
            ("title だけが余る", 300, 60, 400, 0.7, 60),
            ("title が取り分にちょうど収まる", 300, 210, 400, 0.7, 210),
            ("値が 1 割より小さい幅になる", 300, 400, 10, 0.9, 290),
            ("title が 1 割より小さい幅になる", 300, 10, 400, 0.1, 10),
            ("比率の下の端", 300, 400, 500, 0.1, 30),
            ("比率の上の端", 300, 400, 500, 0.9, 270),
            ("分ける幅がない", 0, 400, 500, 0.7, 0),
            ("分ける幅が負", -10, 400, 500, 0.7, 0),
        ]
        for c in cases {
            let split = MainRowWidthSplit.betweenTitleAndValue(
                available: c.available,
                titleNaturalWidth: c.title,
                valueNaturalWidth: c.value,
                ratio: c.ratio
            )
            assertSplit(split, titleWidth: c.titleWidth, c.name)
        }
    }

    /// title と入力欄の分け方。
    func test_titleと入力欄の分け方() {
        let cases: [(name: String, available: CGFloat, title: CGFloat, ratio: CGFloat, titleWidth: CGFloat?)] = [
            ("title が上限に収まる", 300, 100, 0.7, nil),
            ("title が上限にちょうど収まる", 300, 150, 0.5, nil),
            ("title が上限を超える", 300, 151, 0.5, 150),
            ("title が分ける幅を超える", 300, 900, 0.7, 210),
            ("比率の下の端", 300, 900, 0.1, 30),
            ("比率の上の端", 300, 900, 0.9, 270),
            ("分ける幅がない", 0, 900, 0.7, 0),
            ("分ける幅が負", -10, 900, 0.7, 0),
        ]
        for c in cases {
            let split = MainRowWidthSplit.betweenTitleAndField(
                available: c.available,
                titleNaturalWidth: c.title,
                ratio: c.ratio
            )
            assertSplit(split, titleWidth: c.titleWidth, c.name)
        }
    }

    private func assertSplit(
        _ split: MainRowWidthSplit,
        titleWidth expected: CGFloat?,
        _ name: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        switch (split, expected) {
        case (.natural, nil):
            break
        case (.titleWidth(let width), let expected?):
            XCTAssertEqual(width, expected, accuracy: 0.001, name, file: file, line: line)
        default:
            XCTFail("\(name): 期待 \(String(describing: expected)) / 実際 \(split)", file: file, line: line)
        }
    }
}
