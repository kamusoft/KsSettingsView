// PickerSelectionScreenTests.swift
// KsSettingsViewUITests
//
// `PickerCell` 選択面（`PickerListViewController`）のスタイル継承・ナビゲーションバー適用・
// タイトル解決・アクセシビリティ状態・初期スクロールを検証する。

#if canImport(UIKit)
import XCTest
import UIKit
import KsSettingsViewTestSupport
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class PickerSelectionScreenTests: XCTestCase {

    // MARK: - テストヘルパ

    /// `PickerCellView.render` を経た**提示経路と同一の配線**で選択面 VC を組み立てる。
    /// VC を直接生成すると `render` からの配線漏れを検出できないため、スタイル系の検証はこの経路を使う。
    private func makeScreenViaWiring(
        cell: PickerCell,
        theme: Theme = Theme()
    ) throws -> PickerListViewController {
        let view = PickerCellView()
        view.render(cell: cell, theme: theme)
        return try XCTUnwrap(view._makeListViewControllerForTesting())
    }

    /// VC をレイアウトさせて行 View を実体化する（`viewDidLayoutSubviews` 経由の初期スクロールも発火する）。
    private func layout(_ vc: PickerListViewController, height: CGFloat = 600) {
        vc.loadViewIfNeeded()
        vc.view.frame = CGRect(x: 0, y: 0, width: 375, height: height)
        vc.view.layoutIfNeeded()
    }

    /// データソース経由で候補行を取得する。
    private func row(_ vc: PickerListViewController, _ index: Int) -> UITableViewCell {
        return vc.tableView(vc.tableView, cellForRowAt: IndexPath(row: index, section: 0))
    }

    private func singleCell(
        items: [String] = ["A", "B", "C"],
        selectedIndex: Int? = 1,
        style: CellStyle = CellStyle(),
        pageTitle: String? = nil,
        accentColor: UIColor? = nil,
        onSelectionChanged: (@Sendable (Int) -> Void)? = nil,
        onSelectionCompleted: (@Sendable (Int) -> Void)? = nil
    ) -> PickerCell {
        return PickerCell(
            style: style,
            title: "サイズ",
            items: items,
            selectedIndex: selectedIndex,
            pageTitle: pageTitle,
            accentColor: accentColor,
            onSelectionChanged: onSelectionChanged,
            onSelectionCompleted: onSelectionCompleted
        )
    }

    private func multiCell(
        items: [String] = ["A", "B", "C"],
        selectedIndices: Set<Int> = [1],
        style: CellStyle = CellStyle(),
        pageTitle: String? = nil,
        accentColor: UIColor? = nil,
        onMultiSelectionChanged: (@Sendable (Set<Int>) -> Void)? = nil,
        onMultiSelectionCompleted: (@Sendable (Set<Int>) -> Void)? = nil
    ) -> PickerCell {
        return PickerCell(
            style: style,
            title: "通知種別",
            items: items,
            selectedIndices: selectedIndices,
            pageTitle: pageTitle,
            accentColor: accentColor,
            onMultiSelectionChanged: onMultiSelectionChanged,
            onMultiSelectionCompleted: onMultiSelectionCompleted
        )
    }

    // MARK: - スタイル継承

    func test_選択面_候補行のタイトルが実効値で描画される() throws {
        let theme = Theme(cellTitleColor: .red, cellTitleFontSize: 22)
        let vc = try makeScreenViaWiring(cell: singleCell(), theme: theme)
        vc.loadViewIfNeeded()

        let cell = row(vc, 0)
        XCTAssertEqual(cell.textLabel?.textColor, UIColor.red)
        XCTAssertEqual(cell.textLabel?.font.pointSize, 22)
    }

    func test_選択面_CellStyleはThemeより優先される() throws {
        let theme = Theme(cellBackgroundColor: .green, cellTitleColor: .red)
        let style = CellStyle(titleColor: .blue, backgroundColor: .yellow)
        let vc = try makeScreenViaWiring(cell: singleCell(style: style), theme: theme)
        vc.loadViewIfNeeded()

        let cell = row(vc, 0)
        XCTAssertEqual(cell.textLabel?.textColor, UIColor.blue)
        XCTAssertEqual(cell.backgroundColor, UIColor.yellow)
        XCTAssertEqual(vc.tableView.backgroundColor, UIColor.yellow)
    }

    func test_選択面_背景と区切り線とハイライトがThemeから解決される() throws {
        let theme = Theme(
            separatorColor: .magenta,
            cellBackgroundColor: .cyan,
            selectedColor: .orange
        )
        let vc = try makeScreenViaWiring(cell: singleCell(), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.tableView.backgroundColor, UIColor.cyan)
        XCTAssertEqual(vc.tableView.separatorColor, UIColor.magenta)

        let cell = row(vc, 0)
        XCTAssertEqual(cell.backgroundColor, UIColor.cyan)
        XCTAssertEqual(cell.selectedBackgroundView?.backgroundColor, UIColor.orange)
    }

    func test_選択面_選択印はCell固有のaccentColorが最優先() throws {
        let theme = Theme(cellAccentColor: .brown)
        let style = CellStyle(accentColor: .purple)
        let vc = try makeScreenViaWiring(
            cell: singleCell(style: style, accentColor: .red),
            theme: theme
        )
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc._resolvedAccentColor, UIColor.red)
        XCTAssertEqual(vc.tableView.tintColor, UIColor.red)
    }

    func test_選択面_選択印はCellStyleへフォールバックする() throws {
        let theme = Theme(cellAccentColor: .brown)
        let style = CellStyle(accentColor: .purple)
        let vc = try makeScreenViaWiring(
            cell: singleCell(style: style, accentColor: nil),
            theme: theme
        )
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc._resolvedAccentColor, UIColor.purple)
        XCTAssertEqual(vc.tableView.tintColor, UIColor.purple)
    }

    func test_選択面_選択印はThemeの既定色へフォールバックする() throws {
        let theme = Theme(cellAccentColor: .brown)
        let vc = try makeScreenViaWiring(cell: singleCell(), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc._resolvedAccentColor, UIColor.brown)
        XCTAssertEqual(vc.tableView.tintColor, UIColor.brown)
    }

    // MARK: - 候補行の区切り線

    /// 行に載っている区切り線の矩形（行の座標系）。
    private func separatorFrames(_ cell: UITableViewCell) -> [CGRect] {
        return cell.subviews
            .filter { view in
                view !== cell.contentView && view !== cell.backgroundView
                    && view !== cell.selectedBackgroundView && view !== cell.accessoryView
            }
            .filter { !$0.isHidden && $0.frame.height > 0 && $0.frame.height <= 1.01 && $0.frame.width > 200 }
            .map(\.frame)
            .sorted { $0.minY < $1.minY }
    }

    /// 表示中の全行の区切り線が 1 物理 px で、行の端に接していることを確かめる。
    private func assertRowHairlines(
        _ vc: PickerListViewController,
        _ context: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let rows = vc.tableView.indexPathsForVisibleRows ?? []
        XCTAssertFalse(rows.isEmpty, "\(context): 表示中の行が無い", file: file, line: line)
        for indexPath in rows {
            guard let cell = vc.tableView.cellForRow(at: indexPath) else { continue }
            let hairline = 1 / cell.traitCollection.displayScale
            let frames = separatorFrames(cell)
            // 先頭の行だけが上端の線を持つ。
            XCTAssertEqual(
                frames.count, indexPath.row == 0 ? 2 : 1, "\(context): 行 \(indexPath.row) の線の本数",
                file: file, line: line
            )
            for frame in frames {
                XCTAssertEqual(
                    frame.height, hairline, accuracy: 0.01, "\(context): 行 \(indexPath.row) の線の太さ",
                    file: file, line: line
                )
            }
            if let bottom = frames.last {
                XCTAssertEqual(
                    bottom.maxY, cell.bounds.maxY, accuracy: 0.01, "\(context): 行 \(indexPath.row) の下端の線",
                    file: file, line: line
                )
            }
            if indexPath.row == 0, let top = frames.first {
                XCTAssertEqual(top.minY, 0, accuracy: 0.01, "\(context): 先頭の行の上端の線", file: file, line: line)
            }
        }
    }

    /// 選択面を、提示時と同じくナビゲーションバー付きで window に載せて行を実体化する。
    private func hostInWindow(_ vc: PickerListViewController) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 700))
        window.rootViewController = UINavigationController(rootViewController: vc)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        vc.view.layoutIfNeeded()
        return window
    }

    func test_選択面_候補行の区切り線は1物理pxで行の端に接する() throws {
        // 文字サイズで行の高さが端数になる場合も含めて確かめる。
        for fontSize: CGFloat in [13, 17, 21.5, 30] {
            let vc = try makeScreenViaWiring(
                cell: singleCell(selectedIndex: 0), theme: Theme(cellTitleFontSize: fontSize)
            )
            let window = hostInWindow(vc)
            defer { window.isHidden = true }
            assertRowHairlines(vc, "fontSize \(fontSize)")
        }
    }

    func test_選択面_副表示のある行とスクロール後も区切り線は1物理px() throws {
        let items = (0..<40).map { PickerItem(text: "候補 \($0)", subText: "説明 \($0)") }
        let vc = try makeScreenViaWiring(cell: itemCell(items: items, selectedIndex: nil))
        let window = hostInWindow(vc)
        defer { window.isHidden = true }
        assertRowHairlines(vc, "初期表示")

        vc.tableView.scrollToRow(at: IndexPath(row: 39, section: 0), at: .bottom, animated: false)
        vc.tableView.layoutIfNeeded()
        XCTAssertNotNil(vc.tableView.cellForRow(at: IndexPath(row: 39, section: 0)))
        assertRowHairlines(vc, "末尾までスクロール")

        vc.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        vc.tableView.layoutIfNeeded()
        assertRowHairlines(vc, "先頭へ戻る")
    }

    func test_選択面_選択の切替とreload後も区切り線は1物理px() throws {
        let vc = try makeScreenViaWiring(cell: multiCell(selectedIndices: [1]))
        let window = hostInWindow(vc)
        defer { window.isHidden = true }

        let first = IndexPath(row: 0, section: 0)
        vc.tableView.cellForRow(at: first)?.setHighlighted(true, animated: false)
        vc.tableView.layoutIfNeeded()
        assertRowHairlines(vc, "ハイライト中")
        vc.tableView.cellForRow(at: first)?.setHighlighted(false, animated: false)

        vc._simulateSelect(0)
        vc.tableView.layoutIfNeeded()
        assertRowHairlines(vc, "選択後")

        vc.tableView.reloadData()
        vc.tableView.layoutIfNeeded()
        assertRowHairlines(vc, "reload 後")
    }

    func test_選択面_displayScaleが上がっても下がっても区切り線は1物理px() throws {
        guard #available(iOS 17.0, *) else { throw XCTSkip("traitOverrides は iOS 17 以降") }
        let vc = try makeScreenViaWiring(cell: singleCell())
        let window = hostInWindow(vc)
        defer { window.isHidden = true }

        // 端末の scale がどちらでも、上がる方向と下がる方向の両方を通る。
        for scale: CGFloat in [2, 3, 2] {
            vc.tableView.traitOverrides.displayScale = scale
            awaitCondition("displayScale \(scale) の反映", actual: {
                "\(vc.tableView.visibleCells.map { self.separatorFrames($0) })"
            }) {
                window.layoutIfNeeded()
                let frames = vc.tableView.visibleCells.flatMap { self.separatorFrames($0) }
                return !frames.isEmpty && frames.allSatisfy { abs($0.height - 1 / scale) < 0.01 }
            }
            assertRowHairlines(vc, "displayScale \(scale)")
        }
    }

    func test_選択面_非表示や高さ0のviewは膨らませない() throws {
        let vc = try makeScreenViaWiring(cell: singleCell())
        let window = hostInWindow(vc)
        defer { window.isHidden = true }
        let cell = try XCTUnwrap(vc.tableView.cellForRow(at: IndexPath(row: 1, section: 0)))
        let hidden = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 0.1))
        hidden.isHidden = true
        let empty = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 0))
        cell.addSubview(hidden)
        cell.addSubview(empty)

        layoutNow(cell)

        XCTAssertEqual(hidden.frame.height, 0.1, accuracy: 0.001)
        XCTAssertEqual(empty.frame.height, 0)
    }

    // MARK: - 配線の検証 seam

    func test_選択面_presentPickerModal経由でCellStyleとThemeとCell固有accentが渡る() throws {
        let theme = Theme(
            separatorColor: .magenta,
            cellBackgroundColor: .cyan,
            selectedColor: .orange,
            cellAccentColor: .brown,
            cellTitleColor: .red
        )
        let style = CellStyle(titleColor: .blue)
        let vc = try makeScreenViaWiring(
            cell: singleCell(style: style, accentColor: .green),
            theme: theme
        )

        // CellStyle 優先 / Theme フォールバック / Cell 固有 accent の 3 系統が VC へ届いている
        XCTAssertEqual(vc._effectiveStyle.titleColor, UIColor.blue, "CellStyle の指定が届いている")
        XCTAssertEqual(vc._effectiveStyle.cellBackgroundColor, UIColor.cyan, "Theme の指定が届いている")
        XCTAssertEqual(vc._effectiveStyle.separatorColor, UIColor.magenta)
        XCTAssertEqual(vc._effectiveStyle.selectedBackgroundColor, UIColor.orange)
        XCTAssertEqual(vc._resolvedAccentColor, UIColor.green, "Cell 固有 accent が届いている")
    }

    // MARK: - ナビゲーションバーへのスタイル適用

    /// 強調色を Cell 固有 → CellStyle → Theme の順に解決するときの、それぞれで決まる場合の指定と
    /// 解決される色。Theme の選択面の 2 項目は指定しない。
    private var accentTierCases: [(name: String, style: CellStyle, accent: UIColor?, expected: UIColor)] {
        [
            ("Cell 固有", CellStyle(accentColor: .purple), .red, .red),
            ("CellStyle", CellStyle(accentColor: .purple), nil, .purple),
            ("Theme", CellStyle(), nil, .brown),
        ]
    }

    func test_選択面_単一選択のCancelへ解決値が反映される() throws {
        for c in accentTierCases {
            let vc = try makeScreenViaWiring(
                cell: singleCell(style: c.style, accentColor: c.accent),
                theme: Theme(cellAccentColor: .brown)
            )
            vc.loadViewIfNeeded()

            XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, c.expected, "\(c.name): 取消")
            XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, vc._resolvedAccentColor, "\(c.name)")
            XCTAssertNil(vc.navigationItem.rightBarButtonItem, "単一選択に確定ボタンは無い")
        }
    }

    func test_選択面_複数選択のCancelと確定とタイトルへ解決値が反映される() throws {
        let theme = Theme(cellAccentColor: .brown, cellTitleColor: .red)
        for c in accentTierCases {
            let vc = try makeScreenViaWiring(
                cell: multiCell(style: c.style, accentColor: c.accent),
                theme: theme
            )
            vc.loadViewIfNeeded()

            XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, c.expected, "\(c.name): 取消")
            XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, c.expected, "\(c.name): 完了")
            XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, vc._resolvedAccentColor, "\(c.name)")
            XCTAssertEqual(vc.tableView.tintColor, c.expected, "\(c.name): 選択印")

            let titleColor = vc.navigationItem.standardAppearance?
                .titleTextAttributes[.foregroundColor] as? UIColor
            XCTAssertEqual(titleColor, UIColor.red, "\(c.name): タイトル")
        }
    }

    // MARK: - 選択面の文字と確定ボタンの色 (Theme の 2 項目)

    func test_選択面_字の色と確定の色を指定すると取消と完了に効き選択印は強調色のまま() throws {
        let theme = Theme(
            cellAccentColor: .brown,
            pickerAccentTextColor: .systemTeal,
            pickerConfirmButtonColor: .systemIndigo
        )
        let vc = try makeScreenViaWiring(cell: multiCell(), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal, "取消は字の色")
        // 完了は、塗りで描かれるときは確定の色、文字だけで描かれるときは字の色。
        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .systemIndigo : .systemTeal
        XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, expectedDone)
        XCTAssertEqual(vc.tableView.tintColor, UIColor.brown, "選択印は強調色のまま")
        XCTAssertEqual(vc._resolvedAccentColor, UIColor.brown)
    }

    func test_選択面_Themeの2項目はCell固有とCellStyleの強調色より優先する() throws {
        let theme = Theme(
            cellAccentColor: .brown,
            pickerAccentTextColor: .systemTeal,
            pickerConfirmButtonColor: .systemIndigo
        )
        let vc = try makeScreenViaWiring(
            cell: multiCell(style: CellStyle(accentColor: .purple), accentColor: .red),
            theme: theme
        )
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal)
        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .systemIndigo : .systemTeal
        XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, expectedDone)
        XCTAssertEqual(vc.tableView.tintColor, UIColor.red, "選択印は Cell 固有の強調色のまま")
    }

    func test_選択面_字の色だけを指定すると塗りの完了は強調色のまま() throws {
        let theme = Theme(cellAccentColor: .brown, pickerAccentTextColor: .systemTeal)
        let vc = try makeScreenViaWiring(cell: multiCell(), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal)
        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .brown : .systemTeal
        XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, expectedDone)
    }

    func test_選択面_確定の色だけを指定すると取消は強調色のまま() throws {
        let theme = Theme(cellAccentColor: .brown, pickerConfirmButtonColor: .systemIndigo)
        let vc = try makeScreenViaWiring(cell: multiCell(), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, UIColor.brown, "取消は強調色のまま")
        // 文字だけで描かれる完了には確定の色は効かない。
        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .systemIndigo : .brown
        XCTAssertEqual(vc.navigationItem.rightBarButtonItem?.tintColor, expectedDone)
    }

    func test_選択面_単一選択の取消に字の色が効く() throws {
        let theme = Theme(
            cellAccentColor: .brown,
            pickerAccentTextColor: .systemTeal,
            pickerConfirmButtonColor: .systemIndigo
        )
        let vc = try makeScreenViaWiring(cell: singleCell(accentColor: .red), theme: theme)
        vc.loadViewIfNeeded()

        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal)
        XCTAssertNil(vc.navigationItem.rightBarButtonItem, "単一選択に確定ボタンは無い")
        XCTAssertEqual(vc.tableView.tintColor, UIColor.red)
    }

    func test_選択面_完了の色は描き方に応じてThemeの項目を選び分ける() {
        let theme = Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo)
        XCTAssertEqual(theme.pickerConfirmButtonTint(isFilled: true), UIColor.systemIndigo, "塗りの完了は確定の色")
        XCTAssertEqual(theme.pickerConfirmButtonTint(isFilled: false), UIColor.systemTeal, "文字だけの完了は字の色")
        XCTAssertNil(Theme().pickerConfirmButtonTint(isFilled: true))
        XCTAssertNil(Theme().pickerConfirmButtonTint(isFilled: false))
        XCTAssertNil(Theme(pickerAccentTextColor: .systemTeal).pickerConfirmButtonTint(isFilled: true))
        XCTAssertNil(Theme(pickerConfirmButtonColor: .systemIndigo).pickerConfirmButtonTint(isFilled: false))
    }

    func test_選択面_完了の描き分けは実行中のOSとアプリの設定から判定される() {
        let expected = Theme.drawsFilledConfirmButton(
            osMajorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
            requiresCompatibility: Theme.requiresDesignCompatibility(infoDictionary: Bundle.main.infoDictionary)
        )
        XCTAssertEqual(Theme.drawsFilledConfirmButton, expected)
    }

    func test_選択面_完了の描き分け_iOS25以前は文字だけ() {
        XCTAssertFalse(Theme.drawsFilledConfirmButton(osMajorVersion: 18, requiresCompatibility: false))
        XCTAssertFalse(Theme.drawsFilledConfirmButton(osMajorVersion: 25, requiresCompatibility: false))
        XCTAssertFalse(Theme.drawsFilledConfirmButton(osMajorVersion: 18, requiresCompatibility: true))
    }

    func test_選択面_完了の描き分け_iOS26で互換の設定が無ければ塗り() {
        XCTAssertTrue(Theme.drawsFilledConfirmButton(osMajorVersion: 26, requiresCompatibility: false))
    }

    func test_選択面_完了の描き分け_iOS26で互換の設定がtrueなら文字だけ() {
        XCTAssertFalse(Theme.drawsFilledConfirmButton(osMajorVersion: 26, requiresCompatibility: true))
    }

    func test_選択面_完了の描き分け_iOS27以降は互換の設定がtrueでも塗り() {
        XCTAssertTrue(Theme.drawsFilledConfirmButton(osMajorVersion: 27, requiresCompatibility: true))
        XCTAssertTrue(Theme.drawsFilledConfirmButton(osMajorVersion: 28, requiresCompatibility: true))
    }

    func test_選択面_完了の描き分け_iOS27以降で互換の設定が無ければ塗り() {
        XCTAssertTrue(Theme.drawsFilledConfirmButton(osMajorVersion: 27, requiresCompatibility: false))
    }

    func test_選択面_互換の設定はInfoplistの値から読む() {
        XCTAssertFalse(Theme.requiresDesignCompatibility(infoDictionary: nil))
        XCTAssertFalse(Theme.requiresDesignCompatibility(infoDictionary: [:]))
        XCTAssertTrue(Theme.requiresDesignCompatibility(infoDictionary: ["UIDesignRequiresCompatibility": true]))
        XCTAssertFalse(Theme.requiresDesignCompatibility(infoDictionary: ["UIDesignRequiresCompatibility": false]))
        XCTAssertTrue(Theme.requiresDesignCompatibility(infoDictionary: ["UIDesignRequiresCompatibility": "YES"]))
        XCTAssertFalse(Theme.requiresDesignCompatibility(infoDictionary: ["UIDesignRequiresCompatibility": "NO"]))
        XCTAssertFalse(Theme.requiresDesignCompatibility(infoDictionary: ["UIDesignRequiresCompatibility": 1.5]),
                       "真偽値でも文字列でもない値は設定なしとして扱う")
    }

    func test_選択面_互換の設定があるiOS26では文字だけの完了に字の色が効く() {
        // 文字だけと判定された完了には確定の色ではなく字の色を付ける。
        let theme = Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo)
        let isFilled = Theme.drawsFilledConfirmButton(osMajorVersion: 26, requiresCompatibility: true)
        XCTAssertEqual(theme.pickerConfirmButtonTint(isFilled: isFilled), UIColor.systemTeal)
    }

    func test_選択面_Themeを変えたあとに開いた選択面は新しい字の色で描かれる() throws {
        let view = PickerCellView()
        let cell = multiCell()
        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemTeal))
        let before = try XCTUnwrap(view._makeListViewControllerForTesting())
        before.loadViewIfNeeded()
        XCTAssertEqual(before.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal)

        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemPink))
        let after = try XCTUnwrap(view._makeListViewControllerForTesting())
        after.loadViewIfNeeded()
        XCTAssertEqual(after.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemPink)
        XCTAssertEqual(before.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal, "開いていた選択面は変わらない")
    }

    // MARK: - 取消と完了の文字 (Theme の 2 項目)

    /// 描かれ方を指定して、複数選択の選択面を直接組み立てる。
    private func makeMultiScreen(
        theme: Theme,
        drawsSymbolButtons: Bool,
        onMultiDone: ((Set<Int>) -> Void)? = nil
    ) -> PickerListViewController {
        let vc = PickerListViewController(
            items: [PickerItem(text: "A"), PickerItem(text: "B")],
            selectionMode: .multiple,
            selectedIndex: nil,
            selectedIndices: [1],
            maxSelectedNumber: 0,
            navigationTitle: "通知",
            theme: theme,
            cellStyle: CellStyle(),
            cellAccentColor: nil,
            drawsSymbolButtons: drawsSymbolButtons,
            onSingleDone: nil,
            onMultiDone: onMultiDone
        )
        vc.loadViewIfNeeded()
        return vc
    }

    func test_選択面_文字で描かれるときは指定した文字の項目になり_太さの種類は標準の項目に合わせる() throws {
        let theme = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        let vc = makeMultiScreen(theme: theme, drawsSymbolButtons: false)

        let cancel = try XCTUnwrap(vc.navigationItem.leftBarButtonItem)
        let done = try XCTUnwrap(vc.navigationItem.rightBarButtonItem)
        XCTAssertEqual(cancel.title, "やめる")
        XCTAssertEqual(done.title, "決める")
        XCTAssertEqual(cancel.style, .plain)
        XCTAssertEqual(done.style, .done)
    }

    func test_選択面_記号で描かれるときは標準の項目のまま読み上げの名前だけが指定した文字になる() throws {
        let theme = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        let vc = makeMultiScreen(theme: theme, drawsSymbolButtons: true)

        let cancel = try XCTUnwrap(vc.navigationItem.leftBarButtonItem)
        let done = try XCTUnwrap(vc.navigationItem.rightBarButtonItem)
        XCTAssertEqual(cancel.accessibilityLabel, "やめる")
        XCTAssertEqual(done.accessibilityLabel, "決める")
        XCTAssertNotEqual(cancel.title, "やめる", "記号を文字のボタンに替えない")
        XCTAssertNotEqual(done.title, "決める", "記号を文字のボタンに替えない")
    }

    func test_選択面_文字の指定が無いか空文字なら標準の項目のまま() throws {
        let standard = UIBarButtonItem(barButtonSystemItem: .cancel, target: nil, action: nil)
        for theme in [Theme(), Theme(pickerCancelText: "", pickerConfirmText: "")] {
            for drawsSymbol in [true, false] {
                let vc = makeMultiScreen(theme: theme, drawsSymbolButtons: drawsSymbol)
                for item in [vc.navigationItem.leftBarButtonItem, vc.navigationItem.rightBarButtonItem] {
                    let item = try XCTUnwrap(item)
                    XCTAssertEqual(item.title, standard.title, "記号=\(drawsSymbol)")
                    XCTAssertEqual(item.accessibilityLabel, standard.accessibilityLabel, "記号=\(drawsSymbol)")
                }
            }
        }
    }

    func test_選択面_文字の片方だけを指定するともう片方は標準の項目のまま() throws {
        let cancelOnly = makeMultiScreen(theme: Theme(pickerCancelText: "やめる"), drawsSymbolButtons: false)
        XCTAssertEqual(cancelOnly.navigationItem.leftBarButtonItem?.title, "やめる")
        XCTAssertNil(cancelOnly.navigationItem.rightBarButtonItem?.title)

        let confirmOnly = makeMultiScreen(theme: Theme(pickerConfirmText: "決める"), drawsSymbolButtons: false)
        XCTAssertNil(confirmOnly.navigationItem.leftBarButtonItem?.title)
        XCTAssertEqual(confirmOnly.navigationItem.rightBarButtonItem?.title, "決める")
    }

    func test_選択面_文字を指定しても取消と完了の色は変わらない() throws {
        for drawsSymbol in [true, false] {
            let plain = makeMultiScreen(
                theme: Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo),
                drawsSymbolButtons: drawsSymbol
            )
            let texted = makeMultiScreen(
                theme: Theme(
                    pickerAccentTextColor: .systemTeal,
                    pickerConfirmButtonColor: .systemIndigo,
                    pickerCancelText: "やめる",
                    pickerConfirmText: "決める"
                ),
                drawsSymbolButtons: drawsSymbol
            )
            XCTAssertEqual(
                texted.navigationItem.leftBarButtonItem?.tintColor, plain.navigationItem.leftBarButtonItem?.tintColor
            )
            XCTAssertEqual(
                texted.navigationItem.rightBarButtonItem?.tintColor, plain.navigationItem.rightBarButtonItem?.tintColor
            )
            XCTAssertEqual(texted.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal)
        }
    }

    func test_選択面_指定した文字の完了は確定を通知し取消は通知しない() throws {
        for drawsSymbol in [true, false] {
            var confirmed: [Set<Int>] = []
            let vc = makeMultiScreen(
                theme: Theme(pickerCancelText: "やめる", pickerConfirmText: "決める"),
                drawsSymbolButtons: drawsSymbol,
                onMultiDone: { confirmed.append($0) }
            )
            let cancel = try XCTUnwrap(vc.navigationItem.leftBarButtonItem)
            _ = (cancel.target as? NSObject)?.perform(try XCTUnwrap(cancel.action), with: cancel)
            XCTAssertEqual(confirmed, [], "記号=\(drawsSymbol): 取消では通知しない")

            let done = try XCTUnwrap(vc.navigationItem.rightBarButtonItem)
            _ = (done.target as? NSObject)?.perform(try XCTUnwrap(done.action), with: done)
            XCTAssertEqual(confirmed, [[1]], "記号=\(drawsSymbol): 完了で 1 回だけ通知する")
        }
    }

    func test_選択面_Cellから開いた選択面にThemeの文字が届き単一選択に完了は無い() throws {
        let theme = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        let multi = try makeScreenViaWiring(cell: multiCell(), theme: theme)
        multi.loadViewIfNeeded()
        XCTAssertEqual(actionText(multi.navigationItem.leftBarButtonItem), "やめる")
        XCTAssertEqual(actionText(multi.navigationItem.rightBarButtonItem), "決める")

        let single = try makeScreenViaWiring(cell: singleCell(), theme: theme)
        single.loadViewIfNeeded()
        XCTAssertEqual(actionText(single.navigationItem.leftBarButtonItem), "やめる")
        XCTAssertNil(single.navigationItem.rightBarButtonItem)
    }

    /// 実行中の OS の描かれ方で、指定した文字が入る所 (文字の項目の表示か、記号の項目の読み上げの名前) を読む。
    private func actionText(_ item: UIBarButtonItem?) -> String? {
        return Theme.drawsFilledConfirmButton ? item?.accessibilityLabel : item?.title
    }

    // MARK: - タイトル解決

    func test_選択面_pageTitleが指定されていればそれを表示する() throws {
        let vc = try makeScreenViaWiring(cell: singleCell(pageTitle: "サイズを選択"))
        XCTAssertEqual(vc.title, "サイズを選択")
    }

    func test_選択面_pageTitleがnilならCellのtitleを表示する() throws {
        let cell = PickerCell(title: "テーマ", items: ["A"], selectedIndex: nil, pageTitle: nil)
        let vc = try makeScreenViaWiring(cell: cell)
        XCTAssertEqual(vc.title, "テーマ")
    }

    // MARK: - 候補行の副表示

    /// `PickerItem` を直接与える単一選択 Cell（副表示の検証用）。
    private func itemCell(
        items: [PickerItem],
        selectedIndex: Int? = 0,
        style: CellStyle = CellStyle()
    ) -> PickerCell {
        return PickerCell(
            style: style,
            title: "メンバー",
            items: items,
            selectedIndex: selectedIndex
        )
    }

    func test_選択面_subTextを持つ候補行は副表示を描画する() throws {
        let vc = try makeScreenViaWiring(
            cell: itemCell(items: [PickerItem(text: "佐藤 花子", subText: "プロダクトマネージャー")])
        )
        vc.loadViewIfNeeded()

        let cell = row(vc, 0)
        XCTAssertEqual(cell.textLabel?.text, "佐藤 花子")
        XCTAssertEqual(cell.detailTextLabel?.text, "プロダクトマネージャー")
    }

    func test_選択面_副表示はdescription系統の実効値で描画される() throws {
        let theme = Theme(cellDescriptionColor: .brown, cellDescriptionFont: .systemFont(ofSize: 11))
        let vc = try makeScreenViaWiring(
            cell: itemCell(items: [PickerItem(text: "佐藤 花子", subText: "PM")]),
            theme: theme
        )
        vc.loadViewIfNeeded()

        let cell = row(vc, 0)
        XCTAssertEqual(cell.detailTextLabel?.textColor, UIColor.brown)
        XCTAssertEqual(cell.detailTextLabel?.font.pointSize, 11)
    }

    func test_選択面_副表示はCellStyleがThemeより優先される() throws {
        let theme = Theme(cellDescriptionColor: .brown, cellDescriptionFont: .systemFont(ofSize: 11))
        let style = CellStyle(descriptionColor: .purple, descriptionFont: .systemFont(ofSize: 9))
        let vc = try makeScreenViaWiring(
            cell: itemCell(items: [PickerItem(text: "佐藤 花子", subText: "PM")], style: style),
            theme: theme
        )
        vc.loadViewIfNeeded()

        let cell = row(vc, 0)
        XCTAssertEqual(cell.detailTextLabel?.textColor, UIColor.purple)
        XCTAssertEqual(cell.detailTextLabel?.font.pointSize, 9)
    }

    func test_選択面_混在リストは副表示のある行だけが2行構成になる() throws {
        let vc = try makeScreenViaWiring(cell: itemCell(items: [
            PickerItem(text: "佐藤 花子", subText: "プロダクトマネージャー"),
            PickerItem(text: "全体アナウンス"),
            PickerItem(text: "田中 三郎", subText: "デザイナー"),
        ]))
        layout(vc)

        XCTAssertEqual(row(vc, 0).detailTextLabel?.text, "プロダクトマネージャー")
        XCTAssertNil(row(vc, 1).detailTextLabel?.text, "副表示なしの行は主表示のみ")
        XCTAssertEqual(row(vc, 2).detailTextLabel?.text, "デザイナー")

        let table = vc.tableView!
        let withSub = table.rectForRow(at: IndexPath(row: 0, section: 0)).height
        let withoutSub = table.rectForRow(at: IndexPath(row: 1, section: 0)).height
        XCTAssertGreaterThan(withSub, withoutSub, "副表示のある行だけ行高が伸びる")
    }

    func test_選択面_長い副表示は1行に収めて末尾を省略する() throws {
        let long = String(repeating: "モバイルアプリ開発チーム / テックリード ", count: 5)
        let vc = try makeScreenViaWiring(cell: itemCell(items: [
            PickerItem(text: "鈴木 一郎", subText: long),
            PickerItem(text: "鈴木 二郎", subText: "短い副表示"),
        ]))
        layout(vc)

        let cell = row(vc, 0)
        XCTAssertEqual(cell.detailTextLabel?.numberOfLines, 1)
        XCTAssertEqual(cell.detailTextLabel?.lineBreakMode, .byTruncatingTail)

        let table = vc.tableView!
        XCTAssertEqual(
            table.rectForRow(at: IndexPath(row: 0, section: 0)).height,
            table.rectForRow(at: IndexPath(row: 1, section: 0)).height,
            accuracy: 0.5,
            "副表示あり行の行高は副表示の長さに依存しない"
        )
    }

    func test_選択面_行の再利用で副表示が残らない() throws {
        let vc = try makeScreenViaWiring(cell: itemCell(items: [
            PickerItem(text: "佐藤 花子", subText: "プロダクトマネージャー"),
            PickerItem(text: "全体アナウンス"),
        ]))
        layout(vc)

        _ = row(vc, 0)
        // 同一 reuse identifier の行を続けて取得しても、副表示なしの行に前行の副表示が残らない。
        XCTAssertNil(row(vc, 1).detailTextLabel?.text)
    }

    // MARK: - 候補行のアクセシビリティ状態

    func test_選択面_候補行に表示名と選択状態が公開される() throws {
        let vc = try makeScreenViaWiring(cell: singleCell(items: ["A", "B", "C"], selectedIndex: 1))
        vc.loadViewIfNeeded()

        let selected = row(vc, 1)
        XCTAssertEqual(selected.accessibilityLabel, "B")
        XCTAssertTrue(selected.accessibilityTraits.contains(.selected))

        let unselected = row(vc, 0)
        XCTAssertEqual(unselected.accessibilityLabel, "A")
        XCTAssertFalse(unselected.accessibilityTraits.contains(.selected))
    }

    func test_選択面_副表示を持つ候補行は主表示と副表示と選択状態を公開する() throws {
        let vc = try makeScreenViaWiring(cell: itemCell(
            items: [
                PickerItem(text: "佐藤 花子", subText: "プロダクトマネージャー"),
                PickerItem(text: "全体アナウンス"),
            ],
            selectedIndex: 0
        ))
        vc.loadViewIfNeeded()

        let withSub = row(vc, 0)
        let label = try XCTUnwrap(withSub.accessibilityLabel)
        XCTAssertTrue(label.contains("佐藤 花子"), "主表示が公開される")
        XCTAssertTrue(label.contains("プロダクトマネージャー"), "副表示が公開される")
        XCTAssertTrue(withSub.accessibilityTraits.contains(.selected))

        XCTAssertEqual(row(vc, 1).accessibilityLabel, "全体アナウンス", "副表示なしの行は主表示のみ")
    }

    func test_選択面_複数選択のトグル後に公開状態が更新される() throws {
        let vc = try makeScreenViaWiring(cell: multiCell(selectedIndices: []))
        layout(vc)

        let target = try XCTUnwrap(vc.tableView.cellForRow(at: IndexPath(row: 1, section: 0)))
        XCTAssertFalse(target.accessibilityTraits.contains(.selected), "初期は未選択")

        vc._simulateSelect(1)
        XCTAssertTrue(target.accessibilityTraits.contains(.selected), "チェック後は選択済みとして公開される")

        vc._simulateSelect(1)
        XCTAssertFalse(target.accessibilityTraits.contains(.selected), "解除後は未選択へ戻る")
    }

    // MARK: - 選択中の項目への初期スクロール

    func test_初期スクロール_単一選択は選択中の項目が中央付近に来る() throws {
        let items = (0..<50).map { "item \($0)" }
        let vc = try makeScreenViaWiring(cell: singleCell(items: items, selectedIndex: 30))
        layout(vc)

        assertRowIsNearVisibleCenter(vc, row: 30)
    }

    func test_初期スクロール_複数選択は選択中の最小indexが中央付近に来る() throws {
        let items = (0..<50).map { "item \($0)" }
        let vc = try makeScreenViaWiring(cell: multiCell(items: items, selectedIndices: [40, 12, 25]))
        XCTAssertEqual(vc._initialScrollTargetRow, 12)

        layout(vc)
        assertRowIsNearVisibleCenter(vc, row: 12)
    }

    func test_初期スクロール_副表示混在でも選択中の項目が見える状態で開く() throws {
        // 副表示の有無を交互に並べ、行高が可変になる状態を作る。
        let items = (0..<50).map { index in
            index.isMultiple(of: 2)
                ? PickerItem(text: "item \(index)", subText: "説明 \(index)")
                : PickerItem(text: "item \(index)")
        }
        let vc = try makeScreenViaWiring(cell: itemCell(items: items, selectedIndex: 30))
        layout(vc)

        let table = vc.tableView!
        let rect = table.rectForRow(at: IndexPath(row: 30, section: 0))
        let inset = table.adjustedContentInset
        let visibleTop = table.contentOffset.y + inset.top
        let visibleBottom = table.contentOffset.y + table.bounds.height - inset.bottom
        XCTAssertGreaterThanOrEqual(rect.minY, visibleTop, "選択中の行が可視領域の上端より下にある")
        XCTAssertLessThanOrEqual(rect.maxY, visibleBottom, "選択中の行が可視領域の下端より上にある")
    }

    func test_初期スクロール_範囲外indexは対象外だが選択集合には残る() throws {
        var picked: Set<Int>?
        let cell = multiCell(
            items: ["A", "B", "C"],
            selectedIndices: [1, 5],
            onMultiSelectionChanged: { picked = $0 }
        )
        let vc = try makeScreenViaWiring(cell: cell)
        XCTAssertEqual(vc._initialScrollTargetRow, 1, "スクロール先は有効 index のみで決まる")

        layout(vc)
        vc._simulateDone()
        XCTAssertEqual(picked, Set([1, 5]), "選択集合は正規化されず範囲外 index が保持される")
    }

    func test_初期スクロール_未選択なら先頭から表示する() throws {
        let items = (0..<50).map { "item \($0)" }
        let vc = try makeScreenViaWiring(cell: singleCell(items: items, selectedIndex: nil))
        XCTAssertNil(vc._initialScrollTargetRow)

        layout(vc)
        XCTAssertEqual(vc.tableView.contentOffset.y, -vc.tableView.adjustedContentInset.top, accuracy: 0.5)
    }

    func test_初期スクロール_範囲外indexのみなら先頭から表示する() throws {
        let items = (0..<50).map { "item \($0)" }
        let single = try makeScreenViaWiring(cell: singleCell(items: items, selectedIndex: 99))
        XCTAssertNil(single._initialScrollTargetRow)

        let multi = try makeScreenViaWiring(cell: multiCell(items: items, selectedIndices: [80, 99]))
        XCTAssertNil(multi._initialScrollTargetRow)

        layout(multi)
        XCTAssertEqual(multi.tableView.contentOffset.y, -multi.tableView.adjustedContentInset.top, accuracy: 0.5)
    }

    func test_初期スクロール_items空でも選択面は提示される() throws {
        let vc = try makeScreenViaWiring(cell: singleCell(items: [], selectedIndex: 0))
        XCTAssertNil(vc._initialScrollTargetRow, "空 items ではスクロールしない")

        layout(vc)
        XCTAssertEqual(vc.tableView(vc.tableView, numberOfRowsInSection: 0), 0)
    }

    /// 指定行が可視領域の中央付近（許容誤差 = 1 行分）に位置することを検証する。
    private func assertRowIsNearVisibleCenter(
        _ vc: PickerListViewController,
        row: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let table = vc.tableView!
        let rect = table.rectForRow(at: IndexPath(row: row, section: 0))
        let inset = table.adjustedContentInset
        let visibleTop = table.contentOffset.y + inset.top
        let visibleHeight = table.bounds.height - inset.top - inset.bottom
        let visibleCenter = visibleTop + visibleHeight / 2
        XCTAssertEqual(
            rect.midY,
            visibleCenter,
            accuracy: rect.height,
            "行 \(row) が可視領域の中央付近に来ていない",
            file: file,
            line: line
        )
    }

    // MARK: - キャンセル経路（既存の確定経路に対する退行確認の補完）

    func test_選択面_単一選択のキャンセルではcallbackが発火しない() throws {
        var picked: Int?
        let vc = try makeScreenViaWiring(
            cell: singleCell(onSelectionChanged: { picked = $0 })
        )
        vc.loadViewIfNeeded()

        vc._simulateCancel()
        XCTAssertNil(picked)
    }

    func test_選択面_複数選択のキャンセルではcallbackが発火しない() throws {
        var picked: Set<Int>?
        let vc = try makeScreenViaWiring(
            cell: multiCell(onMultiSelectionChanged: { picked = $0 })
        )
        layout(vc)

        vc._simulateSelect(2)
        vc._simulateCancel()
        XCTAssertNil(picked, "キャンセルでは編集中の選択が確定されない")
    }

    // MARK: - 閉じ切り通知

    /// 提示していない選択面 VC は「閉じる対象が無い」ため、確定操作の直後に閉じ切りとして扱われる。
    /// この経路で検証できるのは、配線・発火順序・運ぶ値・非確定では発火しないことである。
    ///
    /// モーダル提示の遷移はこのテスト環境で完了しない (`present` の completion が届かない) ため、
    /// 「選択面が実際に消えてから届く」ことの確認は、提示した状態では届かないという
    /// 反対側の検証 (`..._選択面が出ている間は届かない`) と統合ホスト・実機での導線確認で担う。

    func test_閉じ切り_単一選択は値callbackの後に同じindexで届く() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        ))
        layout(vc)

        vc._simulateSelect(2)

        XCTAssertEqual(log.events, ["changed(2)", "completed(2)"])
    }

    func test_閉じ切り_単一選択の閉じ切りcallbackは選択面が出ている間は届かない() throws {
        let (window, root) = makePresenter()
        let log = PickerCallbackLog()
        let vc = try presentScreenViaWiring(cell: singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        ), presenter: root)

        vc._simulateSelect(2)
        waitForNegativeVerification()

        XCTAssertNotNil(root.presentedViewController, "選択面がまだ提示されている状態での検証である")
        XCTAssertEqual(
            log.events,
            ["changed(2)"],
            "閉じ切り callback は確定時ではなく選択面の dismiss 完了を待つ"
        )
        window.isHidden = true
    }

    func test_閉じ切り_複数選択は確定操作で値callbackの後に同じ集合で届く() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: multiCell(
            selectedIndices: [],
            onMultiSelectionChanged: { [log] set in
                MainActor.assumeIsolated { log.record("changed(\(set.sorted()))") }
            },
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        ))
        layout(vc)

        vc._simulateSelect(0)
        vc._simulateSelect(2)
        XCTAssertEqual(log.events, [], "候補のトグルだけでは値 callback も閉じ切り callback も発火しない")

        vc._simulateDone()

        XCTAssertEqual(log.events, ["changed([0, 2])", "completed([0, 2])"])
    }

    func test_閉じ切り_複数選択の閉じ切りcallbackは選択面が出ている間は届かない() throws {
        let (window, root) = makePresenter()
        let log = PickerCallbackLog()
        let vc = try presentScreenViaWiring(cell: multiCell(
            selectedIndices: [],
            onMultiSelectionChanged: { [log] set in
                MainActor.assumeIsolated { log.record("changed(\(set.sorted()))") }
            },
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        ), presenter: root)

        vc._simulateSelect(1)
        vc._simulateDone()
        waitForNegativeVerification()

        XCTAssertNotNil(root.presentedViewController, "選択面がまだ提示されている状態での検証である")
        XCTAssertEqual(log.events, ["changed([1])"])
        window.isHidden = true
    }

    func test_閉じ切り_単一選択のCancelではどちらのcallbackも発火しない() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        ))
        layout(vc)

        vc._simulateCancel()
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
    }

    func test_閉じ切り_複数選択のCancelではどちらのcallbackも発火しない() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: multiCell(
            selectedIndices: [],
            onMultiSelectionChanged: { [log] set in
                MainActor.assumeIsolated { log.record("changed(\(set.sorted()))") }
            },
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        ))
        layout(vc)

        vc._simulateSelect(1)
        vc._simulateCancel()
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
    }

    func test_閉じ切り_対話的dismissでは閉じ切りcallbackが発火しない() throws {
        let (window, root) = makePresenter()
        let log = PickerCallbackLog()
        _ = try presentScreenViaWiring(cell: singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        ), presenter: root)

        // ページシート標準の dismiss 操作は選択面の操作を経ず、提示元の側で提示が解かれる。
        root.dismiss(animated: false)
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
        window.isHidden = true
    }

    func test_閉じ切り_複数選択のトグルだけでは閉じ切りcallbackが発火しない() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: multiCell(
            selectedIndices: [],
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        ))
        layout(vc)

        vc._simulateSelect(0)
        vc._simulateSelect(1)
        vc._simulateSelect(0)
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
    }

    func test_閉じ切り_callback未指定の呼び出しは従来どおり確定できる() throws {
        let log = PickerCallbackLog()
        let vc = try makeScreenViaWiring(cell: singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            }
        ))
        layout(vc)

        vc._simulateSelect(1)

        XCTAssertEqual(log.events, ["changed(1)"], "値 callback だけが従来どおり発火する")
    }

    func test_閉じ切り_再構築した派生Cellでも閉じ切りcallbackが残る() throws {
        let log = PickerCallbackLog()
        let base = singleCell(
            onSelectionChanged: { [log] index in
                MainActor.assumeIsolated { log.record("changed(\(index))") }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        )
        let derived = base.withStyle(CellStyle(titleColor: .blue)).withIcon(nil).withDSLID(UUID())
        let vc = try makeScreenViaWiring(cell: derived)
        layout(vc)

        vc._simulateSelect(0)

        XCTAssertEqual(log.events, ["changed(0)", "completed(0)"])
    }

    // MARK: - 閉じ切り通知の検証ヘルパ

    /// 選択面を実際にモーダル提示し、提示された選択面 VC を返す。
    private func presentScreenViaWiring(
        cell: PickerCell,
        presenter: UIViewController
    ) throws -> PickerListViewController {
        let view = PickerCellView()
        view.render(cell: cell, theme: Theme())
        let nav = try XCTUnwrap(view._makePresentedViewControllerForTesting())
        presenter.present(nav, animated: false)
        let listVC = try XCTUnwrap(nav.viewControllers.first as? PickerListViewController)
        listVC.loadViewIfNeeded()
        listVC.view.frame = CGRect(x: 0, y: 0, width: 375, height: 600)
        listVC.view.layoutIfNeeded()
        return listVC
    }

    /// 提示元の window と root view controller を用意する。
    private func makePresenter() -> (window: UIWindow, root: UIViewController) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        return (window, root)
    }
}

/// 値 callback と閉じ切り callback の到着順を記録する。
@MainActor
private final class PickerCallbackLog {

    /// 到着した通知の並び。
    private(set) var events: [String] = []

    func record(_ event: String) {
        events.append(event)
    }
}
#endif
