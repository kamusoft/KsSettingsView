// CustomCellDSLTests.swift
// KsSettingsViewSwiftUITests
//
// `CustomCell` の iOS DSL 経路（SectionBuilder への直書き・modifier チェーン・
// 安定 ID 採番・同値 content の no-rebind・SwiftUI の状態変化による矢印の出し入れ）を検証する。

import XCTest
import SwiftUI
import KsSettingsViewTestSupport
@testable import KsSettingsViewSwiftUI
@testable import KsSettingsViewCore

#if canImport(UIKit)
import UIKit
@testable import KsSettingsViewUI

final class CustomCellDSLTests: XCTestCase {

    // MARK: - ヘルパ

    private func evaluate(
        @KsSettingsViewBuilder _ builder: () -> [DSLSectionNode]
    ) -> [KsSettingsViewCore.Section] {
        DSLHintRegistry.shared.reset()
        let nodes = builder()
        let tree = DSLRootTree(sectionNodes: nodes)
        return tree.resolvedSections()
    }

    private func makeResolvedTree(
        sections: [KsSettingsViewCore.Section]
    ) -> DSLDiffCalculator.ResolvedTree {
        return DSLDiffCalculator.ResolvedTree(
            sections: sections,
            rootHeader: nil,
            rootFooter: nil,
            theme: Theme()
        )
    }

    // MARK: - DSL による配置

    /// CustomCell を iOS DSL のセクションへイニシャライザ直書きで配置できる。
    func test_SectionBuilderにCustomCellをイニシャライザ直書きで配置できる() {
        let section = ksSection("カスタム") {
            LabelCell(title: "前")
            CustomCell(content: 42) { value in
                Text("値: \(value)")
            }
            CustomCell {
                Image(systemName: "star")
            }
            LabelCell(title: "後")
        }

        XCTAssertEqual(section.cells.count, 4)
        XCTAssertTrue(section.cells[1] is CustomCell, "content あり形が直書きで配置される")
        XCTAssertTrue(section.cells[2] is CustomCell, "content なし形も直書きで配置される")
        XCTAssertEqual((section.cells[1] as? CustomCell)?.content, AnyHashable(42))
    }

    /// modifier チェーン（`cellHeight` 等）が CustomCell でも機能する。
    func test_CustomCellにstyle_modifierチェーンが効く() {
        let cell = CustomCell(content: "x") { v in Text(v) }
            .cellHeight(120)
            .backgroundColor(.systemTeal)

        XCTAssertEqual(cell.style.cellHeight, 120)
        XCTAssertEqual(cell.style.backgroundColor, UIColor.systemTeal)
        XCTAssertEqual(cell.content, AnyHashable("x"), "modifier 適用後も content は保たれる")
    }

    /// icon modifier は CustomCell に適用できない（型として非対応）。
    func test_CustomCellはDSLIconModifiableに準拠しない() {
        let cell = CustomCell(content: "x") { v in Text(v) }
        XCTAssertFalse(
            cell is any DSLIconModifiable,
            "アイコン領域が存在しないため icon modifier は型として受け付けない"
        )
    }

    /// id 省略時の同一性は既存 DSL 規約（安定 ID 付与）に従う。
    func test_id省略時のCustomCellは2回評価で同じIDになる() {
        let first = evaluate {
            Section("カスタム") {
                CustomCell(content: "A") { v in Text(v) }
                CustomCell(content: "B") { v in Text(v) }
            }
        }
        let second = evaluate {
            Section("カスタム") {
                CustomCell(content: "A") { v in Text(v) }
                CustomCell(content: "B") { v in Text(v) }
            }
        }

        XCTAssertEqual(first.count, 1)
        XCTAssertEqual(
            first[0].cells.map { $0.id },
            second[0].cells.map { $0.id },
            "(SectionID, 位置, Cell 型) ベースで CustomCell の ID も安定する"
        )
        XCTAssertTrue(first[0].cells.allSatisfy { $0 is CustomCell })
    }

    // MARK: - 同値 content の no-rebind

    /// content が等価のままの再構成では `replaceCell` が発行されない
    /// （builder / onTap は毎回新しいクロージャでも差分検出が暴発しない）。
    func test_同値contentの再評価ではreplaceCellが発行されない() {
        let first = evaluate {
            Section("カスタム") {
                CustomCell(content: "同じ", onTap: {}) { v in Text(v) }
            }
        }
        let second = evaluate {
            Section("カスタム") {
                CustomCell(content: "同じ", onTap: {}) { v in Color.red }
            }
        }

        let diffs = DSLDiffCalculator.compute(
            from: makeResolvedTree(sections: first),
            to: makeResolvedTree(sections: second)
        )
        XCTAssertEqual(diffs, [], "content が等価なら再バインドは要求されない")
    }

    /// content が変われば `replaceCell` が 1 件だけ発行される（差分検出に検出力があることの確認）。
    func test_contentの変化でreplaceCellが発行される() {
        let first = evaluate {
            Section("カスタム") {
                CustomCell(content: "A") { v in Text(v) }
            }
        }
        let second = evaluate {
            Section("カスタム") {
                CustomCell(content: "B") { v in Text(v) }
            }
        }

        let diffs = DSLDiffCalculator.compute(
            from: makeResolvedTree(sections: first),
            to: makeResolvedTree(sections: second)
        )
        XCTAssertEqual(diffs.count, 1)
        guard case let .replaceCell(cellID, new) = diffs[0] else {
            XCTFail("Expected .replaceCell, got \(diffs[0])")
            return
        }
        XCTAssertEqual(cellID, KsCellID(cell: first[0].cells[0]))
        XCTAssertEqual((new as? CustomCell)?.content, AnyHashable("B"))
    }

    /// content の値が `AnyHashable` 比較で等価に見えても、実体型が変われば `replaceCell` が
    /// 発行される（builder の引数型が変わるため、再バインドしないと古い出力が残る）。
    func test_content実体型の変化でreplaceCellが発行される() {
        let first = evaluate {
            Section("カスタム") {
                CustomCell(content: Int(1)) { v in Text("Int: \(v)") }
            }
        }
        let second = evaluate {
            Section("カスタム") {
                CustomCell(content: Double(1.0)) { v in Text("Double: \(v)") }
            }
        }

        // 前提の確認: 値そのものは `AnyHashable` 比較では等価になってしまう。
        XCTAssertEqual(
            (first[0].cells[0] as? CustomCell)?.content,
            (second[0].cells[0] as? CustomCell)?.content,
            "AnyHashable の値比較だけでは Int(1) と Double(1.0) を区別できない（前提）"
        )

        let diffs = DSLDiffCalculator.compute(
            from: makeResolvedTree(sections: first),
            to: makeResolvedTree(sections: second)
        )
        XCTAssertEqual(diffs.count, 1, "content の型変化は差分検出をすり抜けない")
        guard case let .replaceCell(cellID, new) = diffs[0] else {
            XCTFail("Expected .replaceCell, got \(diffs[0])")
            return
        }
        XCTAssertEqual(cellID, KsCellID(cell: first[0].cells[0]))
        XCTAssertEqual((new as? CustomCell)?.content, AnyHashable(Double(1.0)))
    }

    /// 表示に効くスカラー（showArrow）の変化でも `replaceCell` が発行される。
    func test_showArrowの変化でreplaceCellが発行される() {
        let first = evaluate {
            Section("カスタム") {
                CustomCell(content: "x", showArrow: false) { v in Text(v) }
            }
        }
        let second = evaluate {
            Section("カスタム") {
                CustomCell(content: "x", showArrow: true) { v in Text(v) }
            }
        }

        let diffs = DSLDiffCalculator.compute(
            from: makeResolvedTree(sections: first),
            to: makeResolvedTree(sections: second)
        )
        XCTAssertEqual(diffs.count, 1)
        if case .replaceCell = diffs[0] {} else {
            XCTFail("Expected .replaceCell, got \(diffs[0])")
        }
    }

    // MARK: - SwiftUI の状態変化による矢印の出し入れ

    /// `showArrow` だけを往復させても、戻した矢印が描かれる。
    @MainActor
    func test_状態変化でshowArrowを往復させると矢印が消えて再び描かれる() throws {
        try assertArrowFollowsState { isOn in
            CustomCell(content: 0, showArrow: isOn) { _ in Color.clear.frame(height: 44) }
        }
    }

    /// `isEnabled` と `showArrow` を同時に往復させても、戻した矢印が描かれる。
    @MainActor
    func test_状態変化でshowArrowとisEnabledを同時に往復させると矢印が消えて再び描かれる() throws {
        try assertArrowFollowsState { isOn in
            CustomCell(content: 0, showArrow: isOn, isEnabled: isOn) { _ in Color.clear.frame(height: 44) }
        }
    }

    /// SwiftUI の状態を true → false → true → false → true と動かし、そのたびに行の矢印の領域に
    /// 描かれたものの有無が状態に追随することを確かめる。
    ///
    /// SwiftUI の `updateUIViewController` から届く更新でだけ起きる描き漏らしを捉えるため、
    /// `KsSettingsView` を `UIHostingController` + `UIWindow` に載せて実経路で動かす。矢印は
    /// 場所を取ったまま描かれないことがあるので、content の幅ではなく描画された画素で判定する。
    @MainActor
    private func assertArrowFollowsState(
        file: StaticString = #filePath,
        line: UInt = #line,
        cell: @escaping (Bool) -> CustomCell
    ) throws {
        let model = ArrowStateModel()
        let host = UIHostingController(rootView: ArrowStateHarness(model: model, cell: cell))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 600))
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let row = try XCTUnwrap(
            awaitNonNil("CustomCell の行の実体化", in: window, file: file, line: line) {
                findCustomCellView(in: window)
            },
            file: file,
            line: line
        )
        awaitEqual("初期表示の矢印", expected: true, in: window, file: file, line: line) {
            drawsArrow(row)
        }
        for isOn in [false, true, false, true] {
            model.isOn = isOn
            awaitEqual("showArrow = \(isOn) の矢印", expected: isOn, in: window, file: file, line: line) {
                drawsArrow(row)
            }
            XCTAssertTrue(
                findCustomCellView(in: window) === row,
                "行が作り直されると、描き直しの経路を確かめたことにならない",
                file: file,
                line: line
            )
        }
    }

    @MainActor
    private func findCustomCellView(in view: UIView) -> CustomCellView? {
        if let found = view as? CustomCellView { return found }
        return view.subviews.lazy.compactMap { self.findCustomCellView(in: $0) }.first
    }

    /// 行の矢印の位置に、背景以外の画素が描かれているか。
    ///
    /// content は何も描かないので、この領域で色が揃わなければ矢印が描かれている。行の区切り線と
    /// 箱の角丸を拾わないよう、行の中央の高さで、末端余白を除いた帯だけを見る。
    @MainActor
    private func drawsArrow(_ row: CustomCellView) -> Bool {
        let area = CGRect(
            x: row.bounds.maxX - KsChevronAppearance.trailingMargin - 12,
            y: row.bounds.midY - 8,
            width: 12,
            height: 16
        )
        let width = Int(area.width)
        let height = Int(area.height)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let didDraw = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.translateBy(x: -area.minX, y: -area.minY)
            row.layer.render(in: context)
            return true
        }
        guard didDraw else { return false }
        let background = Array(pixels[0..<4])
        return stride(from: 0, to: pixels.count, by: 4).contains { offset in
            (0..<4).contains { abs(Int(pixels[offset + $0]) - Int(background[$0])) > 16 }
        }
    }
}

/// 行の状態を SwiftUI の外から動かすためのモデル。
@MainActor
private final class ArrowStateModel: ObservableObject {
    @Published var isOn = true
}

/// `ArrowStateModel` に追従して 1 行の一覧を組み直す View。
private struct ArrowStateHarness: View {
    @ObservedObject var model: ArrowStateModel
    let cell: (Bool) -> CustomCell

    var body: some View {
        let isOn = model.isOn
        KsSettingsView {
            ksSection("S") { cell(isOn) }
        }
        .style(.modern)
    }
}
#endif
