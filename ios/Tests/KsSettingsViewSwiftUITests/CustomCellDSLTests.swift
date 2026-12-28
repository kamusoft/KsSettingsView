// CustomCellDSLTests.swift
// KsSettingsViewSwiftUITests
//
// `CustomCell` の iOS DSL 経路（SectionBuilder への直書き・modifier チェーン・
// 安定 ID 採番・同値 content の no-rebind・SwiftUI の状態変化による矢印と content 内の View の出し入れ）を検証する。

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

    @MainActor
    private func assertArrowFollowsState(
        file: StaticString = #filePath,
        line: UInt = #line,
        cell: @escaping (Bool) -> CustomCell
    ) throws {
        try assertDrawingFollowsState(
            "矢印",
            expected: { $0 },
            file: file,
            line: line,
            cell: cell,
            actual: { self.drawsArrow($0) }
        )
    }

    // MARK: - SwiftUI の状態変化による content 内の View の出し入れ

    /// `if` で出し入れする View は、遷移を `.identity` にすると現れるたびに描かれる。
    @MainActor
    func test_contentのifで現れるViewは遷移をidentityにすると描かれる() throws {
        try assertDrawingFollowsState(
            "if の View",
            expected: { $0 },
            cell: { isOn in
                CustomCell(content: isOn) { isOn in
                    HStack(spacing: 0) {
                        if isOn { SlotMark().transition(.identity) }
                    }
                    .padding(.leading, SlotMark.leadingInset)
                    .frame(height: 44)
                }
            },
            actual: { self.drawsMark($0, slot: 0) }
        )
    }

    /// `if` / `else` で入れ替わる View は、両方の遷移を `.identity` にするとどちらも描かれる。
    @MainActor
    func test_contentのifとelseで入れ替わるViewは両方の遷移をidentityにすると描かれる() throws {
        try assertDrawingFollowsState(
            "[if の View, else の View]",
            expected: { [$0, !$0] },
            cell: { isOn in
                CustomCell(content: isOn) { isOn in
                    HStack(spacing: 0) {
                        if isOn {
                            SlotMark().transition(.identity)
                        } else {
                            SlotMark().padding(.leading, SlotMark.side).transition(.identity)
                        }
                    }
                    .padding(.leading, SlotMark.leadingInset)
                    .frame(height: 44)
                }
            },
            actual: { [self.drawsMark($0, slot: 0), self.drawsMark($0, slot: 1)] }
        )
    }

    /// `ForEach` に足した要素は、遷移を `.identity` にすると現れるたびに描かれる。
    @MainActor
    func test_contentのForEachに足した要素は遷移をidentityにすると描かれる() throws {
        try assertDrawingFollowsState(
            "[元からある要素, 足した要素]",
            expected: { [true, $0] },
            cell: { isOn in
                CustomCell(content: isOn ? [0, 1] : [0]) { items in
                    HStack(spacing: 0) {
                        ForEach(items, id: \.self) { _ in SlotMark().transition(.identity) }
                    }
                    .padding(.leading, SlotMark.leadingInset)
                    .frame(height: 44)
                }
            },
            actual: { [self.drawsMark($0, slot: 0), self.drawsMark($0, slot: 1)] }
        )
    }

    // MARK: - 状態変化と描画の照合

    /// SwiftUI の状態を true → false → true → false → true と動かし、そのたびに行に描かれたものが
    /// 状態に追随することを確かめる。
    ///
    /// SwiftUI の `updateUIViewController` から届く更新でだけ起きる描き漏らしを捉えるため、
    /// `KsSettingsView` を `UIHostingController` + `UIWindow` に載せて実経路で動かす。現れた View は
    /// 場所を取ったまま描かれないことがあるので、配置ではなく描画された画素で判定する。
    @MainActor
    private func assertDrawingFollowsState<Drawing: Equatable>(
        _ subject: String,
        expected: (Bool) -> Drawing,
        file: StaticString = #filePath,
        line: UInt = #line,
        cell: @escaping (Bool) -> CustomCell,
        actual: (CustomCellView) -> Drawing
    ) throws {
        let model = CellStateModel()
        let host = UIHostingController(rootView: CellStateHarness(model: model, cell: cell))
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
        awaitEqual("初期表示の\(subject)", expected: expected(true), in: window, file: file, line: line) {
            actual(row)
        }
        for isOn in [false, true, false, true] {
            model.isOn = isOn
            awaitEqual("状態 \(isOn) の\(subject)", expected: expected(isOn), in: window, file: file, line: line) {
                actual(row)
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
        return drawsSomething(row, in: area)
    }

    /// 行の先頭から数えて `slot` 番目の `SlotMark` の位置に、印が描かれているか。
    @MainActor
    private func drawsMark(_ row: CustomCellView, slot: Int) -> Bool {
        let area = CGRect(
            x: row.bounds.minX + SlotMark.leadingInset + CGFloat(slot) * SlotMark.side,
            y: row.bounds.midY - SlotMark.side / 2,
            width: SlotMark.side,
            height: SlotMark.side
        )
        return drawsSomething(row, in: area)
    }

    /// `area` の中に、隅の画素（行の背景）と違う色の画素があるか。
    @MainActor
    private func drawsSomething(_ row: CustomCellView, in area: CGRect) -> Bool {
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

/// 行の中で出し入れする印。四方に余白を持ち、隅の画素には行の背景が見える。
private struct SlotMark: View {
    static let side: CGFloat = 32
    /// 行の先頭から最初の印までの空き。箱の角丸を判定の領域に入れないために取る。
    static let leadingInset: CGFloat = 40

    var body: some View {
        Color.red
            .frame(width: 12, height: 12)
            .frame(width: Self.side, height: Self.side)
    }
}

/// 行の状態を SwiftUI の外から動かすためのモデル。
@MainActor
private final class CellStateModel: ObservableObject {
    @Published var isOn = true
}

/// `CellStateModel` に追従して 1 行の一覧を組み直す View。
private struct CellStateHarness: View {
    @ObservedObject var model: CellStateModel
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
