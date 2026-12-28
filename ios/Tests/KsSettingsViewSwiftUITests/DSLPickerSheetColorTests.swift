// DSLPickerSheetColorTests.swift
// KsSettingsViewSwiftUITests
//
// 宣言 DSL の再評価で `Theme.pickerAccentTextColor` / `Theme.pickerConfirmButtonColor` だけを変えたときと、
// 操作の文字 (`Theme.pickerCancelText` / `Theme.pickerConfirmText`) だけを変えたときに、次に開く
// PickerCell の選択面と、ホイール型のツールバーへ届くことを検証する。Store 方式と DSL 方式は同じ
// 観測結果になることを両方で確かめる決まりになっている (core/ADR-0018)。
//
// Store 方式の同じ検証は `KsSettingsViewUITests.InputCellsTests` にある。DSL 方式は representable の
// update から `Store.applyTheme(_:)` へ渡す別経路で、Theme は構造の差分を通らないため、片方だけでは
// 再評価で届かない回帰を拾えない。

#if canImport(UIKit)
import XCTest
import UIKit
import SwiftUI
import KsSettingsViewTestSupport
@testable import KsSettingsViewSwiftUI
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class DSLPickerSheetColorTests: XCTestCase {

    /// SwiftUI の再評価を起こすための観測対象。
    private final class ThemeModel: ObservableObject {
        @Published var theme = Theme(cellAccentColor: .brown)
    }

    /// DSL で `KsSettingsView` を書き、`ThemeModel` の変化で再評価される SwiftUI ラッパ。
    /// 先頭行が複数選択の PickerCell、2 行目が NumberPickerCell。
    private struct HostView: SwiftUI.View {
        @ObservedObject var model: ThemeModel

        var body: some SwiftUI.View {
            KsSettingsView {
                ksSection("選択面") {
                    PickerCell(title: "通知種別", items: ["A", "B", "C"], selectedIndices: [1])
                    NumberPickerCell(title: "数", value: 1)
                }
            }
            .theme(model.theme)
        }
    }

    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    /// DSL の画面を window に載せ、2 行の実描画を確定させる。
    private func hostDSL(
        _ model: ThemeModel
    ) throws -> (host: UIHostingController<HostView>, collectionView: UICollectionView) {
        let host = UIHostingController(rootView: HostView(model: model))
        let size = CGSize(width: 375, height: 600)
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
        window.rootViewController = host
        window.makeKeyAndVisible()
        self.window = window
        host.view.frame = CGRect(origin: .zero, size: size)
        layoutNow(host.view)

        let controller = try XCTUnwrap(
            findSettingsController(in: host),
            "DSL 経由の KsSettingsViewController が子階層に見つからない"
        )
        let cv = controller.internalCollectionView
        awaitNonNil("PickerCell と NumberPickerCell の行の実描画", in: host.view) {
            nextPickerList(cv).flatMap { _ in nextWheelToolbar(cv) }
        }
        return (host, cv)
    }

    func test_DSL再評価で操作の文字だけを変えたThemeが次に開く選択面とホイールに届く() throws {
        let model = ThemeModel()
        model.theme = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        let (host, cv) = try hostDSL(model)
        XCTAssertEqual(actionText(nextPickerList(cv)?.navigationItem.leftBarButtonItem), "やめる")

        model.theme = Theme(pickerCancelText: "Dismiss", pickerConfirmText: "Apply")
        awaitEqual("DSL の再評価が次に開く選択面の取消に届く", expected: "Dismiss" as String?, in: host.view) {
            self.actionText(self.nextPickerList(cv)?.navigationItem.leftBarButtonItem)
        }
        XCTAssertEqual(actionText(nextPickerList(cv)?.navigationItem.rightBarButtonItem), "Apply")
        let items = try XCTUnwrap(nextWheelToolbar(cv)?.items)
        XCTAssertEqual(actionText(items.first), "Dismiss")
        XCTAssertEqual(actionText(items.last), "Apply")
    }

    /// 実行中の OS の描かれ方で、指定した文字が入る所 (文字の項目の表示か、記号の項目の読み上げの名前) を読む。
    private func actionText(_ item: UIBarButtonItem?) -> String? {
        return Theme.drawsFilledConfirmButton ? item?.accessibilityLabel : item?.title
    }

    func test_DSL再評価で選択面の2項目だけを変えたThemeが次に開く選択面とホイールに届く() throws {
        let model = ThemeModel()
        let (host, cv) = try hostDSL(model)
        XCTAssertEqual(
            nextPickerList(cv)?.navigationItem.leftBarButtonItem?.tintColor, UIColor.brown,
            "前提: 選択面の取消は強調色"
        )
        XCTAssertNil(nextWheelToolbar(cv)?.items?.first?.tintColor, "前提: ホイールの取消に tint は付かない")

        // 選択面の 2 項目以外は変更前と同じ Theme にして、2 項目の差だけで適用が届くことを確かめる。
        model.theme = Theme(
            cellAccentColor: .brown,
            pickerAccentTextColor: .systemTeal,
            pickerConfirmButtonColor: .systemIndigo
        )
        awaitEqual(
            "DSL の再評価が次に開く選択面の取消に届く",
            expected: UIColor.systemTeal as UIColor?,
            in: host.view
        ) {
            self.nextPickerList(cv)?.navigationItem.leftBarButtonItem?.tintColor
        }

        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .systemIndigo : .systemTeal
        let list = try XCTUnwrap(nextPickerList(cv))
        XCTAssertEqual(list.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal, "選択面の取消")
        XCTAssertEqual(list.navigationItem.rightBarButtonItem?.tintColor, expectedDone, "選択面の完了")
        XCTAssertEqual(list.tableView.tintColor, UIColor.brown, "選択印は強調色のまま")

        // ツールバーの並びは [取消] … [完了]。
        let items = try XCTUnwrap(nextWheelToolbar(cv)?.items)
        XCTAssertEqual(items.first?.tintColor, UIColor.systemTeal, "ホイールの取消")
        XCTAssertEqual(items.last?.tintColor, expectedDone, "ホイールの完了")
    }

    /// 表示中の先頭行 (PickerCell) から、次に開く選択面を組み立てて返す。
    private func nextPickerList(_ cv: UICollectionView) -> PickerListViewController? {
        let row = cv.cellForItem(at: IndexPath(item: 0, section: 0)) as? PickerCellView
        let list = row?._makeListViewControllerForTesting()
        list?.loadViewIfNeeded()
        return list
    }

    /// 表示中の 2 行目 (NumberPickerCell) が次に開くホイールのツールバーを返す。
    private func nextWheelToolbar(_ cv: UICollectionView) -> UIToolbar? {
        (cv.cellForItem(at: IndexPath(item: 1, section: 0)) as? NumberPickerCellView)?._toolbar
    }

    /// 子コントローラ階層から `KsSettingsViewController` を探す。
    private func findSettingsController(
        in parent: UIViewController
    ) -> KsSettingsViewController? {
        if let found = parent as? KsSettingsViewController { return found }
        for child in parent.children {
            if let found = findSettingsController(in: child) { return found }
        }
        return nil
    }
}
#endif
