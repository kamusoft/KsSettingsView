// TitleWrappingTests.swift
// KsSettingsViewUITests
//
// `Theme.cellTitleWrapRatio` を指定した行の、title と行内の値の幅の分け方・折り返し・行の高さを
// 検証する（core/ADR-0039）。比率を指定しない行の幅配分は `CellRowWidthAllocationTests` が固定する。
//
// 「全文が描かれている」は行数では判定せず、その幅で全文に必要な高さと、描画範囲に入った文字の
// 範囲の両方で確かめる。

#if canImport(UIKit)
import XCTest
import UIKit
import KsSettingsViewTestSupport
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class TitleWrappingTests: XCTestCase {

    private static let longTitle = "毎日決まった時刻に学習のお知らせを受け取って、まだ終えていない復習を思い出せるようにする"
    /// 1 行に 1 語しか入らず、どの行も値の列の幅に届かない値。行の長さには差を付ける。
    private static let longWordsValue = "Synchronize connections\nWi-Fi"
    private static let longValue = "自宅の無線ネットワーク home-network-5G-extended を使って同期する"
    private static let veryLongTitle = longTitle + longTitle

    // MARK: - 比率を指定しないときの維持

    /// 非有限値は未指定と同じに描く。値のない行・値のある行・入力欄の行とも 1 行 + 末尾省略のまま。
    func test_未指定と非有限値ではtitleが1行で末尾省略される() {
        for ratio in [nil, Double.nan, .infinity] {
            let theme = makeTheme(ratio: ratio)
            let cells: [any KsCell] = [
                LabelCell(title: Self.veryLongTitle),
                LabelCell(title: Self.veryLongTitle, valueText: Self.longValue),
                EntryCell(title: Self.veryLongTitle, text: "入力"),
            ]
            for cell in cells {
                let row = standaloneRow(cell, theme: theme)
                let title = row.titleLabel
                XCTAssertEqual(title.numberOfLines, 1, "比率 \(String(describing: ratio))")
                XCTAssertEqual(title.lineBreakMode, .byTruncatingTail)
                XCTAssertLessThan(title.bounds.width, naturalWidth(title), "title は省略される")
                XCTAssertEqual(title.bounds.height, title.font.lineHeight, accuracy: 1, "title は 1 行の高さ")
                XCTAssertEqual(row.bounds.height, EffectiveStyle.minRowHeight, accuracy: 0.5)
                if let trailing = row.contentStack.arrangedSubviews.dropFirst().first {
                    XCTAssertEqual(trailing.bounds.width, 0, accuracy: 0.5, "行内の値に残る幅はない")
                }
            }
        }
    }

    /// 指定しない行では、空文字の値も今までどおり行内の値として置く。
    func test_未指定では空文字のvalueTextの扱いを変えない() {
        let row = standaloneRow(LabelCell(title: "通知", valueText: ""), theme: makeTheme(ratio: nil))
        XCTAssertNotNil(valueLabel(row))
    }

    // MARK: - 値のない行

    /// 長い title の行は主行の全幅で折り返し、icon とスイッチは行の縦の中央に置かれる。
    func test_スイッチの行の長いtitleが折り返す() {
        let row = standaloneRow(
            SwitchCell(title: Self.veryLongTitle, icon: .systemName("bell"), isOn: true),
            theme: makeTheme(ratio: 0.7)
        )

        XCTAssertEqual(row.titleLabel.bounds.width, row.contentStack.bounds.width, accuracy: 0.5)
        assertWrapped(row.titleLabel)
        XCTAssertGreaterThan(row.bounds.height, EffectiveStyle.minRowHeight + 10)
        assertVerticallyCentered(row.iconImageView, in: row)
        assertVerticallyCentered(row.accessoryHolder, in: row)
        XCTAssertEqual(row.iconImageView.bounds.width, 24, accuracy: 0.5)
        assertAccessoryKeepsWidth(row)
    }

    /// 値のない行は比率の値を使わず、折り返す位置も行の高さも変わらない。
    func test_値のない行の折り返す位置は比率で変わらない() {
        let cell = CommandCell(title: Self.veryLongTitle)
        let narrow = standaloneRow(cell, theme: makeTheme(ratio: 0.3))
        let wide = standaloneRow(cell, theme: makeTheme(ratio: 0.7))

        for row in [narrow, wide] {
            XCTAssertEqual(row.titleLabel.bounds.width, row.contentStack.bounds.width, accuracy: 0.5)
            assertWrapped(row.titleLabel)
        }
        XCTAssertEqual(lineCount(narrow.titleLabel), lineCount(wide.titleLabel))
        XCTAssertEqual(narrow.bounds.height, wide.bounds.height, accuracy: 0.01)
    }

    /// 共通の行を使う組み込みの Cell は、どれも title を最後まで描く。
    func test_すべての組み込みのCellで長いtitleが全文描かれる() {
        let title = Self.veryLongTitle
        let items = [PickerItem(text: "毎日")]
        let cells: [any KsCell] = [
            LabelCell(title: title),
            CommandCell(title: title),
            ButtonCell(title: title),
            SwitchCell(title: title),
            CheckboxCell(title: title),
            RadioCell(title: title, groupId: "g", value: "a", selectedValue: "a"),
            SimpleCheckCell(title: title),
            PickerCell(title: title, items: items, selectedIndex: 0),
            NumberPickerCell(title: title, value: 3),
            TimePickerCell(title: title, time: Date(timeIntervalSince1970: 0)),
            DatePickerCell(title: title, date: Date(timeIntervalSince1970: 0)),
            EntryCell(title: title, text: "入力"),
        ]
        for cell in cells {
            let row = standaloneRow(cell, theme: makeTheme(ratio: 0.6))
            assertWrapped(row.titleLabel, "\(type(of: cell))")
            assertHeightFitsContent(row)
            assertVerticallyCentered(row.accessoryHolder, in: row, "\(type(of: cell))")
            if !(cell is EntryCell) && valueLabel(row) == nil {
                XCTAssertEqual(
                    row.titleLabel.preferredMaxLayoutWidth, row.contentStack.bounds.width, accuracy: 0.5,
                    "\(type(of: cell)) 折り返しを測った幅が、実際の主行の幅と同じ"
                )
            }
        }
    }

    /// 折り返した各行が `titleAlignment` のとおりにそろう。
    func test_ボタンの行では折り返した各行がtitleAlignmentにそろう() {
        for alignment in [CellTitleAlignment.start, .center, .end] {
            let row = standaloneRow(
                ButtonCell(title: Self.longTitle, titleAlignment: alignment),
                theme: makeTheme(ratio: 0.7)
            )
            let title = row.titleLabel
            XCTAssertEqual(title.bounds.width, row.contentStack.bounds.width, accuracy: 0.5)
            assertWrapped(title, "\(alignment)")
            assertEachLine(of: title, isAlignedTo: ButtonCellView.textAlignment(for: alignment))
        }
    }

    /// 折り返した title の下に description が重ならずに続く。
    func test_折り返したtitleの下にdescriptionが続く() {
        let row = standaloneRow(
            SwitchCell(title: Self.veryLongTitle, description: Self.longValue + Self.longValue),
            theme: makeTheme(ratio: 0.7)
        )

        assertWrapped(row.titleLabel)
        assertFullyDrawn(row.descriptionLabel)
        let titleFrame = row.titleLabel.convert(row.titleLabel.bounds, to: row)
        let descriptionFrame = row.descriptionLabel.convert(row.descriptionLabel.bounds, to: row)
        XCTAssertGreaterThanOrEqual(descriptionFrame.minY, titleFrame.maxY)
        XCTAssertLessThanOrEqual(descriptionFrame.maxY, row.bounds.maxY)
    }

    /// 空文字の値は値のない行として、主行の全幅で折り返す。
    func test_空文字のvalueTextの行は値のない行として折り返す() {
        let row = standaloneRow(
            LabelCell(title: Self.veryLongTitle, valueText: ""),
            theme: makeTheme(ratio: 0.3)
        )
        XCTAssertEqual(row.titleLabel.bounds.width, row.contentStack.bounds.width, accuracy: 0.5)
        assertWrapped(row.titleLabel)
    }

    // MARK: - valueText のある行

    /// 1 行に並ぶ行は比率を使わず、幅も高さも指定しないときと同じになる。
    func test_1行に並ぶ行は指定しないときと同じ配分になる() throws {
        let cell = LabelCell(title: "学習のお知らせを受け取る", valueText: "オン")
        let plain = standaloneRow(cell, theme: makeTheme(ratio: nil))
        let plainValue = try XCTUnwrap(valueLabel(plain))
        XCTAssertGreaterThan(
            naturalWidth(plain.titleLabel), availableWidth(plain) * 0.3,
            "0.3 の取り分を超える title でないと、比率を使わないことの検証にならない"
        )

        for ratio in [0.3, 0.9] {
            let row = standaloneRow(cell, theme: makeTheme(ratio: ratio))
            let value = try XCTUnwrap(valueLabel(row))
            for label in [row.titleLabel, value] {
                XCTAssertEqual(lineCount(label), 1, "比率 \(ratio)")
                assertFullyDrawn(label, "比率 \(ratio)")
            }
            XCTAssertEqual(row.titleLabel.frame, plain.titleLabel.frame, "比率 \(ratio)")
            XCTAssertEqual(value.frame, plainValue.frame, "比率 \(ratio)")
            XCTAssertEqual(row.bounds.height, plain.bounds.height, accuracy: 0.01)
        }
    }

    /// 1 行に並ぶ行の値は、指定しないときと同じ画素に描く。
    func test_1行に並ぶ行の値は指定しないときと同じ位置に描かれる() throws {
        for text in ["オン", "Wi-Fi", "1,234.5 km", "12:30", "末尾の空白  "] {
            for width in [320.0, 333.0, 390.0] {
                let cell = LabelCell(title: "通信", valueText: text)
                let plain = try XCTUnwrap(valueLabel(standaloneRow(cell, theme: makeTheme(ratio: nil), width: width)))
                let value = try XCTUnwrap(valueLabel(standaloneRow(cell, theme: makeTheme(ratio: 0.7), width: width)))
                XCTAssertEqual(value.bounds.size, plain.bounds.size, "\(text) 幅 \(width)")
                XCTAssertEqual(drawnImage(value), drawnImage(plain), "\(text) 幅 \(width)")
            }
        }
    }

    /// どちらも長い行は、分ける幅を比率で分けて両方を折り返す。
    func test_どちらも長い行は比率で分けて折り返す() throws {
        for ratio in [0.3, 0.7] {
            let row = standaloneRow(
                CommandCell(title: Self.veryLongTitle, valueText: Self.longValue, icon: .systemName("wifi")),
                theme: makeTheme(ratio: ratio)
            )
            let value = try XCTUnwrap(valueLabel(row))

            XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * ratio, accuracy: 0.5)
            XCTAssertEqual(value.bounds.width, availableWidth(row) * (1 - ratio), accuracy: 0.5)
            assertWrapped(row.titleLabel, "比率 \(ratio)")
            assertWrapped(value, "比率 \(ratio)")
            XCTAssertEqual(row.titleLabel.frame.midY, value.frame.midY, accuracy: 0.5, "互いの縦の中央でそろう")
            XCTAssertEqual(value.frame.maxX, row.contentStack.bounds.maxX, accuracy: 0.5)
            assertVerticallyCentered(row.iconImageView, in: row)
            assertVerticallyCentered(row.accessoryHolder, in: row)
        }
    }

    /// 折り返した値は、行の始まりがそろい、最も長い行が trailing の端に届く。
    func test_折り返した値は行の始まりがそろいかたまりがtrailing側に寄る() throws {
        let row = standaloneRow(
            LabelCell(title: Self.veryLongTitle, valueText: Self.longWordsValue),
            theme: makeTheme(ratio: 0.6)
        )
        let value = try XCTUnwrap(valueLabel(row))
        assertWrapped(value)
        assertBlock(of: value, startsAtLeft: true)
    }

    /// 空白の位置で折れる値も、見える文字が trailing の端に届く。行末の空白の分だけ離れない。
    func test_空白で折れる値も見える文字がtrailingの端に届く() throws {
        var sawTrailingSpace = false
        // 右端との比較に字形の右の空きが混ざらないよう、行が欧文の文字で終わる値を使う。
        for text in ["日, 月, 火, 水, 木, 金", "Use device settings"] {
            for width in stride(from: 300.0, through: 400.0, by: 10) {
                let row = standaloneRow(
                    CommandCell(title: Self.veryLongTitle, valueText: text), theme: makeTheme(ratio: 0.7), width: width
                )
                let value = try XCTUnwrap(valueLabel(row) as? WrappedValueLabel)
                assertWrapped(value, "\(text) 幅 \(width)")
                sawTrailingSpace = sawTrailingSpace || lineFragments(value).dropLast().contains {
                    (text as NSString).substring(with: $0.range).hasSuffix(" ")
                }
                let end = try XCTUnwrap(inkExtents(value).map(\.maxX).max())
                // 右揃えで描いたときの、見える文字の右端と比べる。
                value.blockEdge = nil
                let expected = try XCTUnwrap(inkExtents(value).map(\.maxX).max())
                XCTAssertEqual(end, expected, accuracy: 1, "\(text) 幅 \(width)")
            }
        }
        XCTAssertTrue(sawTrailingSpace, "前提: 行末に空白が残る折れ方がある")
    }

    /// 韓国語は単語の途中で折らない。行の分かれ方が label と食い違うと、行末の空白の分が残る。
    func test_韓国語の値も見える文字がtrailingの端に届く() throws {
        for width in stride(from: 300.0, through: 400.0, by: 10) {
            let row = standaloneRow(
                CommandCell(title: Self.veryLongTitle, valueText: "기기 설정을 그대로 사용하기"),
                theme: makeTheme(ratio: 0.7), width: width
            )
            let value = try XCTUnwrap(valueLabel(row) as? WrappedValueLabel)
            let end = try XCTUnwrap(inkExtents(value).map(\.maxX).max())
            value.blockEdge = nil
            let expected = try XCTUnwrap(inkExtents(value).map(\.maxX).max())
            // 空白の幅 (16pt の書体で約 4pt) より小さく、ハングルの字形の右の空きより大きい差まで許す。
            XCTAssertEqual(end, expected, accuracy: 2, "幅 \(width)")
        }
    }

    /// 1 行に収まる値は、並ぶ行でも title を折り返した行でも trailing の端に付く。
    func test_1行の値はtrailingの端に付く() throws {
        for title in ["通信", Self.veryLongTitle] {
            let row = standaloneRow(LabelCell(title: title, valueText: "オン"), theme: makeTheme(ratio: 0.5))
            let value = try XCTUnwrap(valueLabel(row))
            let line = try XCTUnwrap(inkExtents(value).first)
            XCTAssertEqual(value.frame.maxX, row.contentStack.bounds.maxX, accuracy: 0.5)
            XCTAssertLessThanOrEqual(value.bounds.width - line.maxX, value.font.pointSize * 0.4)
        }
    }

    /// 右から左へ並べる画面では、行の始まりが右、trailing の端が左になる。
    func test_右から左へ並べる画面では折り返した値の向きが逆になる() throws {
        let row = standaloneRow(
            LabelCell(title: Self.veryLongTitle, valueText: Self.longWordsValue),
            theme: makeTheme(ratio: 0.6)
        )
        row.contentStack.semanticContentAttribute = .forceRightToLeft
        row.setNeedsLayout()
        selfSize(row, width: 320)

        let value = try XCTUnwrap(valueLabel(row))
        XCTAssertLessThan(value.frame.minX, row.titleLabel.frame.minX, "前提: 値の列が左にある")
        assertWrapped(value)
        assertBlock(of: value, startsAtLeft: false)
    }

    /// 値が取り分より短い行では、余った幅を title が使う。
    func test_値が短い行では余った幅をtitleが使う() throws {
        let row = standaloneRow(
            LabelCell(title: Self.veryLongTitle, valueText: "オン"),
            theme: makeTheme(ratio: 0.5)
        )
        let value = try XCTUnwrap(valueLabel(row))

        XCTAssertEqual(value.bounds.width, naturalWidth(value), accuracy: 0.5)
        XCTAssertEqual(lineCount(value), 1)
        assertFullyDrawn(value)
        XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) - naturalWidth(value), accuracy: 0.5)
        assertWrapped(row.titleLabel)
    }

    /// title が取り分より短い行では、余った幅を値が使う。
    func test_titleが短い行では余った幅を値が使う() throws {
        let row = standaloneRow(
            LabelCell(title: "通信", valueText: Self.longValue + Self.longValue),
            theme: makeTheme(ratio: 0.7)
        )
        let value = try XCTUnwrap(valueLabel(row))

        XCTAssertEqual(row.titleLabel.bounds.width, naturalWidth(row.titleLabel), accuracy: 0.5)
        XCTAssertEqual(lineCount(row.titleLabel), 1)
        assertFullyDrawn(row.titleLabel)
        XCTAssertEqual(value.bounds.width, availableWidth(row) - naturalWidth(row.titleLabel), accuracy: 0.5)
        assertWrapped(value)
    }

    /// 0・1・範囲の外の比率でも、狭い側に分ける幅の 1 割が残る。
    func test_端の比率でもtitleと値のどちらも消えない() throws {
        for (ratio, titleShare) in [(0.0, 0.1), (-5.0, 0.1), (1.0, 0.9), (7.0, 0.9)] {
            let row = standaloneRow(
                LabelCell(title: Self.veryLongTitle, valueText: Self.longValue),
                theme: makeTheme(ratio: ratio)
            )
            let value = try XCTUnwrap(valueLabel(row))
            XCTAssertEqual(
                row.titleLabel.bounds.width, availableWidth(row) * titleShare, accuracy: 0.5, "比率 \(ratio)"
            )
            XCTAssertEqual(
                value.bounds.width, availableWidth(row) * (1 - titleShare), accuracy: 0.5, "比率 \(ratio)"
            )
            assertWrapped(row.titleLabel, "比率 \(ratio)")
            assertWrapped(value, "比率 \(ratio)")
        }
    }

    /// 改行を含む title は、幅に余裕があっても改行の位置で行を分ける。
    func test_改行を含むtitleは幅に余裕があっても行を分ける() throws {
        let row = standaloneRow(
            LabelCell(title: "学習の\nお知らせ", valueText: "オン"),
            theme: makeTheme(ratio: 0.7)
        )
        let value = try XCTUnwrap(valueLabel(row))

        XCTAssertEqual(lineCount(row.titleLabel), 2)
        assertFullyDrawn(row.titleLabel)
        XCTAssertEqual(lineCount(value), 1)
        assertFullyDrawn(value)
        XCTAssertEqual(row.titleLabel.frame.midY, value.frame.midY, accuracy: 0.5)
    }

    /// 選択中の項目や時刻から作られた値も、`valueText` と同じに分かれる。
    func test_Picker系のCellの自動の値も分かれる() throws {
        let cells: [any KsCell] = [
            PickerCell(title: Self.veryLongTitle, items: [PickerItem(text: Self.longValue)], selectedIndex: 0),
            TimePickerCell(
                title: Self.veryLongTitle,
                time: Date(timeIntervalSince1970: 0),
                format: "yyyy年MM月dd日 HH時mm分ss秒 yyyy年MM月dd日"
            ),
        ]
        for cell in cells {
            let row = standaloneRow(cell, theme: makeTheme(ratio: 0.6))
            let value = try XCTUnwrap(valueLabel(row))
            XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * 0.6, accuracy: 0.5)
            assertWrapped(row.titleLabel, "\(type(of: cell))")
            assertWrapped(value, "\(type(of: cell))")
            assertVerticallyCentered(row.accessoryHolder, in: row, "\(type(of: cell))")
        }
    }

    /// 分け方は Cell の種類ではなく値の有無で決まり、スイッチの幅は縮まない。
    func test_値を持つスイッチの行は値のある行として分かれる() throws {
        let row = standaloneRow(
            SwitchCell(title: Self.veryLongTitle, valueText: Self.longValue, isOn: true),
            theme: makeTheme(ratio: 0.7)
        )
        let value = try XCTUnwrap(valueLabel(row))
        XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * 0.7, accuracy: 0.5)
        assertWrapped(row.titleLabel)
        assertWrapped(value)
        assertAccessoryKeepsWidth(row)
    }

    /// 分ける幅が 1 文字より狭い行や、icon とアクセサリだけで埋まる行でも、測り直しが終わり、
    /// icon とアクセサリの幅は指定しないときと変わらない。
    func test_主行が極端に狭い行でも測り直しが終わる() {
        let cell = SwitchCell(
            title: "長い題名の行", valueText: "長い値の行", icon: .systemName("bell"), isOn: true
        )
        for width in [CGFloat(1), 60, 100, 146, 150, 160] {
            let row = standaloneRow(cell, theme: makeTheme(ratio: 0.7), width: width)
            let plain = standaloneRow(cell, theme: makeTheme(ratio: nil), width: width)
            XCTAssertGreaterThanOrEqual(row.titleLabel.bounds.width, 0)
            XCTAssertTrue(row.bounds.height.isFinite)
            XCTAssertEqual(row.iconImageView.bounds.width, plain.iconImageView.bounds.width, accuracy: 0.5)
            XCTAssertEqual(row.accessoryHolder.bounds.width, plain.accessoryHolder.bounds.width, accuracy: 0.5)
        }
    }

    // MARK: - 入力欄の行

    /// 長い title は比率の上限で折り返し、残りの幅を入力欄が使う。
    func test_入力欄の行ではtitleの上限が比率になり入力欄の幅が残る() throws {
        let row = standaloneRow(
            EntryCell(title: Self.veryLongTitle, text: "入力"), theme: makeTheme(ratio: 0.7)
        )
        let field = try XCTUnwrap(row.contentStack.arrangedSubviews.last)

        XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * 0.7, accuracy: 0.5)
        XCTAssertEqual(field.bounds.width, availableWidth(row) * 0.3, accuracy: 0.5)
        assertWrapped(row.titleLabel)
        XCTAssertEqual(row.titleLabel.frame.midY, field.frame.midY, accuracy: 0.5)
    }

    /// 上限に収まる title は自然な幅で描き、改行があればその位置で行を分ける。
    func test_入力欄の行では上限に収まるtitleが自然な幅になる() throws {
        for (title, lines) in [("名前", 1), ("お名前と\nふりがな", 2)] {
            let row = standaloneRow(EntryCell(title: title, text: "入力"), theme: makeTheme(ratio: 0.7))
            let field = try XCTUnwrap(row.contentStack.arrangedSubviews.last)
            let natural = naturalWidth(row.titleLabel)
            XCTAssertEqual(row.titleLabel.bounds.width, natural, accuracy: 0.5)
            XCTAssertEqual(field.bounds.width, availableWidth(row) - natural, accuracy: 0.5)
            XCTAssertEqual(lineCount(row.titleLabel), lines)
            assertFullyDrawn(row.titleLabel)
        }
    }

    /// 入力と書き戻しによる描き直しで、title の折り返しと行の高さは変わらず、フォーカスも残る。
    func test_入力してもtitleの折り返しとフォーカスは変わらない() throws {
        let id = UUID()
        let store = SettingsRootStore(
            initialRoot: SettingsRoot(sections: [Section(cells: [
                EntryCell(id: id, title: Self.longTitle, text: ""),
            ])]),
            initialTheme: makeTheme(ratio: 0.6)
        )
        let host = Host(controller: KsSettingsViewController(store: store))
        defer { host.close() }
        let row = try XCTUnwrap(host.row(0) as? EntryCellView)
        assertWrapped(row.titleLabel)
        let before = RowGeometry(row)
        XCTAssertTrue(row._textField.becomeFirstResponder(), "入力欄にフォーカスが当たる")

        let typed = String(repeating: "とても長い入力", count: 20)
        row._simulateTextInput(typed)
        store.replaceCell(
            cellID: KsCellID(id: id),
            new: EntryCell(id: id, title: Self.longTitle, text: typed, placeholder: "描き直しの印")
        )
        awaitEqual("書き戻しの描き直し", expected: "描き直しの印", in: host.collectionView) {
            row._textField.placeholder
        }

        XCTAssertTrue(host.row(0) === row, "同じ行が描き直される")
        let after = RowGeometry(row)
        XCTAssertEqual(after.inlineFrames.first, before.inlineFrames.first, "title の幅と行数")
        XCTAssertEqual(after.rowHeight, before.rowHeight)
        XCTAssertEqual(row._textField.text, typed)
        XCTAssertTrue(row._textField.isFirstResponder, "フォーカスは入力欄に残る")
    }

    // MARK: - 表示中の行の追随

    /// 文字を大きくした Theme に替えると、1 行に収まらなくなった title が折り返し、行が伸びる。
    func test_表示中に文字を大きくすると行が伸びる() {
        let root = SettingsRoot(sections: [Section(cells: [
            SwitchCell(title: "学習のお知らせを受け取る", isOn: true),
            LabelCell(title: "学習のお知らせ", valueText: "毎日 19:00"),
        ])])
        let host = Host(root: root, theme: makeTheme(ratio: 0.6))
        defer { host.close() }
        for item in 0..<2 {
            XCTAssertEqual(lineCount(host.row(item).titleLabel), 1)
            XCTAssertEqual(host.row(item).bounds.height, EffectiveStyle.minRowHeight, accuracy: 0.5)
        }

        host.controller.applyTheme(makeTheme(ratio: 0.6, fontSize: 40))
        host.awaitRows("文字を大きくした Theme の反映") { $0.bounds.height > EffectiveStyle.minRowHeight + 10 }

        for item in 0..<2 {
            let row = host.row(item)
            assertWrapped(row.titleLabel)
            if let value = valueLabel(row) { assertFullyDrawn(value) }
            assertHeightFitsContent(row)
        }
    }

    /// 比率だけを替えると分け方が変わり、未指定に替えると指定しないときと同じ描画に戻る。
    func test_表示中に比率を替えて外すと元の描画に戻る() throws {
        let root = SettingsRoot(sections: [Section(cells: [
            LabelCell(title: Self.longTitle, valueText: Self.longValue),
            SwitchCell(title: Self.longTitle, isOn: true),
            EntryCell(title: Self.longTitle, text: "入力"),
            LabelCell(title: "通知", valueText: "オン"),
        ])])
        let plainHost = Host(root: root, theme: makeTheme(ratio: nil))
        defer { plainHost.close() }
        let host = Host(root: root, theme: makeTheme(ratio: 0.7))
        defer { host.close() }
        assertWrapped(host.row(0).titleLabel)

        host.controller.applyTheme(makeTheme(ratio: 0.3))
        awaitCondition(
            "比率の変更の反映",
            in: host.collectionView,
            actual: { "title の幅 \(host.row(0).titleLabel.bounds.width)" },
            until: { abs(host.row(0).titleLabel.bounds.width - self.availableWidth(host.row(0)) * 0.3) <= 0.5 }
        )
        assertWrapped(host.row(0).titleLabel)
        assertWrapped(try XCTUnwrap(valueLabel(host.row(0))))
        assertHeightFitsContent(host.row(0))

        host.controller.applyTheme(makeTheme(ratio: nil))
        host.awaitRows("比率を外した Theme の反映") {
            abs($0.bounds.height - EffectiveStyle.minRowHeight) <= 0.5
        }
        for item in 0..<4 {
            XCTAssertEqual(host.row(item).titleLabel.numberOfLines, 1)
            XCTAssertEqual(host.row(item).titleLabel.lineBreakMode, .byTruncatingTail)
            XCTAssertEqual(RowGeometry(host.row(item)), RowGeometry(plainHost.row(item)), "行 \(item)")
        }
    }

    /// 同じ ID の行の値を長く・短く・なしに変えると、そのつど初めて描いたときと同じ形になる。
    func test_表示中の行の値が変わると幅と高さが合い直す() {
        let id = UUID()
        let theme = makeTheme(ratio: 0.5)
        func cell(_ value: String?) -> LabelCell {
            LabelCell(id: id, title: "同期に使う接続", valueText: value)
        }
        func root(_ value: String?) -> SettingsRoot {
            SettingsRoot(sections: [Section(cells: [cell(value)])])
        }
        let store = SettingsRootStore(initialRoot: root("Wi-Fi"), initialTheme: theme)
        let host = Host(controller: KsSettingsViewController(store: store))
        defer { host.close() }

        for value in [Self.longValue + Self.longValue, "Wi-Fi", Self.longValue, nil, "Wi-Fi"] as [String?] {
            let fresh = Host(root: root(value), theme: theme)
            defer { fresh.close() }
            let expected = RowGeometry(fresh.row(0))

            store.replaceCell(cellID: KsCellID(id: id), new: cell(value))
            awaitCondition(
                "値 \(value ?? "なし") の反映",
                in: host.collectionView,
                actual: { "\(RowGeometry(host.row(0))) / 期待 \(expected)" },
                until: { self.valueLabel(host.row(0))?.text == value && RowGeometry(host.row(0)) == expected }
            )
            assertFullyDrawn(host.row(0).titleLabel)
            if let label = valueLabel(host.row(0)) { assertFullyDrawn(label) }
            if value?.count ?? 0 > 20 {
                XCTAssertGreaterThan(host.row(0).bounds.height, EffectiveStyle.minRowHeight + 10)
            }
        }
    }

    /// Cell 級アクセサリの有無が変わっても、主行の幅に合わせて分け直す。
    func test_同じ行でアクセサリの有無が変わると分け直す() throws {
        let row = LabelCellView(frame: CGRect(x: 0, y: 0, width: 320, height: 48))
        let theme = makeTheme(ratio: 0.7)
        var widths: [CGFloat] = []
        for accessory in [nil, UISwitch(), nil] {
            applyCellBaseLayout(
                row,
                title: Self.longTitle,
                description: nil,
                icon: nil,
                hintText: nil,
                effective: EffectiveStyle(theme: theme, cellStyle: CellStyle()),
                theme: theme,
                isEnabled: true,
                valueLabelText: Self.longValue,
                accessoryView: accessory
            )
            selfSize(row, width: 320)
            XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * 0.7, accuracy: 0.5)
            assertWrapped(row.titleLabel)
            assertWrapped(try XCTUnwrap(valueLabel(row)))
            widths.append(row.titleLabel.bounds.width)
        }
        XCTAssertLessThan(widths[1], widths[0] - 10)
        XCTAssertEqual(widths[2], widths[0], accuracy: 0.01)
    }

    /// 画面の幅を広げると 1 行に縮み、戻すと元の行数と高さに戻る。
    func test_表示中に幅が変わると折り返しと高さが合い直す() {
        let root = SettingsRoot(sections: [Section(cells: [
            SwitchCell(title: Self.longTitle, isOn: true),
            LabelCell(title: Self.longTitle, valueText: "毎日 19:00"),
        ])])
        let host = Host(root: root, theme: makeTheme(ratio: 0.6))
        defer { host.close() }
        let before = (0..<2).map { RowGeometry(host.row($0)) }
        for item in 0..<2 {
            assertWrapped(host.row(item).titleLabel)
            XCTAssertGreaterThan(host.row(item).bounds.height, EffectiveStyle.minRowHeight + 10)
        }

        host.setWidth(1200)
        host.awaitRows("広げた幅の反映") {
            $0.bounds.width == 1200 && abs($0.bounds.height - EffectiveStyle.minRowHeight) <= 0.5
        }
        for item in 0..<2 {
            XCTAssertEqual(lineCount(host.row(item).titleLabel), 1)
            assertFullyDrawn(host.row(item).titleLabel)
        }

        host.setWidth(Host.defaultWidth)
        awaitEqual("戻した幅の反映", expected: before, in: host.collectionView) {
            (0..<2).map { RowGeometry(host.row($0)) }
        }
    }

    /// 横向きの画面のように contentView がセーフエリアで狭まる行でも、狭まった幅で分けて全文が入る。
    func test_セーフエリアで狭まる行でも全文が入る() throws {
        let controller = KsSettingsViewController(
            root: SettingsRoot(sections: [Section(cells: [
                SwitchCell(title: Self.veryLongTitle, icon: .systemName("bell"), isOn: true),
                CommandCell(title: Self.longTitle, valueText: Self.longValue),
            ])]),
            theme: makeTheme(ratio: 0.7)
        )
        controller.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 50)
        let host = Host(controller: controller)
        defer { host.close() }
        awaitCondition(
            "セーフエリアを除いた幅で測った高さの反映",
            in: host.collectionView,
            actual: { "\((0..<2).map { RowGeometry(host.row($0)) })" },
            until: {
                (0..<2).allSatisfy { item in
                    let row = host.row(item)
                    return row.contentView.bounds.width == row.bounds.width - 100 && self.isFullyDrawn(row.titleLabel)
                }
            }
        )

        XCTAssertEqual(host.row(0).titleLabel.bounds.width, host.row(0).contentStack.bounds.width, accuracy: 0.5)
        let row = host.row(1)
        XCTAssertEqual(row.titleLabel.bounds.width, availableWidth(row) * 0.7, accuracy: 0.5)
        assertFullyDrawn(try XCTUnwrap(valueLabel(row)))
        for item in 0..<2 {
            assertFullyDrawn(host.row(item).titleLabel)
            assertHeightFitsContent(host.row(item))
        }
    }

    /// 比率を指定しない行でも、title と、狭まった幅で折り返した description の全文が行に入る。
    func test_未指定でもセーフエリアで狭まる行のtitleとdescriptionの全文が入る() {
        let text = Self.veryLongTitle
        let items = [PickerItem(text: "毎日")]
        let cells: [any KsCell] = [
            LabelCell(title: "通知", description: text, valueText: "オン", icon: .systemName("bell")),
            CommandCell(title: "通知", description: text),
            SwitchCell(title: "通知", description: text),
            CheckboxCell(title: "通知", description: text),
            RadioCell(title: "通知", description: text, groupId: "g", value: "a", selectedValue: "a"),
            SimpleCheckCell(title: "通知", description: text),
            PickerCell(title: "通知", description: text, items: items, selectedIndex: 0),
            NumberPickerCell(title: "通知", description: text, value: 3),
            TimePickerCell(title: "通知", description: text, time: Date(timeIntervalSince1970: 0)),
            DatePickerCell(title: "通知", description: text, date: Date(timeIntervalSince1970: 0)),
            EntryCell(title: "通知", description: text, text: "入力"),
        ]
        let controller = KsSettingsViewController(
            root: SettingsRoot(sections: [Section(cells: cells)]), theme: makeTheme(ratio: nil)
        )
        controller.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 50)
        let host = Host(controller: controller, height: 2400)
        defer { host.close() }

        /// 高さの足りない行では、description の末尾のほかに title が潰れることもある。
        func fits(_ row: KsListCellBase) -> Bool {
            let height = row.contentStack.bounds.height + row.stackV.spacing
                + textSize(row.descriptionLabel, width: row.descriptionLabel.bounds.width).height + 12
            return isFullyDrawn(row.titleLabel) && isFullyDrawn(row.descriptionLabel)
                && abs(row.bounds.height - height) <= 1
        }
        host.awaitRows("セーフエリアを除いた幅で測った高さの反映") {
            $0.contentView.bounds.width == $0.bounds.width - 100 && fits($0)
        }
        XCTAssertEqual(host.visibleRows().count, cells.count, "すべての行を確かめている")
        for (item, row) in host.visibleRows() {
            assertFullyDrawn(row.titleLabel, "\(type(of: cells[item]))")
            assertFullyDrawn(row.descriptionLabel, "\(type(of: cells[item]))")
            XCTAssertGreaterThan(lineCount(row.descriptionLabel), 2, "折り返している")
        }
    }

    /// 測り直しの求めは、測ったときと並べるときの幅が違うときだけ、幅の変化 1 回につき 1 回。
    func test_行の測り直しは幅が変わったときに1回だけ求める() {
        for ratio in [nil, 0.7] as [Double?] {
            let row = RemeasureCountingRow(frame: CGRect(x: 0, y: 0, width: 320, height: 48))
            let theme = makeTheme(ratio: ratio)
            applyCellBaseLayout(
                row, title: "通知", description: Self.longTitle, icon: nil, hintText: nil,
                effective: EffectiveStyle(theme: theme, cellStyle: CellStyle()), theme: theme, isEnabled: true
            )
            let attributes = UICollectionViewLayoutAttributes(forCellWith: IndexPath(item: 0, section: 0))
            attributes.frame = row.frame

            /// 並べ直しを 3 回くり返す間に、測り直しを求めた回数。
            func requests() -> Int {
                row.requestCount = 0
                for _ in 0..<3 { layoutNow(row) }
                return row.requestCount
            }

            _ = row.preferredLayoutAttributesFitting(attributes)
            XCTAssertEqual(requests(), 0, "測ったときと同じ幅 (比率 \(String(describing: ratio)))")
            row.horizontalSafeArea = 50
            XCTAssertEqual(requests(), 1, "測った後に狭まった")
            _ = row.preferredLayoutAttributesFitting(attributes)
            XCTAssertEqual(requests(), 0, "狭まった幅で測り直した後")
            row.horizontalSafeArea = 0
            XCTAssertEqual(requests(), 1, "測った後に広がった")
        }
    }

    // MARK: - 再利用

    /// 一覧を端まで送って戻しても、どの行も自分の内容に合った形で描かれる。
    func test_再利用された行に前の折り返しが残らない() {
        let theme = makeTheme(ratio: 0.6)
        // 同じ型の Cell だけを並べ、違う形の行どうしで View を使い回させる。
        let kinds: [(title: String, value: String?)] = [
            (Self.longTitle, Self.longValue), ("通知", "オン"), (Self.veryLongTitle, nil),
            ("通知", Self.longValue), (Self.longTitle, "オン"), ("通知", nil),
        ]
        let cells = (0..<60).map { index -> any KsCell in
            let kind = kinds[index % kinds.count]
            return LabelCell(title: kind.title, valueText: kind.value)
        }
        let expected = kinds.map { kind -> RowGeometry in
            let fresh = Host(
                root: SettingsRoot(sections: [Section(cells: [LabelCell(title: kind.title, valueText: kind.value)])]),
                theme: theme
            )
            defer { fresh.close() }
            return RowGeometry(fresh.row(0))
        }
        let host = Host(root: SettingsRoot(sections: [Section(cells: cells)]), theme: theme, height: 500)
        defer { host.close() }
        let initialViews = Set(host.visibleRows().map { ObjectIdentifier($0.row) })
        var drawnItemsByView: [ObjectIdentifier: Set<Int>] = [:]

        func check(_ step: String) {
            awaitCondition(
                "\(step): 見えている行が自分の内容の形になる",
                in: host.collectionView,
                actual: { host.visibleRows().map { "\($0.item): \(RowGeometry($0.row))" }.joined(separator: "\n") },
                until: {
                    let rows = host.visibleRows()
                    return !rows.isEmpty && rows.allSatisfy { RowGeometry($0.row) == expected[$0.item % kinds.count] }
                }
            )
            for (item, row) in host.visibleRows() {
                assertFullyDrawn(row.titleLabel, "\(step) 行 \(item)")
                if let value = valueLabel(row) { assertFullyDrawn(value, "\(step) 行 \(item)") }
                drawnItemsByView[ObjectIdentifier(row), default: []].insert(item % kinds.count)
            }
        }

        check("先頭")
        for page in 1...12 {
            host.scroll(toY: CGFloat(page) * 400)
            check("送り \(page)")
        }
        host.scrollToEnd()
        check("端")
        host.scroll(toY: 0)
        check("先頭へ戻した後")

        XCTAssertTrue(
            initialViews.contains { (drawnItemsByView[$0]?.count ?? 0) > 1 },
            "違う形の行に使い回された View がないと、残りの検証にならない"
        )
    }

    /// 折り返した View を、比率を指定しない内容に使い回しても、指定しないときの形になる。
    func test_prepareForReuseの後は指定しないときの描画に戻る() throws {
        let wrapped = LabelCell(title: Self.longTitle, valueText: Self.longValue)
        let next = LabelCell(title: Self.longTitle, valueText: "オン")
        let row = LabelCellView(frame: CGRect(x: 0, y: 0, width: 320, height: 48))
        row.render(cell: wrapped, theme: makeTheme(ratio: 0.3))
        selfSize(row, width: 320)
        assertWrapped(row.titleLabel)

        row.prepareForReuse()
        XCTAssertEqual(row.titleLabel.numberOfLines, 1)
        XCTAssertEqual(row.titleLabel.preferredMaxLayoutWidth, 0)

        row.render(cell: next, theme: makeTheme(ratio: nil))
        selfSize(row, width: 320)
        XCTAssertEqual(RowGeometry(row), RowGeometry(standaloneRow(next, theme: makeTheme(ratio: nil))))
    }

    // MARK: - 固定の高さ

    /// 固定の高さの行は折り返しても伸びず、文字は行の中に収まる。
    func test_固定の高さの行は折り返しても伸びず隣の行へはみ出さない() throws {
        let root = SettingsRoot(sections: [Section(cells: [
            LabelCell(title: Self.veryLongTitle, valueText: Self.longValue + Self.longValue),
            SwitchCell(title: Self.veryLongTitle, isOn: true),
            LabelCell(title: "次の行"),
        ])])
        let theme = Theme(
            rowHeight: 60, hasUnevenRows: false, cellTitleFont: .systemFont(ofSize: 16), cellTitleWrapRatio: 0.7
        )
        let host = Host(root: root, theme: theme)
        defer { host.close() }

        for item in 0..<2 {
            let row = host.row(item)
            XCTAssertEqual(row.bounds.height, 60, accuracy: 0.01)
            XCTAssertEqual(row.titleLabel.numberOfLines, 0)
            XCTAssertGreaterThan(row.titleLabel.bounds.height, row.titleLabel.font.lineHeight * 1.5, "折り返している")
            for label in [row.titleLabel, valueLabel(row)].compactMap({ $0 }) {
                let frame = label.convert(label.bounds, to: row)
                XCTAssertGreaterThanOrEqual(frame.minY, 0)
                XCTAssertLessThanOrEqual(frame.maxY, row.bounds.maxY)
            }
            XCTAssertGreaterThanOrEqual(host.row(item + 1).frame.minY, row.frame.maxY - 0.01)
        }
    }

    // MARK: - Helper: 測り直しの求め

    /// 左右のセーフエリアを差し替えられ、行の高さの測り直しを求めた回数を数える行。
    private final class RemeasureCountingRow: KsListCellBase {
        var requestCount = 0
        var horizontalSafeArea: CGFloat = 0

        override var safeAreaInsets: UIEdgeInsets {
            UIEdgeInsets(top: 0, left: horizontalSafeArea, bottom: 0, right: horizontalSafeArea)
        }

        override func invalidateIntrinsicContentSize() {
            requestCount += 1
            super.invalidateIntrinsicContentSize()
        }
    }

    // MARK: - Helper: 行の用意

    private func makeTheme(ratio: Double?, fontSize: CGFloat = 16) -> Theme {
        return Theme(cellTitleFont: .systemFont(ofSize: fontSize), cellTitleWrapRatio: ratio)
    }

    /// 実際の Renderer で描き、指定幅で self-sizing させた行を返す。
    private func standaloneRow(_ cell: any KsCell, theme: Theme, width: CGFloat = 320) -> KsListCellBase {
        let registry = KsCellRegistry.shared
        registry.registerBasicCells()
        registry.registerInputCells()
        guard let type: NSObject.Type = registry.resolveRendererType(for: cell),
              let row = type.init() as? KsListCellBase else {
            fatalError("\(Swift.type(of: cell)) の Renderer が共通の行ではない")
        }
        row.frame = CGRect(x: 0, y: 0, width: width, height: 48)
        (row as? any KsCellRenderer)?.render(cell: cell, theme: theme)
        selfSize(row, width: width)
        return row
    }

    private func selfSize(_ row: KsListCellBase, width: CGFloat) {
        row.frame.size = row.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        row.layoutIfNeeded()
    }

    private func valueLabel(_ row: KsListCellBase) -> UILabel? {
        return row.contentStack.arrangedSubviews.dropFirst().first as? UILabel
    }

    /// 分ける幅（主行の幅から title と行内の値の間の余白を引いた幅）。
    private func availableWidth(_ row: KsListCellBase) -> CGFloat {
        return row.contentStack.bounds.width - row.contentStack.spacing
    }

    // MARK: - Helper: 文字の描画の判定

    /// 折り返さずに描いたときの幅。label の設定に依らず、文字とフォントから求める。
    private func naturalWidth(_ label: UILabel) -> CGFloat {
        return ceil(textSize(label, width: .greatestFiniteMagnitude).width * 3) / 3
    }

    private func textSize(_ label: UILabel, width: CGFloat) -> CGSize {
        return ((label.text ?? "") as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            attributes: [.font: label.font as Any],
            context: nil
        ).size
    }

    /// 文字を label の幅で組み、各行の文字の範囲と位置を得る。
    private func lineFragments(_ label: UILabel) -> [(range: NSRange, maxY: CGFloat)] {
        let storage = NSTextStorage(string: label.text ?? "", attributes: [.font: label.font as Any])
        let container = NSTextContainer(
            size: CGSize(width: label.bounds.width, height: .greatestFiniteMagnitude)
        )
        container.lineFragmentPadding = 0
        let manager = NSLayoutManager()
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        var lines: [(NSRange, CGFloat)] = []
        manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { rect, _, _, glyphs, _ in
            lines.append((manager.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil), rect.maxY))
        }
        return lines
    }

    private func lineCount(_ label: UILabel) -> Int {
        return lineFragments(label).count
    }

    /// 全文に必要な高さがあり、描画範囲に入る行が末尾の文字まで含むか。
    private func isFullyDrawn(_ label: UILabel) -> Bool {
        let needed = textSize(label, width: label.bounds.width).height
        guard label.bounds.width > 0, label.bounds.height >= needed - 0.5 else { return false }
        let drawn = lineFragments(label).filter { $0.maxY <= label.bounds.height + 0.5 }
        let drawnEnd = drawn.map { NSMaxRange($0.range) }.max() ?? 0
        return drawnEnd == ((label.text ?? "") as NSString).length
    }

    private func assertFullyDrawn(
        _ label: UILabel, _ what: String = "", file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertTrue(
            isFullyDrawn(label),
            """
            \(what) 「\(label.text ?? "")」の全文が描かれていない: 大きさ \(label.bounds.size) / \
            必要な高さ \(textSize(label, width: label.bounds.width).height)
            """,
            file: file, line: line
        )
        XCTAssertTrue(label.numberOfLines == 0 || lineCount(label) <= label.numberOfLines, file: file, line: line)
    }

    /// 2 行以上に折り返し、全文が描かれている。
    private func assertWrapped(
        _ label: UILabel, _ what: String = "", file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertGreaterThan(lineCount(label), 1, "\(what) 折り返している", file: file, line: line)
        XCTAssertEqual(label.numberOfLines, 0, "\(what) 行数の上限がない", file: file, line: line)
        assertFullyDrawn(label, what, file: file, line: line)
    }

    /// 実際に描いた画像で、各行の文字の左右の余白が揃え方のとおりかを確かめる。
    private func assertEachLine(
        of label: UILabel, isAlignedTo alignment: NSTextAlignment,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let lines = inkExtents(label)
        XCTAssertEqual(lines.count, lineCount(label), "描かれた行の数", file: file, line: line)
        // 字形の左右の空きの分を許す。
        let tolerance = label.font.pointSize * 0.4
        var sawSlack = false
        for (minX, maxX) in lines {
            let left = minX
            let right = label.bounds.width - maxX
            sawSlack = sawSlack || left + right > label.font.pointSize * 2
            switch alignment {
            case .left: XCTAssertLessThanOrEqual(left, tolerance, file: file, line: line)
            case .right: XCTAssertLessThanOrEqual(right, tolerance, file: file, line: line)
            default: XCTAssertEqual(left, right, accuracy: tolerance * 2, file: file, line: line)
            }
        }
        XCTAssertTrue(sawSlack, "余白のある行がないと揃え方の検証にならない", file: file, line: line)
    }

    /// 各行の始まりがそろい、最も長い行が反対側の端に届くことを、実際に描いた画像で確かめる。
    private func assertBlock(
        of label: UILabel, startsAtLeft: Bool,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let lines = inkExtents(label)
        XCTAssertEqual(lines.count, lineCount(label), "描かれた行の数", file: file, line: line)
        // 行の始まりから測った、文字の始まりと終わり。
        let width = label.bounds.width
        let extents = startsAtLeft ? lines : lines.map { (width - $0.maxX, width - $0.minX) }
        let starts = extents.map(\.0), ends = extents.map(\.1)
        guard let firstStart = starts.min(), let lastStart = starts.max(), let end = ends.max() else {
            return XCTFail("文字が描かれていない", file: file, line: line)
        }
        // 字形の左右の空きの分を許す。
        let tolerance = label.font.pointSize * 0.4
        XCTAssertLessThanOrEqual(lastStart - firstStart, tolerance, "行の始まり", file: file, line: line)
        XCTAssertLessThanOrEqual(width - end, tolerance, "trailing の端", file: file, line: line)
        XCTAssertGreaterThan(firstStart, tolerance, "前提: かたまりを寄せる余白がある", file: file, line: line)
    }

    /// label を画面と同じ細かさで描いた画像。
    private func drawnImage(_ label: UILabel) -> Data? {
        let renderer = UIGraphicsImageRenderer(bounds: label.bounds)
        return renderer.image { label.layer.render(in: $0.cgContext) }.pngData()
    }

    /// label を画像に描き、行ごとの文字の左端と右端を返す。
    private func inkExtents(_ label: UILabel) -> [(minX: CGFloat, maxX: CGFloat)] {
        let width = Int(ceil(label.bounds.width)), height = Int(ceil(label.bounds.height))
        var pixels = [UInt8](repeating: 0, count: width * height)
        pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue
            ) else { return }
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 1, y: -1)
            label.layer.render(in: context)
        }
        var extents: [(CGFloat, CGFloat)] = []
        var top = 0
        for fragment in lineFragments(label) {
            let bottom = min(height, Int(fragment.maxY.rounded()))
            var columns: [Int] = []
            for y in top..<max(top, bottom) {
                for x in 0..<width where pixels[y * width + x] > 60 { columns.append(x) }
            }
            top = bottom
            guard let minX = columns.min(), let maxX = columns.max() else { continue }
            extents.append((CGFloat(minX), CGFloat(maxX + 1)))
        }
        return extents
    }

    // MARK: - Helper: 行の形の判定

    private func assertVerticallyCentered(
        _ view: UIView, in row: KsListCellBase, _ what: String = "",
        file: StaticString = #filePath, line: UInt = #line
    ) {
        guard !view.isHidden else { return }
        XCTAssertEqual(
            view.convert(view.bounds, to: row).midY, row.bounds.midY, accuracy: 0.5,
            "\(what) 行の縦の中央にある", file: file, line: line
        )
    }

    private func assertAccessoryKeepsWidth(
        _ row: KsListCellBase, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard let accessory = row.accessoryHolder.arrangedSubviews.first else {
            return XCTFail("アクセサリがない", file: file, line: line)
        }
        XCTAssertEqual(
            accessory.bounds.width, accessory.intrinsicContentSize.width, accuracy: 2.5,
            "アクセサリの幅は縮まない", file: file, line: line
        )
        XCTAssertGreaterThan(accessory.bounds.width, 40, file: file, line: line)
    }

    /// 行の高さが、最低の高さか、内容に上下の余白を足した高さのどちらか高い方である。
    private func assertHeightFitsContent(
        _ row: KsListCellBase, file: StaticString = #filePath, line: UInt = #line
    ) {
        let content = row.contentStack.arrangedSubviews.compactMap { $0 as? UILabel }.map {
            $0.sizeThatFits(CGSize(width: $0.bounds.width, height: .greatestFiniteMagnitude)).height
        }.max() ?? 0
        XCTAssertEqual(
            row.bounds.height, max(EffectiveStyle.minRowHeight, content + 12), accuracy: 1,
            file: file, line: line
        )
    }

    /// 行の形。内容が同じ行どうしで、幅の分け方と高さを比べるために使う。
    private struct RowGeometry: Equatable, CustomStringConvertible {
        let rowHeight: CGFloat
        let inlineFrames: [CGRect]

        @MainActor
        init(_ row: KsListCellBase) {
            func rounded(_ value: CGFloat) -> CGFloat { (value * 10).rounded() / 10 }
            rowHeight = rounded(row.bounds.height)
            inlineFrames = row.contentStack.arrangedSubviews.map {
                CGRect(
                    x: rounded($0.frame.minX), y: rounded($0.frame.minY),
                    width: rounded($0.frame.width), height: rounded($0.frame.height)
                )
            }
        }

        var description: String { "高さ \(rowHeight) 主行 \(inlineFrames)" }
    }

    // MARK: - Helper: 一覧

    /// Controller を window に載せ、一覧の実際の経路で行を描かせる。
    @MainActor
    private final class Host {
        static let defaultWidth: CGFloat = 390

        let controller: KsSettingsViewController
        private let window: UIWindow

        convenience init(root: SettingsRoot, theme: Theme, height: CGFloat = 1200) {
            self.init(controller: KsSettingsViewController(root: root, theme: theme), height: height)
        }

        init(controller: KsSettingsViewController, height: CGFloat = 1200) {
            self.controller = controller
            window = UIWindow(frame: CGRect(x: 0, y: 0, width: Self.defaultWidth, height: height))
            window.rootViewController = controller
            window.makeKeyAndVisible()
            awaitInitialRender(controller)
        }

        var collectionView: UICollectionView { controller.internalCollectionView }

        func close() { window.isHidden = true }

        func row(_ item: Int) -> KsListCellBase {
            guard let row = collectionView.cellForItem(at: IndexPath(item: item, section: 0)) as? KsListCellBase else {
                fatalError("行 \(item) が表示されていない")
            }
            return row
        }

        /// 可視矩形にかかる行。
        func visibleRows() -> [(item: Int, row: KsListCellBase)] {
            return collectionView.visibleCells.compactMap { cell in
                guard let row = cell as? KsListCellBase, let indexPath = collectionView.indexPath(for: cell),
                      cell.frame.intersects(collectionView.bounds) else { return nil }
                return (indexPath.item, row)
            }
        }

        func awaitRows(_ what: String, until predicate: (KsListCellBase) -> Bool) {
            awaitCondition(
                what,
                in: collectionView,
                actual: { self.visibleRows().map { "\($0.item): \(RowGeometry($0.row))" }.joined(separator: "\n") },
                until: {
                    let rows = self.visibleRows()
                    return !rows.isEmpty && rows.allSatisfy { predicate($0.row) }
                }
            )
        }

        func setWidth(_ width: CGFloat) {
            window.frame.size.width = width
            window.layoutIfNeeded()
        }

        /// 一覧の中身の範囲で送る。
        func scroll(toY y: CGFloat) {
            let maxY = collectionView.contentSize.height - collectionView.bounds.height
            collectionView.contentOffset.y = min(y, max(0, maxY))
            collectionView.layoutIfNeeded()
        }

        func scrollToEnd() {
            let lastItem = collectionView.numberOfItems(inSection: 0) - 1
            collectionView.scrollToItem(at: IndexPath(item: lastItem, section: 0), at: .bottom, animated: false)
            collectionView.layoutIfNeeded()
        }
    }
}
#endif
