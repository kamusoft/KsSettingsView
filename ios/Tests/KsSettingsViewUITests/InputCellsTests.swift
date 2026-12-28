// InputCellsTests.swift
// KsSettingsViewUITests
//
// 入力系 Cell 5 種（EntryCell / PickerCell / NumberPickerCell / TimePickerCell / DatePickerCell）の
// bind / TwoWay / 共通フィールド / VisibilityAware / isEnabled / 再利用クリアを検証する。

#if canImport(UIKit)
import XCTest
import UIKit
import SwiftUI
import KsSettingsViewTestSupport
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class InputCellsTests: XCTestCase {

    // MARK: - id デフォルト値規約

    func test_入力系Cell5種_idデフォルトUUID自動採番() {
        XCTAssertNotEqual(EntryCell(title: "x", text: "").id, EntryCell(title: "x", text: "").id)
        XCTAssertNotEqual(
            PickerCell(title: "x", items: [], selectedIndex: nil).id,
            PickerCell(title: "x", items: [], selectedIndex: nil).id
        )
        XCTAssertNotEqual(
            NumberPickerCell(title: "x", value: 0).id,
            NumberPickerCell(title: "x", value: 0).id
        )
        XCTAssertNotEqual(
            TimePickerCell(title: "x", time: Date()).id,
            TimePickerCell(title: "x", time: Date()).id
        )
        XCTAssertNotEqual(
            DatePickerCell(title: "x", date: Date()).id,
            DatePickerCell(title: "x", date: Date()).id
        )
    }

    // MARK: - PickerSelectionMode 列挙

    func test_PickerSelectionMode_2ケース定義() {
        XCTAssertNotEqual(PickerSelectionMode.single, PickerSelectionMode.multiple)
        XCTAssertEqual(PickerSelectionMode.single, PickerSelectionMode.single)
    }

    // MARK: - EntryCell の基本

    func test_EntryCell_既定値() {
        let cell = EntryCell(title: "メモ", text: "")
        XCTAssertEqual(cell.keyboardType, .default)
        XCTAssertEqual(cell.isPassword, false)
        // textAlignment の既定は `.end`（AiForms `EntryCell.TextAlignmentProperty` の `TextAlignment.End` 準拠）
        XCTAssertEqual(cell.textAlignment, .end)
        XCTAssertNil(cell.maxLength)
        XCTAssertTrue(cell.isEnabled)
        XCTAssertTrue(cell.isVisible)
    }

    func test_EntryCell_withDSLID_withStyle_withIcon() {
        let original = EntryCell(title: "メモ", text: "hello")
        let newID = UUID()
        let withID = original.withDSLID(newID)
        XCTAssertEqual(withID.id, newID)
        XCTAssertEqual(withID.text, "hello")

        let newStyle = CellStyle(titleColor: .red)
        let withStyle = original.withStyle(newStyle)
        XCTAssertEqual(withStyle.style, newStyle)
        XCTAssertEqual(withStyle.id, original.id)

        let withIcon = original.withIcon(.systemName("pencil"))
        XCTAssertEqual(withIcon.icon, .systemName("pencil"))
    }

    func test_EntryCellView_renderでテキストが反映される() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "abc", placeholder: "入力してください")
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(view._textField.text, "abc")
        XCTAssertEqual(view._textField.placeholder, "入力してください")
    }

    func test_EntryCellView_keyboardTypeがNative型で直接反映される() {
        let view = EntryCellView()
        let cell = EntryCell(title: "電話", text: "", keyboardType: .phonePad)
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(view._textField.keyboardType, .phonePad)
    }

    func test_EntryCellView_isPasswordでisSecureTextEntryが切り替わる() {
        let view = EntryCellView()
        view.render(cell: EntryCell(title: "P", text: "", isPassword: true), theme: Theme())
        XCTAssertTrue(view._textField.isSecureTextEntry)
        view.render(cell: EntryCell(title: "P", text: "", isPassword: false), theme: Theme())
        XCTAssertFalse(view._textField.isSecureTextEntry)
    }

    func test_EntryCellView_accentColorがtintColorに反映される() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "", accentColor: .systemPink)
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(view._textField.tintColor, UIColor.systemPink)
    }

    func test_EntryCellView_TwoWay入力でcallbackが呼ばれる() {
        let view = EntryCellView()
        var captured: String?
        let cell = EntryCell(title: "メモ", text: "", onTextChanged: { captured = $0 })
        view.render(cell: cell, theme: Theme())
        view._simulateTextInput("abc")
        XCTAssertEqual(captured, "abc")
    }

    func test_EntryCellView_maxLength超過時はshouldChangeで拒否() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "abcde", maxLength: 5)
        view.render(cell: cell, theme: Theme())
        // delegate メソッド経由でテスト
        let tf = view._textField
        let result = view.textField(
            tf,
            shouldChangeCharactersIn: NSRange(location: 5, length: 0),
            replacementString: "f"
        )
        XCTAssertFalse(result, "5 文字到達後の追加入力は拒否される")
    }

    func test_EntryCellView_maxLengthがnilのときは無制限() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "abcdefghij")
        view.render(cell: cell, theme: Theme())
        let tf = view._textField
        let result = view.textField(
            tf,
            shouldChangeCharactersIn: NSRange(location: 10, length: 0),
            replacementString: "x"
        )
        XCTAssertTrue(result, "maxLength = nil なら入力は常に許可される")
    }

    func test_EntryCellView_isEnabledFalseでUITextFieldがdisabled() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "", isEnabled: false)
        view.render(cell: cell, theme: Theme())
        XCTAssertFalse(view._textField.isEnabled)
    }

    func test_EntryCellView_prepareForReuseで状態クリア() {
        let view = EntryCellView()
        view.render(cell: EntryCell(title: "メモ", text: "abc", onTextChanged: { _ in }), theme: Theme())
        view.prepareForReuse()
        XCTAssertNil(view.textChangedHandler)
        // UITextField.text は `nil` を設定しても空文字列を返す実装になっているため、
        // 「テキストが残っていない」ことを `isEmpty` で判定する。
        XCTAssertTrue((view._textField.text ?? "").isEmpty)
    }

    func test_EntryCell_VisibilityAware準拠() {
        let cell = EntryCell(title: "x", text: "", isVisible: false)
        let aware = cell as VisibilityAware
        XCTAssertFalse(aware.isVisible)
    }

    func test_EntryCell_共通フィールドのEquatable() {
        let id = UUID()
        let a = EntryCell(id: id, title: "x", text: "v")
        let b = EntryCell(id: id, title: "x", text: "v")
        XCTAssertEqual(a, b)
        let c = EntryCell(id: id, title: "x", text: "w")
        XCTAssertNotEqual(a, c)
    }

    // MARK: - EntryCell の placeholder 色

    func test_EntryCellView_placeholder色指定で指定色のattributed表示になる() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "", placeholder: "入力してください", placeholderColor: .systemPink)
        view.render(cell: cell, theme: Theme())

        XCTAssertEqual(view._textField.attributedPlaceholder?.string, "入力してください")
        XCTAssertEqual(placeholderColor(of: view), UIColor.systemPink)
    }

    func test_EntryCellView_placeholder色未指定はプレーン表示のまま() {
        let view = EntryCellView()
        let cell = EntryCell(title: "メモ", text: "", placeholder: "入力してください")
        view.render(cell: cell, theme: Theme())

        XCTAssertEqual(view._textField.placeholder, "入力してください")
        assertSystemDefaultPlaceholderColor(view, "色を指定しないとシステム既定色で描画される")
    }

    func test_EntryCellView_placeholder色はCellStyleとThemeから解決される() {
        let styleColor = UIColor.systemGreen
        let themeColor = UIColor.systemBlue

        let fromCell = EntryCellView()
        fromCell.render(
            cell: EntryCell(
                style: CellStyle(placeholderColor: styleColor),
                title: "メモ",
                text: "",
                placeholder: "p",
                placeholderColor: .systemPink
            ),
            theme: Theme(cellPlaceholderColor: themeColor)
        )
        XCTAssertEqual(placeholderColor(of: fromCell), UIColor.systemPink, "Cell 固有値が最優先")

        let fromStyle = EntryCellView()
        fromStyle.render(
            cell: EntryCell(style: CellStyle(placeholderColor: styleColor), title: "メモ", text: "", placeholder: "p"),
            theme: Theme(cellPlaceholderColor: themeColor)
        )
        XCTAssertEqual(placeholderColor(of: fromStyle), styleColor, "Cell 固有値がなければ CellStyle")

        let fromTheme = EntryCellView()
        fromTheme.render(
            cell: EntryCell(title: "メモ", text: "", placeholder: "p"),
            theme: Theme(cellPlaceholderColor: themeColor)
        )
        XCTAssertEqual(placeholderColor(of: fromTheme), themeColor, "CellStyle もなければ Theme")
    }

    func test_EntryCellView_placeholder色指定時のfontは入力テキストと同じ実効fontになる() {
        let valueFont = UIFont.systemFont(ofSize: 21, weight: .bold)
        let view = EntryCellView()
        let cell = EntryCell(
            style: CellStyle(valueTextFont: valueFont),
            title: "メモ",
            text: "",
            placeholder: "入力してください",
            placeholderColor: .systemPink
        )
        view.render(cell: cell, theme: Theme())

        let attributedFont: UIFont? = placeholderAttribute(of: view, .font)
        XCTAssertEqual(attributedFont, valueFont)
        XCTAssertEqual(view._textField.font, valueFont, "入力テキストと同じ font を使う")
    }

    func test_EntryCellView_入力済みテキストの色にplaceholder色は影響しない() {
        let view = EntryCellView()
        let cell = EntryCell(
            style: CellStyle(valueTextColor: .systemGreen),
            title: "メモ",
            text: "abc",
            placeholder: "入力してください",
            placeholderColor: .systemPink
        )
        view.render(cell: cell, theme: Theme())

        XCTAssertEqual(view._textField.textColor, UIColor.systemGreen)
        XCTAssertEqual(placeholderColor(of: view), UIColor.systemPink)
    }

    func test_EntryCellView_明示したplaceholder色は無効状態でも変わらない() {
        let view = EntryCellView()
        let cell = EntryCell(
            title: "メモ",
            text: "abc",
            placeholder: "入力してください",
            placeholderColor: .systemPink,
            isEnabled: false
        )
        view.render(cell: cell, theme: Theme(disabledTextColor: .lightGray))

        XCTAssertEqual(placeholderColor(of: view), UIColor.systemPink)
        XCTAssertEqual(view._textField.textColor, UIColor.lightGray, "無効時の重ねは入力テキストにだけ効く")
    }

    func test_EntryCellView_再利用で前の行のplaceholder色が残らない() {
        let view = EntryCellView()
        view.render(
            cell: EntryCell(title: "メモ", text: "", placeholder: "色つき", placeholderColor: .systemPink),
            theme: Theme()
        )
        XCTAssertEqual(placeholderColor(of: view), UIColor.systemPink)

        view.prepareForReuse()
        XCTAssertNil(view._textField.attributedPlaceholder, "再利用直後に placeholder が残らない")

        view.render(cell: EntryCell(title: "メモ", text: "", placeholder: "色なし"), theme: Theme())
        XCTAssertEqual(view._textField.placeholder, "色なし")
        assertSystemDefaultPlaceholderColor(view, "色未指定の Cell はシステム既定色に戻る")
    }

    func test_EntryCellView_色指定から未指定への再bindでプレーン表示に戻る() {
        let view = EntryCellView()
        view.render(
            cell: EntryCell(title: "メモ", text: "", placeholder: "p", placeholderColor: .systemPink),
            theme: Theme()
        )
        view.render(cell: EntryCell(title: "メモ", text: "", placeholder: "p"), theme: Theme())

        assertSystemDefaultPlaceholderColor(view)
    }

    func test_EntryCellView_placeholder文字列nilなら色指定があってもplaceholderを持たない() {
        let view = EntryCellView()
        view.render(
            cell: EntryCell(title: "メモ", text: "", placeholder: nil, placeholderColor: .systemPink),
            theme: Theme()
        )

        XCTAssertNil(view._textField.attributedPlaceholder)
        XCTAssertNil(view._textField.placeholder)
        XCTAssertTrue(view._textField.isEnabled, "入力欄は通常どおり動作する")
    }

    func test_EntryCellView_placeholder空文字列は色指定があっても安全に描画される() {
        let view = EntryCellView()
        view.render(
            cell: EntryCell(title: "メモ", text: "", placeholder: "", placeholderColor: .systemPink),
            theme: Theme()
        )

        XCTAssertEqual(view._textField.attributedPlaceholder?.string ?? "", "")
    }

    func test_applyTheme経由のTheme変更で表示中のplaceholder色が追従する() {
        let root = SettingsRoot(sections: [
            Section(cells: [EntryCell(title: "メモ", text: "", placeholder: "入力してください")])
        ])
        let (controller, cv, window) = hostEntryController(
            root: root,
            theme: Theme(cellPlaceholderColor: .systemGreen)
        )
        defer { window.isHidden = true }

        XCTAssertEqual(placeholderColor(of: entryCell(cv)), UIColor.systemGreen)

        controller.applyTheme(Theme(cellPlaceholderColor: .systemPink))
        awaitEqual(
            "表示中の行の placeholder 色が新しい Theme へ追従する",
            expected: UIColor.systemPink as UIColor?,
            in: cv,
            actual: { placeholderColor(of: entryCell(cv)) }
        )

        XCTAssertEqual(
            placeholderColor(of: entryCell(cv)), UIColor.systemPink,
            "表示中の行の placeholder 色が新しい Theme に追従する"
        )
    }

    func test_EntryCell_placeholderColorだけ異なると非同値() {
        let id = UUID()
        let base = EntryCell(id: id, title: "x", text: "v", placeholder: "p")
        let colored = EntryCell(id: id, title: "x", text: "v", placeholder: "p", placeholderColor: .systemPink)
        XCTAssertNotEqual(base, colored)

        let other = EntryCell(id: id, title: "x", text: "v", placeholder: "p", placeholderColor: .systemGreen)
        XCTAssertNotEqual(colored, other)
    }

    func test_CellStyleとThemeのplaceholderColorだけ異なると非同値() {
        XCTAssertNotEqual(CellStyle(), CellStyle(placeholderColor: .systemPink))
        XCTAssertNotEqual(CellStyle(placeholderColor: .systemPink), CellStyle(placeholderColor: .systemGreen))
        XCTAssertNotEqual(Theme(), Theme(cellPlaceholderColor: .systemPink))
        XCTAssertNotEqual(Theme(cellPlaceholderColor: .systemPink), Theme(cellPlaceholderColor: .systemGreen))
    }

    // MARK: - placeholder 検証ヘルパ

    /// 表示中の placeholder に載っている文字色。プレーン表示（色未指定）では `nil`。
    private func placeholderColor(of view: EntryCellView) -> UIColor? {
        return placeholderAttribute(of: view, .foregroundColor)
    }

    /// placeholder が「色を指定していない `UITextField` と同じ既定色」で描画されることを確かめる。
    ///
    /// プレーン表示の placeholder には UIKit が既定色（動的カラー）を載せるため、素の
    /// `UITextField` から取り出した同じ既定色と照合する。動的カラーは解決後の値で比較する。
    private func assertSystemDefaultPlaceholderColor(
        _ view: EntryCellView,
        _ message: String = "システム既定色で描画される",
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let reference = UITextField()
        reference.placeholder = "x"
        let expected = reference.attributedPlaceholder?
            .attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor
        XCTAssertNotNil(expected, "素の UITextField から既定色を取得できる", file: file, line: line)
        let traits = UITraitCollection(userInterfaceStyle: .light)
        XCTAssertEqual(
            placeholderColor(of: view)?.resolvedColor(with: traits),
            expected?.resolvedColor(with: traits),
            message,
            file: file, line: line
        )
    }

    /// 表示中の placeholder の先頭文字に載っている属性を取り出す。
    private func placeholderAttribute<T>(of view: EntryCellView, _ key: NSAttributedString.Key) -> T? {
        guard let attributed = view._textField.attributedPlaceholder, attributed.length > 0 else {
            return nil
        }
        return attributed.attribute(key, at: 0, effectiveRange: nil) as? T
    }

    /// Controller を window に載せ、行の実描画を確定させる。
    private func hostEntryController(
        root: SettingsRoot,
        theme: Theme
    ) -> (KsSettingsViewController, UICollectionView, UIWindow) {
        let controller = KsSettingsViewController(root: root, theme: theme)
        let size = CGSize(width: 375, height: 600)
        let hostView = controller.view!
        hostView.frame = CGRect(origin: .zero, size: size)
        let window = UIWindow(frame: hostView.frame)
        window.addSubview(hostView)
        window.makeKeyAndVisible()
        hostView.layoutIfNeeded()
        let cv = controller.internalCollectionView
        cv.frame = CGRect(origin: .zero, size: size)
        awaitNonNil(
            "先頭行の EntryCellView が実描画される",
            in: cv,
            produce: { cv.cellForItem(at: IndexPath(item: 0, section: 0)) as? EntryCellView }
        )
        return (controller, cv, window)
    }

    /// 先頭 Section の先頭行に表示されている `EntryCellView` を取り出す。
    private func entryCell(_ cv: UICollectionView) -> EntryCellView {
        guard let cell = cv.cellForItem(at: IndexPath(item: 0, section: 0)) as? EntryCellView else {
            fatalError("先頭行の EntryCellView が表示されていない")
        }
        return cell
    }

    // MARK: - PickerCell（単一）

    func test_PickerCell_既定値() {
        let cell = PickerCell(title: "x", items: ["A", "B"], selectedIndex: 0)
        XCTAssertEqual(cell.selectionMode, .single)
        XCTAssertEqual(cell.selectedIndex, 0)
        XCTAssertEqual(cell.selectedIndices, [])
        XCTAssertEqual(cell.maxSelectedNumber, 0)
    }

    func test_PickerCell_effectiveValueText_単一() {
        let cell = PickerCell(
            title: "テーマ",
            items: ["ライト", "ダーク"],
            selectedIndex: 1
        )
        XCTAssertEqual(cell.effectiveValueText(), "ダーク")
    }

    func test_PickerCell_effectiveValueText_明示指定が優先() {
        let cell = PickerCell(
            title: "テーマ",
            valueText: "カスタム",
            items: ["ライト", "ダーク"],
            selectedIndex: 0
        )
        XCTAssertEqual(cell.effectiveValueText(), "カスタム")
    }

    func test_PickerCell_effectiveValueText_複数_カンマ連結() {
        let cell = PickerCell(
            title: "通知種別",
            items: ["メール", "プッシュ", "SMS"],
            selectedIndices: Set([0, 2])
        )
        XCTAssertEqual(cell.effectiveValueText(), "メール, SMS")
    }

    func test_PickerCellView_renderでvalueText自動表示() {
        let view = PickerCellView()
        let cell = PickerCell(title: "テーマ", items: ["ライト", "ダーク", "自動"], selectedIndex: 1)
        view.render(cell: cell, theme: Theme())
        // valueText の配置検証は test_PickerCellView_valueTextは行内でchevronはアクセサリ列 が担う。
        // ここでは render 時に内部へ Cell が保持されることだけを確認する。
        XCTAssertEqual(view._lastCell?.title, "テーマ")
    }

    // MARK: - 2 系統配置（行内 trailing と Cell 級アクセサリ）

    /// Picker 系 renderer 共通の配線検証ヘルパ。
    /// value label が行内（`contentStack`）に 1 個だけ置かれ、chevron は Cell 級アクセサリ列
    /// （`accessoryHolder`）に置かれて行内には混ざらないことを確かめる。
    private func assertPickerValueInlineAndChevronInAccessory(
        _ view: KsListCellBase,
        expectedValueText: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // 行内 trailing: titleLabel の後ろに value label が 1 個
        let valueLabels = view.contentStack.arrangedSubviews
            .compactMap { $0 as? UILabel }
            .filter { $0 !== view.titleLabel }
        XCTAssertEqual(valueLabels.count, 1, "value label は行内 (contentStack) に 1 個", file: file, line: line)
        XCTAssertEqual(valueLabels.first?.text, expectedValueText, file: file, line: line)
        // Cell 級アクセサリ: chevron は accessoryHolder に 1 個
        XCTAssertEqual(
            view.accessoryHolder.arrangedSubviews.count,
            1,
            "chevron は accessoryHolder に 1 個だけ置かれる",
            file: file,
            line: line
        )
        XCTAssertTrue(
            view.accessoryHolder.arrangedSubviews.first is UIImageView,
            "chevron は makeChevronView() 由来の UIImageView",
            file: file,
            line: line
        )
        XCTAssertFalse(view.accessoryHolder.isHidden, "アクセサリありなので holder は表示される", file: file, line: line)
        // chevron は行内には置かれない
        XCTAssertFalse(
            view.contentStack.arrangedSubviews.contains { $0 is UIImageView },
            "chevron は contentStack には置かれない",
            file: file,
            line: line
        )
    }

    private func displayedPickerValue(_ view: KsListCellBase) -> String? {
        view.contentStack.arrangedSubviews
            .compactMap { $0 as? UILabel }
            .first { $0 !== view.titleLabel }?
            .text
    }

    func test_PickerCellView_valueTextは行内でchevronはアクセサリ列() {
        let view = PickerCellView()
        let cell = PickerCell(title: "テーマ", items: ["ライト", "ダーク", "自動"], selectedIndex: 1)
        view.render(cell: cell, theme: Theme())
        assertPickerValueInlineAndChevronInAccessory(view, expectedValueText: "ダーク")
    }

    func test_NumberPickerCellView_valueTextは行内でchevronはアクセサリ列() {
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(title: "音量", value: 60)
        view.render(cell: cell, theme: Theme())
        assertPickerValueInlineAndChevronInAccessory(view, expectedValueText: "60")
    }

    func test_TimePickerCellView_valueTextは行内でchevronはアクセサリ列() {
        let view = TimePickerCellView()
        let time = Calendar.current.date(bySettingHour: 7, minute: 30, second: 0, of: Date())!
        let cell = TimePickerCell(title: "アラーム", time: time, format: "HH:mm")
        view.render(cell: cell, theme: Theme())
        assertPickerValueInlineAndChevronInAccessory(view, expectedValueText: "07:30")
    }

    func test_DatePickerCellView_valueTextは行内でchevronはアクセサリ列() {
        let view = DatePickerCellView()
        let date = Calendar.current.date(from: DateComponents(year: 2000, month: 12, day: 31))!
        let cell = DatePickerCell(title: "誕生日", date: date)
        view.render(cell: cell, theme: Theme())
        assertPickerValueInlineAndChevronInAccessory(view, expectedValueText: "2000/12/31")
    }

    /// EntryCell の入力フィールドは行内（`contentStack`）に置かれ、Cell 級アクセサリの領域は
    /// 確保されない（`accessoryHolder` は空かつ非表示）ことを検証する。
    func test_EntryCellView_入力フィールドは行内でアクセサリ列は空() {
        let view = EntryCellView()
        let cell = EntryCell(title: "名前", text: "abc")
        view.render(cell: cell, theme: Theme())
        XCTAssertTrue(
            view._textField.isDescendant(of: view.contentStack),
            "入力フィールドは contentStack 内（行内 trailing）に配置される"
        )
        XCTAssertTrue(
            view.accessoryHolder.arrangedSubviews.isEmpty,
            "EntryCell は Cell 級アクセサリを持たない"
        )
        XCTAssertTrue(view.accessoryHolder.isHidden, "アクセサリ用の空領域は残らない")
    }

    // MARK: - PickerListViewController（モーダル）

    func test_PickerListViewController_単一選択() {
        var picked: Int?
        let vc = PickerListViewController(
            items: ["A", "B", "C"].map { PickerItem(text: $0) },
            selectionMode: .single,
            selectedIndex: 0,
            selectedIndices: [],
            maxSelectedNumber: 0,
            navigationTitle: nil,
            theme: Theme(),
            cellStyle: CellStyle(),
            cellAccentColor: nil,
            onSingleDone: { picked = $0 },
            onMultiDone: nil
        )
        vc.loadViewIfNeeded()
        vc._simulateSelect(1)
        XCTAssertEqual(picked, 1)
    }

    func test_PickerListViewController_複数選択_完了で確定() {
        var picked: Set<Int>?
        let vc = PickerListViewController(
            items: ["A", "B", "C"].map { PickerItem(text: $0) },
            selectionMode: .multiple,
            selectedIndex: nil,
            selectedIndices: [0],
            maxSelectedNumber: 0,
            navigationTitle: nil,
            theme: Theme(),
            cellStyle: CellStyle(),
            cellAccentColor: nil,
            onSingleDone: nil,
            onMultiDone: { picked = $0 }
        )
        vc.loadViewIfNeeded()
        vc._simulateSelect(1)
        vc._simulateSelect(2)
        vc._simulateDone()
        XCTAssertEqual(picked, Set([0, 1, 2]))
    }

    func test_PickerListViewController_複数選択_maxSelectedNumber上限超過は無視() {
        var picked: Set<Int>?
        let vc = PickerListViewController(
            items: ["A", "B", "C", "D"].map { PickerItem(text: $0) },
            selectionMode: .multiple,
            selectedIndex: nil,
            selectedIndices: [0, 1],
            maxSelectedNumber: 2,
            navigationTitle: nil,
            theme: Theme(),
            cellStyle: CellStyle(),
            cellAccentColor: nil,
            onSingleDone: nil,
            onMultiDone: { picked = $0 }
        )
        vc.loadViewIfNeeded()
        vc._simulateSelect(2) // 上限超過 → 無視
        vc._simulateDone()
        XCTAssertEqual(picked, Set([0, 1]))
    }

    // MARK: - NumberPickerCell

    func test_NumberPickerCell_既定値() {
        let cell = NumberPickerCell(title: "音量", value: 50)
        XCTAssertEqual(cell.min, 0)
        XCTAssertEqual(cell.max, 100)
        XCTAssertEqual(cell.step, 1)
    }

    func test_NumberPickerCell_effectiveValueText_自動() {
        let cell = NumberPickerCell(title: "音量", value: 75)
        XCTAssertEqual(cell.effectiveValueText(), "75")
    }

    func test_NumberPickerCell_effectiveValueText_明示優先() {
        let cell = NumberPickerCell(title: "音量", valueText: "中", value: 50)
        XCTAssertEqual(cell.effectiveValueText(), "中")
    }

    func test_NumberPickerCellView_render_lastCell保持() {
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(title: "音量", value: 60)
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(view._lastCell?.value, 60)
    }

    func test_NumberPickerCellView_doneで選択値が通知される() {
        var captured: Int?
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(
            title: "音量",
            min: 0, max: 100, step: 5,
            value: 50,
            onValueChanged: { captured = $0 }
        )
        view.render(cell: cell, theme: Theme())
        view._simulateSelect(value: 75)
        view._simulateDone()
        XCTAssertEqual(captured, 75)
    }

    func test_NumberPickerCellView_unit_valueTextに反映() {
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(title: "サイズ", value: 15, unit: "px")
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(cell.effectiveValueText(), "15 px")
    }

    func test_NumberPickerCellView_unit_PickerUI各行にsuffix() {
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(title: "サイズ", min: 10, max: 20, step: 1, value: 15, unit: "px")
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(view._pickerTitle(forRow: 0), "10 px")
        XCTAssertEqual(view._pickerTitle(forRow: 5), "15 px")
    }

    func test_NumberPickerCellView_unit空のとき数字のみ() {
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(title: "個数", min: 0, max: 5, value: 3)
        view.render(cell: cell, theme: Theme())
        XCTAssertEqual(cell.effectiveValueText(), "3")
        XCTAssertEqual(view._pickerTitle(forRow: 3), "3")
    }

    func test_NumberPickerCellView_cancelで元値に戻る() {
        var captured: Int?
        let view = NumberPickerCellView()
        let cell = NumberPickerCell(
            title: "音量",
            min: 0, max: 100, step: 5,
            value: 50,
            onValueChanged: { captured = $0 }
        )
        view.render(cell: cell, theme: Theme())
        view._simulateSelect(value: 75)
        view._simulateCancel()
        // Cancel 後は onValueChanged は呼ばれない
        XCTAssertNil(captured)
        // 内部選択は元値に戻る
        XCTAssertEqual(view._currentValue, 50)
    }

    func test_NumberPickerCellView_isEnabledFalseでtapHandlerがnil() {
        let view = NumberPickerCellView()
        view.render(cell: NumberPickerCell(title: "x", value: 0, isEnabled: false), theme: Theme())
        XCTAssertNil(view.tapHandler)
    }

    // MARK: - TimePickerCell

    func test_TimePickerCell_既定format() {
        let cell = TimePickerCell(title: "アラーム", time: Date())
        XCTAssertEqual(cell.format, "HH:mm")
    }

    func test_TimePickerCell_effectiveValueText_format反映() {
        let cal = Calendar.current
        let d = cal.date(bySettingHour: 7, minute: 30, second: 0, of: Date())!
        let cell = TimePickerCell(title: "アラーム", time: d, format: "HH:mm")
        XCTAssertEqual(cell.effectiveValueText(), "07:30")
    }

    func test_UserInterfaceLocale_アプリ単位言語を端末地域と組み合わせる() {
        let locale = UserInterfaceLocale.resolve(
            preferredLanguages: ["ja-JP"],
            regionalLocale: Locale(identifier: "en_US")
        )
        XCTAssertEqual(locale.language.languageCode?.identifier, "ja")
        XCTAssertEqual(locale.region?.identifier, "US")
    }

    func test_CachedDateFormatter_Localeごとに午前午後表記を切り替える() {
        let date = Calendar(identifier: .gregorian).date(
            from: DateComponents(year: 2026, month: 1, day: 1, hour: 22, minute: 15)
        )!
        XCTAssertEqual(
            CachedDateFormatter.string(from: date, format: "h:mm a", locale: Locale(identifier: "ja_JP")),
            "10:15 午後"
        )
        XCTAssertEqual(
            CachedDateFormatter.string(from: date, format: "h:mm a", locale: Locale(identifier: "en_US")),
            "10:15 PM"
        )
    }

    func test_CachedDateFormatter_同じformatでもLocaleが違えば別instanceを使う() {
        let japanese = CachedDateFormatter.formatter(for: "MMMM", locale: Locale(identifier: "ja_JP"))
        let english = CachedDateFormatter.formatter(for: "MMMM", locale: Locale(identifier: "en_US"))
        XCTAssertFalse(japanese === english)
    }

    func test_TimePickerCell_effectiveValueText_明示値をLocale変換しない() {
        let cell = TimePickerCell(title: "アラーム", valueText: "CUSTOM", time: Date(), format: "h:mm a")
        XCTAssertEqual(cell.effectiveValueText(), "CUSTOM")
    }

    func test_TimePickerCellView_lastCell保持() {
        let view = TimePickerCellView()
        let cell = TimePickerCell(title: "アラーム", time: Date())
        view.render(cell: cell, theme: Theme())
        XCTAssertNotNil(view._lastCell)
    }

    func test_TimePickerCellView_Locale通知で表示更新し未確定選択と時制を保持する() {
        let calendar = Calendar(identifier: .gregorian)
        let original = calendar.date(
            from: DateComponents(year: 2026, month: 1, day: 1, hour: 22, minute: 15)
        )!
        let pending = calendar.date(
            from: DateComponents(year: 2026, month: 1, day: 1, hour: 23, minute: 45)
        )!
        var locale = Locale(identifier: "en_US")
        var captured: Date?
        let view = TimePickerCellView()
        view._setLocaleProviderForTesting { locale }
        view.render(
            cell: TimePickerCell(
                title: "Time",
                time: original,
                format: "h:mm a",
                is24Hour: false,
                onValueChanged: { captured = $0 }
            ),
            theme: Theme()
        )
        XCTAssertEqual(displayedPickerValue(view), "10:15 PM")
        XCTAssertEqual(view._pickerLocale?.language.languageCode?.identifier, "en")
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), false)

        view._simulateChange(to: pending)
        locale = Locale(identifier: "ja_JP")
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)

        XCTAssertEqual(displayedPickerValue(view), "10:15 午後")
        XCTAssertEqual(view._pickerLocale?.language.languageCode?.identifier, "ja")
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), false)
        XCTAssertEqual(
            calendar.dateComponents([.hour, .minute], from: view._currentPickerDate),
            DateComponents(hour: 23, minute: 45)
        )

        view._simulateDone()
        XCTAssertEqual(
            calendar.dateComponents([.hour, .minute], from: captured ?? Date()),
            DateComponents(hour: 23, minute: 45)
        )
    }

    func test_TimePickerCellView_Locale通知でも明示valueTextを保持する() {
        var locale = Locale(identifier: "en_US")
        let view = TimePickerCellView()
        view._setLocaleProviderForTesting { locale }
        view.render(
            cell: TimePickerCell(title: "Time", valueText: "CUSTOM", time: Date(), format: "h:mm a"),
            theme: Theme()
        )
        locale = Locale(identifier: "ja_JP")
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        XCTAssertEqual(displayedPickerValue(view), "CUSTOM")
    }

    // MARK: - TimePickerCell の時制 (is24Hour)

    /// Locale が picker に与える時制を、実際の時刻書式パターンから判定する。
    /// `j` は「その Locale の時制に従う時」を表すテンプレートで、24時間制なら `H` / `k`、
    /// 12時間制なら `h` / `K` に解決される。
    private func resolvedIs24Hour(_ locale: Locale?) -> Bool? {
        guard let locale else { return nil }
        guard let pattern = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) else {
            return nil
        }
        if pattern.contains("H") || pattern.contains("k") { return true }
        if pattern.contains("h") || pattern.contains("K") { return false }
        return nil
    }

    func test_TimePickerCell_既定is24Hourは24時間制() {
        XCTAssertTrue(TimePickerCell(title: "アラーム", time: Date()).is24Hour)
    }

    func test_TimePickerCell_is24Hourは等価判定とhashに参加する() {
        let time = Calendar.current.date(bySettingHour: 14, minute: 30, second: 0, of: Date())!
        let id = UUID()
        let base = TimePickerCell(id: id, title: "就寝", time: time)
        let twelveHour = TimePickerCell(id: id, title: "就寝", time: time, is24Hour: false)
        XCTAssertNotEqual(base, twelveHour)
        XCTAssertNotEqual(base.hashValue, twelveHour.hashValue)
        XCTAssertEqual(base, TimePickerCell(id: id, title: "就寝", time: time, is24Hour: true))
    }

    func test_TimePickerCell_withDSLID_withStyle_withIconはis24Hourを保つ() {
        let cell = TimePickerCell(title: "就寝", time: Date(), is24Hour: false)
        XCTAssertFalse(cell.withDSLID(UUID()).is24Hour)
        XCTAssertFalse(cell.withStyle(CellStyle()).is24Hour)
        XCTAssertFalse(cell.withIcon(nil).is24Hour)
    }

    /// 端末 Locale が 12 時間制 (en_US) でも 24 時間制 (ja_JP) でも、時制は指定どおりに決まる。
    func test_HourCycleLocale_時制は基準Localeの既定時制に依存しない() {
        let twelveHourBase = Locale(identifier: "en_US")
        let twentyFourHourBase = Locale(identifier: "ja_JP")
        // 前提: 基準 Locale 自身の既定時制は互いに逆であること
        XCTAssertEqual(resolvedIs24Hour(twelveHourBase), false)
        XCTAssertEqual(resolvedIs24Hour(twentyFourHourBase), true)

        XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: true, base: twelveHourBase)), true)
        XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: false, base: twelveHourBase)), false)
        XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: true, base: twentyFourHourBase)), true)
        XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: false, base: twentyFourHourBase)), false)
    }

    /// 端末 Locale 基準 (キャッシュ経路) でも両方の時制が正しく得られ、繰り返し呼んでも変わらない。
    func test_HourCycleLocale_端末Locale基準でも両方の時制が得られる() {
        for _ in 0..<3 {
            XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: true)), true)
            XCTAssertEqual(resolvedIs24Hour(HourCycleLocale.forcing(is24Hour: false)), false)
        }
        // 言語は端末 Locale のまま保たれる
        XCTAssertEqual(
            HourCycleLocale.forcing(is24Hour: false).language.languageCode,
            Locale.current.language.languageCode
        )
    }

    func test_TimePickerCellView_既定は24時間制のpicker() {
        let view = TimePickerCellView()
        view.render(cell: TimePickerCell(title: "アラーム", time: Date()), theme: Theme())
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), true)
    }

    func test_TimePickerCellView_is24Hourfalseは12時間制のpickerで初期値はcellのtime() {
        let time = Calendar.current.date(bySettingHour: 14, minute: 30, second: 0, of: Date())!
        let view = TimePickerCellView()
        view.render(cell: TimePickerCell(title: "就寝", time: time, is24Hour: false), theme: Theme())
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), false)
        XCTAssertEqual(view._currentPickerDate, time)
    }

    func test_TimePickerCellView_formatは時制に関与しない() {
        let time = Calendar.current.date(bySettingHour: 14, minute: 30, second: 0, of: Date())!
        let view = TimePickerCellView()
        let cell = TimePickerCell(title: "アラーム", time: time, format: "h:mm a")
        view.render(cell: cell, theme: Theme())
        // 行の valueText は format 通りの AM/PM 表記、picker は既定どおり 24時間制。
        XCTAssertEqual(cell.effectiveValueText(), CachedDateFormatter.string(from: time, format: "h:mm a"))
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), true)
    }

    func test_HourCycleLocale_時制の強制でも表記の言語は基準Localeを保つ() {
        let japanese = Locale(identifier: "ja_JP")
        let forced = HourCycleLocale.forcing(is24Hour: false, base: japanese)
        XCTAssertEqual(resolvedIs24Hour(forced), false)
        XCTAssertEqual(forced.language.languageCode?.identifier, "ja")
        let formatter = DateFormatter()
        formatter.locale = forced
        XCTAssertEqual(formatter.amSymbol, "午前")
        XCTAssertEqual(formatter.pmSymbol, "午後")
    }

    func test_TimePickerCellView_表示済みCellのis24Hour変更が次のpickerに反映される() {
        let id = UUID()
        let time = Calendar.current.date(bySettingHour: 14, minute: 30, second: 0, of: Date())!
        let view = TimePickerCellView()
        view.render(cell: TimePickerCell(id: id, title: "就寝", time: time), theme: Theme())
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), true)

        view.render(cell: TimePickerCell(id: id, title: "就寝", time: time, is24Hour: false), theme: Theme())
        XCTAssertEqual(resolvedIs24Hour(view._pickerLocale), false)
    }

    func test_TimePickerCellView_12時間制でも確定値の往復が保たれる() {
        var captured: Date?
        let calendar = Calendar.current
        let base = calendar.date(from: DateComponents(year: 2026, month: 8, day: 28, hour: 14, minute: 30))!
        let view = TimePickerCellView()
        let cell = TimePickerCell(
            title: "就寝",
            time: base,
            is24Hour: false,
            onValueChanged: { captured = $0 }
        )
        view.render(cell: cell, theme: Theme())
        view._simulateChange(to: calendar.date(bySettingHour: 14, minute: 45, second: 0, of: base)!)
        view._simulateDone()

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: captured ?? Date())
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 8)
        XCTAssertEqual(components.day, 28)
        XCTAssertEqual(components.hour, 14)
        XCTAssertEqual(components.minute, 45)
    }

    // MARK: - DatePickerCell

    func test_DatePickerCell_既定format() {
        let cell = DatePickerCell(title: "誕生日", date: Date())
        XCTAssertEqual(cell.format, "yyyy/MM/dd")
        XCTAssertNil(cell.minDate)
        XCTAssertNil(cell.maxDate)
    }

    func test_DatePickerCell_effectiveValueText_format反映() {
        let d = Calendar.current.date(from: DateComponents(year: 2000, month: 12, day: 31))!
        let cell = DatePickerCell(title: "誕生日", date: d)
        XCTAssertEqual(cell.effectiveValueText(), "2000/12/31")
    }

    func test_CachedDateFormatter_Localeごとに月名を切り替える() {
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 15))!
        XCTAssertEqual(
            CachedDateFormatter.string(from: date, format: "MMMM", locale: Locale(identifier: "ja_JP")),
            "1月"
        )
        XCTAssertEqual(
            CachedDateFormatter.string(from: date, format: "MMMM", locale: Locale(identifier: "en_US")),
            "January"
        )
    }

    func test_DatePickerCell_effectiveValueText_明示値をLocale変換しない() {
        let cell = DatePickerCell(title: "誕生日", valueText: "CUSTOM", date: Date(), format: "MMMM")
        XCTAssertEqual(cell.effectiveValueText(), "CUSTOM")
    }

    func test_DatePickerCellView_wheelsのLocaleを切り替えられる() {
        let view = DatePickerCellView()
        view.render(cell: DatePickerCell(title: "誕生日", date: Date()), theme: Theme())
        view._applyLocaleForTesting(Locale(identifier: "ja_JP"))
        XCTAssertEqual(view._wheelsLocale?.language.languageCode?.identifier, "ja")
        view._applyLocaleForTesting(Locale(identifier: "en_US"))
        XCTAssertEqual(view._wheelsLocale?.language.languageCode?.identifier, "en")
    }

    func test_DatePickerCalendarSheetController_表示Localeをpickerへ適用する() {
        let vc = DatePickerCalendarSheetController(
            initial: Date(),
            minimumDate: nil,
            maximumDate: nil,
            pickerTitle: nil,
            todayText: nil,
            accentColor: nil,
            locale: Locale(identifier: "ja_JP"),
            onDone: { _ in }
        )
        vc.loadViewIfNeeded()
        XCTAssertEqual(vc._pickerLocale?.language.languageCode?.identifier, "ja")
    }

    func test_DatePickerCellView_Locale通知でWheels表示更新し未確定選択を保持する() {
        let calendar = Calendar(identifier: .gregorian)
        let original = calendar.date(from: DateComponents(year: 2026, month: 1, day: 15))!
        let pending = calendar.date(from: DateComponents(year: 2026, month: 2, day: 20))!
        var locale = Locale(identifier: "en_US")
        var captured: Date?
        let view = DatePickerCellView()
        view._setLocaleProviderForTesting { locale }
        view.render(
            cell: DatePickerCell(
                title: "Date",
                date: original,
                format: "MMMM",
                onValueChanged: { captured = $0 }
            ),
            theme: Theme()
        )
        XCTAssertEqual(displayedPickerValue(view), "January")
        XCTAssertEqual(view._wheelsLocale?.language.languageCode?.identifier, "en")

        view._simulateWheelsChange(to: pending)
        locale = Locale(identifier: "ja_JP")
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)

        XCTAssertEqual(displayedPickerValue(view), "1月")
        XCTAssertEqual(view._wheelsLocale?.language.languageCode?.identifier, "ja")
        XCTAssertEqual(
            calendar.dateComponents([.year, .month, .day], from: view._currentWheelsDate),
            DateComponents(year: 2026, month: 2, day: 20)
        )

        view._simulateWheelsDone()
        XCTAssertEqual(
            calendar.dateComponents([.year, .month, .day], from: captured ?? Date()),
            DateComponents(year: 2026, month: 2, day: 20)
        )
    }

    func test_DatePickerCellView_Locale通知でCalendar表示更新し未確定選択を保持する() {
        let calendar = Calendar(identifier: .gregorian)
        let original = calendar.date(from: DateComponents(year: 2026, month: 1, day: 15))!
        let pending = calendar.date(from: DateComponents(year: 2026, month: 2, day: 20))!
        var locale = Locale(identifier: "en_US")
        let view = DatePickerCellView()
        view._setLocaleProviderForTesting { locale }
        view.render(
            cell: DatePickerCell(
                title: "Date",
                date: original,
                format: "MMMM",
                uiStyle: .calendar
            ),
            theme: Theme()
        )
        let controller = try! XCTUnwrap(view._makeCalendarSheetControllerForTesting())
        view._registerCalendarControllerForTesting(controller)
        controller.loadViewIfNeeded()
        controller._simulateChange(to: pending)
        XCTAssertEqual(controller._pickerLocale?.language.languageCode?.identifier, "en")

        locale = Locale(identifier: "ja_JP")
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)

        XCTAssertEqual(displayedPickerValue(view), "1月")
        XCTAssertEqual(controller._pickerLocale?.language.languageCode?.identifier, "ja")
        XCTAssertEqual(
            calendar.dateComponents([.year, .month, .day], from: controller._currentDate),
            DateComponents(year: 2026, month: 2, day: 20)
        )
    }

    func test_DatePickerCellView_Locale通知でも明示valueTextを保持する() {
        var locale = Locale(identifier: "en_US")
        let view = DatePickerCellView()
        view._setLocaleProviderForTesting { locale }
        view.render(
            cell: DatePickerCell(title: "Date", valueText: "CUSTOM", date: Date(), format: "MMMM"),
            theme: Theme()
        )
        locale = Locale(identifier: "ja_JP")
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        XCTAssertEqual(displayedPickerValue(view), "CUSTOM")
    }

    func test_DatePickerCellView_lastCell保持() {
        let view = DatePickerCellView()
        let cell = DatePickerCell(title: "誕生日", date: Date())
        view.render(cell: cell, theme: Theme())
        XCTAssertNotNil(view._lastCell)
    }

    func test_DatePickerCellView_wheelsモード_doneで日付通知() {
        var captured: Date?
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView()
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueChanged: { captured = $0 }
        )
        view.render(cell: cell, theme: Theme())
        let new = Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!
        view._simulateWheelsChange(to: new)
        view._simulateWheelsDone()
        // year/month/day のみ反映、hour/minute/second は元値（cell.date）から継承
        let ymd = Calendar.current.dateComponents([.year, .month, .day], from: captured ?? Date())
        XCTAssertEqual(ymd.year, 2025)
        XCTAssertEqual(ymd.month, 6)
        XCTAssertEqual(ymd.day, 14)
    }

    func test_DatePickerCellView_wheelsモード_todayボタンで本日にセット() {
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView()
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            todayText: "今日"
        )
        view.render(cell: cell, theme: Theme())
        view._simulateWheelsToday()
        let today = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        let picked = Calendar.current.dateComponents([.year, .month, .day], from: view._currentWheelsDate)
        XCTAssertEqual(today.year, picked.year)
        XCTAssertEqual(today.month, picked.month)
        XCTAssertEqual(today.day, picked.day)
    }

    func test_DatePickerCellView_wheelsモード_cancelで元値に戻る() {
        var captured: Date?
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView()
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueChanged: { captured = $0 }
        )
        view.render(cell: cell, theme: Theme())
        let new = Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!
        view._simulateWheelsChange(to: new)
        view._simulateWheelsCancel()
        XCTAssertNil(captured, "Cancel 時は onValueChanged が呼ばれてはいけない")
        // Picker 内部の値は元に戻る
        let ymd = Calendar.current.dateComponents([.year, .month, .day], from: view._currentWheelsDate)
        XCTAssertEqual(ymd.year, 2020)
        XCTAssertEqual(ymd.month, 1)
        XCTAssertEqual(ymd.day, 1)
    }

    func test_DatePickerCell_uiStyle_既定はwheels() {
        let cell = DatePickerCell(title: "誕生日", date: Date())
        XCTAssertEqual(cell.uiStyle, .wheels)
    }

    func test_DatePickerCell_uiStyle_calendar指定() {
        let cell = DatePickerCell(title: "誕生日", date: Date(), uiStyle: .calendar)
        XCTAssertEqual(cell.uiStyle, .calendar)
    }

    func test_DatePickerCell_todayText_既定はnil() {
        let cell = DatePickerCell(title: "誕生日", date: Date())
        XCTAssertNil(cell.todayText)
    }

    func test_DatePickerCalendarSheetController_doneで日付通知() {
        var captured: Date?
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let vc = DatePickerCalendarSheetController(
            initial: d,
            minimumDate: nil,
            maximumDate: nil,
            pickerTitle: nil,
            todayText: nil,
            accentColor: nil,
            onDone: { captured = $0 }
        )
        vc.loadViewIfNeeded()
        let new = Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!
        vc._simulateChange(to: new)
        vc._simulateDone()
        let ymd = Calendar.current.dateComponents([.year, .month, .day], from: captured ?? Date())
        XCTAssertEqual(ymd.year, 2025)
        XCTAssertEqual(ymd.month, 6)
        XCTAssertEqual(ymd.day, 14)
    }

    // MARK: - 登録 API

    func test_registerInputCells_5種が登録される() {
        let registry = KsCellRegistry()
        registry.registerInputCells()
        // 各 Cell の resolveRendererType が成立することを検証する。
        let entry = EntryCell(title: "x", text: "")
        XCTAssertNotNil(registry.resolveRendererType(for: entry))
        let picker = PickerCell(title: "x", items: [], selectedIndex: nil)
        XCTAssertNotNil(registry.resolveRendererType(for: picker))
        let num = NumberPickerCell(title: "x", value: 0)
        XCTAssertNotNil(registry.resolveRendererType(for: num))
        let time = TimePickerCell(title: "x", time: Date())
        XCTAssertNotNil(registry.resolveRendererType(for: time))
        let date = DatePickerCell(title: "x", date: Date())
        XCTAssertNotNil(registry.resolveRendererType(for: date))
    }

    // MARK: - VisibilityAware 一括検証

    func test_入力系Cell5種_VisibilityAware準拠() {
        XCTAssertTrue((EntryCell(title: "x", text: "") as Any) is VisibilityAware)
        XCTAssertTrue((PickerCell(title: "x", items: [], selectedIndex: nil) as Any) is VisibilityAware)
        XCTAssertTrue((NumberPickerCell(title: "x", value: 0) as Any) is VisibilityAware)
        XCTAssertTrue((TimePickerCell(title: "x", time: Date()) as Any) is VisibilityAware)
        XCTAssertTrue((DatePickerCell(title: "x", date: Date()) as Any) is VisibilityAware)
    }

    // MARK: - AiForms 互換編集体験

    /// EntryCell は Done ツールバーを常時表示する。
    /// `UITextField.inputAccessoryView` に `UIToolbar` が設定され、末尾の `UIBarButtonItem` の
    /// `systemItem == .done` であること。
    func test_EntryCellView_inputAccessoryViewがDoneボタン付きUIToolbar() {
        let view = EntryCellView()
        let toolbar = view._textField.inputAccessoryView as? UIToolbar
        XCTAssertNotNil(toolbar, "inputAccessoryView は UIToolbar")
        let items = toolbar?.items ?? []
        XCTAssertFalse(items.isEmpty, "items が空でない")
        // 末尾の UIBarButtonItem が Done システムアイテムであること（target/action 経由で実装、
        // システムアイテムは action から判別困難なので action selector の名前で識別）。
        // バーアイテムの type 判定は description ベース（systemItem の直接 getter は public でない）で行う。
        if let lastItem = items.last {
            // UIBarButtonItem の description は "<UIBarButtonItem ... systemItem=Done>" 形式
            // （`UIBarButtonItem.SystemItem.done` の case 名は内部的に "Done" で出力される）。
            let desc = String(describing: lastItem)
            XCTAssertTrue(
                desc.localizedCaseInsensitiveContains("systemItem=Done")
                    || desc.localizedCaseInsensitiveContains("systemItem: Done")
                    || desc.localizedCaseInsensitiveContains("systemItem: done"),
                "items の末尾が systemItem .done であるはず — 実際: \(desc)"
            )
        }
    }

    /// リストのドラッグでキーボードを閉じる。
    /// `KsSettingsViewController.loadView()` 後、`collectionView.keyboardDismissMode == .onDrag`。
    func test_KsSettingsViewController_collectionView_keyboardDismissModeOnDrag() {
        let controller = KsSettingsViewController(root: SettingsRoot(), theme: Theme())
        // loadView() を強制的に走らせる
        controller.loadViewIfNeeded()
        XCTAssertEqual(controller.internalCollectionView.keyboardDismissMode, .onDrag)
    }

    /// Cell タップでテキストフィールドにフォーカスが当たる。
    /// `UIWindow.makeKeyAndVisible()` 上で `view.tapHandler?()` を呼ぶと `view._textField.isFirstResponder == true`。
    func test_EntryCellView_tapHandler呼び出しでtextFieldがbecomeFirstResponder() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let view = EntryCellView(frame: CGRect(x: 0, y: 0, width: 320, height: 60))
        let cell = EntryCell(title: "名前", text: "")
        view.render(cell: cell, theme: Theme())
        // window に view を載せて key window にする（becomeFirstResponder の成立条件）
        window.addSubview(view)
        window.makeKeyAndVisible()
        let handler = view.tapHandler
        XCTAssertNotNil(handler, "tapHandler は nil でない")
        handler?()
        // becomeFirstResponder() は MainActor 上の Task 経由で走るため、成立そのものを待つ。
        awaitCondition(
            "tapHandler 経由で UITextField が first responder になる",
            in: view,
            actual: { "isFirstResponder = \(view._textField.isFirstResponder)" },
            until: { view._textField.isFirstResponder }
        )
        XCTAssertTrue(
            view._textField.isFirstResponder,
            "tapHandler 呼び出しで UITextField が first responder になる"
        )
    }

    // MARK: - PickerCell の閉じ切り callback（構築経路ごとの保持）

    /// Renderer の配線と同一経路で選択面を組み立てる（`render` からの配線漏れも検出する）。
    private func makePickerSurface(for cell: PickerCell) throws -> PickerListViewController {
        let view = PickerCellView()
        view.render(cell: cell, theme: Theme())
        let vc = try XCTUnwrap(view._makeListViewControllerForTesting())
        vc.loadViewIfNeeded()
        return vc
    }

    func test_PickerCell_Binding経路_単一選択で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        var selected: Int? = nil
        let cell = PickerCell(
            title: "サイズ",
            items: ["A", "B", "C"],
            selectedIndex: Binding(get: { selected }, set: { selected = $0 }),
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        )

        try makePickerSurface(for: cell)._simulateSelect(1)

        XCTAssertEqual(selected, 1, "Binding へ値が書き戻される")
        XCTAssertEqual(log.events, ["completed(1)"], "書き戻しの後に閉じ切り callback が届く")
    }

    func test_PickerCell_Binding経路_複数選択で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        var selected: Set<Int> = []
        let cell = PickerCell(
            title: "通知種別",
            items: ["A", "B", "C"],
            selectedIndices: Binding(get: { selected }, set: { selected = $0 }),
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        )

        let vc = try makePickerSurface(for: cell)
        vc._simulateSelect(0)
        vc._simulateSelect(2)
        vc._simulateDone()

        XCTAssertEqual(selected, Set([0, 2]))
        XCTAssertEqual(log.events, ["completed([0, 2])"])
    }

    func test_PickerCell_object射影経路で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        var pickedName: String?
        let cell = PickerCell(
            title: "プラン",
            items: ["無料", "標準", "上位"].map { PickerOption(name: $0) },
            displayText: { $0.name },
            selectedIndex: 0,
            onItemSelected: { option in
                MainActor.assumeIsolated { pickedName = option.name }
            },
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        )

        try makePickerSurface(for: cell)._simulateSelect(2)

        XCTAssertEqual(pickedName, "上位", "元要素の書き戻しが先に走る")
        XCTAssertEqual(log.events, ["completed(2)"], "射影経路でも閉じ切り callback が届く")
    }

    func test_PickerCell_object射影のBinding経路で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        var selected: PickerOption? = nil
        let cell = PickerCell(
            title: "プラン",
            items: ["無料", "標準", "上位"].map { PickerOption(name: $0) },
            displayText: { $0.name },
            selectedItem: Binding(get: { selected }, set: { selected = $0 }),
            onSelectionCompleted: { [log] index in
                MainActor.assumeIsolated { log.record("completed(\(index))") }
            }
        )

        try makePickerSurface(for: cell)._simulateSelect(1)

        XCTAssertEqual(selected?.name, "標準")
        XCTAssertEqual(log.events, ["completed(1)"])
    }

    func test_PickerCell_String特殊化の複数選択経路で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        let cell = PickerCell(
            title: "通知種別",
            items: ["A", "B", "C"],
            selectedIndices: Set([0]),
            onMultiSelectionCompleted: { [log] set in
                MainActor.assumeIsolated { log.record("completed(\(set.sorted()))") }
            }
        )

        let vc = try makePickerSurface(for: cell)
        vc._simulateSelect(1)
        vc._simulateDone()

        XCTAssertEqual(log.events, ["completed([0, 1])"])
    }

    // MARK: - DatePickerCell の閉じ切り callback

    /// `DatePickerCellView.render` を経た配線でカレンダーシートの VC を組み立てる。
    private func makeCalendarSheet(
        for cell: DatePickerCell
    ) throws -> (view: DatePickerCellView, sheet: DatePickerCalendarSheetController) {
        let view = DatePickerCellView()
        view.render(cell: cell, theme: Theme())
        let sheet = try XCTUnwrap(view._makeCalendarSheetControllerForTesting())
        sheet.loadViewIfNeeded()
        return (view, sheet)
    }

    /// `y/M/d` の 3 成分を文字列化する（確定日付の同値比較用）。
    private func ymdText(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    func test_DatePickerCell_カレンダーのDoneで値callbackの後に同じ日付が届く() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            uiStyle: .calendar,
            onValueChanged: { [log] date in
                MainActor.assumeIsolated { log.record("changed(\(self.ymdText(date)))") }
            },
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )
        let (view, sheet) = try makeCalendarSheet(for: cell)

        sheet._simulateChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        sheet._simulateDone()

        XCTAssertEqual(log.events, ["changed(2025-6-14)", "completed(2025-6-14)"])
        XCTAssertNotNil(view._lastCell, "確定の間 Renderer が生存している")
    }

    func test_DatePickerCell_カレンダーの閉じ切りcallbackはシートが出ている間は届かない() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()

        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            uiStyle: .calendar,
            onValueChanged: { [log] date in
                MainActor.assumeIsolated { log.record("changed(\(self.ymdText(date)))") }
            },
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )
        let (view, sheet) = try makeCalendarSheet(for: cell)
        root.present(sheet, animated: false)

        sheet._simulateDone()
        waitForNegativeVerification()

        XCTAssertNotNil(root.presentedViewController, "シートがまだ提示されている状態での検証である")
        XCTAssertEqual(
            log.events,
            ["changed(2020-1-1)"],
            "閉じ切り callback は Done 押下時ではなくシートの dismiss 完了を待つ"
        )
        XCTAssertNotNil(view._lastCell, "確定の間 Renderer が生存している")
        window.isHidden = true
    }

    func test_DatePickerCell_カレンダーのCancelではどちらのcallbackも発火しない() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            uiStyle: .calendar,
            onValueChanged: { [log] _ in MainActor.assumeIsolated { log.record("changed") } },
            onValueCompleted: { [log] _ in MainActor.assumeIsolated { log.record("completed") } }
        )
        let (view, sheet) = try makeCalendarSheet(for: cell)

        sheet._simulateChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        sheet._simulateCancel()
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
        XCTAssertNotNil(view._lastCell, "確定の間 Renderer が生存している")
    }

    func test_DatePickerCell_ホイールのDoneは入力面が無ければ続けて閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView()
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueChanged: { [log] date in
                MainActor.assumeIsolated { log.record("changed(\(self.ymdText(date)))") }
            },
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )
        view.render(cell: cell, theme: Theme())

        view._simulateWheelsChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        view._simulateWheelsDone()

        XCTAssertEqual(log.events, ["changed(2025-6-14)", "completed(2025-6-14)"])
        XCTAssertFalse(view._isAwaitingWheelsHide, "待ち受けは消費されて残らない")
    }

    func test_DatePickerCell_ホイールのDoneは入力面の非表示完了を待って閉じ切りcallbackを届ける() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView(frame: CGRect(x: 0, y: 0, width: 320, height: 60))
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueChanged: { [log] date in
                MainActor.assumeIsolated { log.record("changed(\(self.ymdText(date)))") }
            },
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )
        view.render(cell: cell, theme: Theme())
        window.addSubview(view)
        window.makeKeyAndVisible()

        view._simulateTap()
        awaitCondition(
            "入力面が first responder になる",
            in: view,
            actual: { "isFirstResponder = \(view._embeddedFieldIsFirstResponder)" },
            until: { view._embeddedFieldIsFirstResponder }
        )

        view._simulateWheelsChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        view._simulateWheelsDone()

        // 非表示完了を UIKit が報告するかどうかと、その時点は実行環境で変わる
        // (`resignFirstResponder()` の中で届く / アニメーションの後に届く / ホストアプリを持たない
        // テストランナーでは届かない)。まだ報告されていなければ、閉じ切りが保留されていることを
        // 確かめたうえでテストが報告を出す。どちらの場合も打ち切り (1 秒) を待たずに判定するため、
        // 報告を拾う配線が外れれば落ちる。
        if view._isAwaitingWheelsHide {
            XCTAssertEqual(
                log.events,
                ["changed(2025-6-14)"],
                "非表示完了が報告されるまで閉じ切り callback は届かない"
            )
            NotificationCenter.default.post(name: UIResponder.keyboardDidHideNotification, object: nil)
        }

        XCTAssertEqual(
            log.events,
            ["changed(2025-6-14)", "completed(2025-6-14)"],
            "値 callback が先、閉じ切り callback が後で同じ日付"
        )
        XCTAssertFalse(view._isAwaitingWheelsHide, "待ち受けは消費されて残らない")

        // 後続の非表示完了では二重に発火しない (確定 1 回につき閉じ切りも 1 回)。
        NotificationCenter.default.post(name: UIResponder.keyboardDidHideNotification, object: nil)
        waitForNegativeVerification(in: view)
        XCTAssertEqual(log.events.count, 2)
        window.isHidden = true
    }

    func test_DatePickerCell_ホイールのCancelではどちらのcallbackも発火しない() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let view = DatePickerCellView()
        let cell = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueChanged: { [log] _ in MainActor.assumeIsolated { log.record("changed") } },
            onValueCompleted: { [log] _ in MainActor.assumeIsolated { log.record("completed") } }
        )
        view.render(cell: cell, theme: Theme())

        view._simulateWheelsChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        view._simulateWheelsCancel()
        waitForNegativeVerification()

        XCTAssertEqual(log.events, [])
        XCTAssertFalse(view._isAwaitingWheelsHide, "非確定では閉じ切りの待ち受けも張らない")
    }

    func test_DatePickerCell_派生後も閉じ切りcallbackが残る() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let base = DatePickerCell(
            title: "誕生日",
            date: d,
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )
        let derived = base.withStyle(CellStyle(titleColor: .blue)).withIcon(nil).withDSLID(UUID())

        let view = DatePickerCellView()
        view.render(cell: derived, theme: Theme())
        view._simulateWheelsDone()

        XCTAssertEqual(log.events, ["completed(2020-1-1)"])
    }

    func test_DatePickerCell_Binding経路で閉じ切りcallbackが届く() throws {
        let log = CompletionLog()
        let d = Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 1))!
        var bound = d
        let cell = DatePickerCell(
            title: "誕生日",
            date: Binding(get: { bound }, set: { bound = $0 }),
            onValueCompleted: { [log] date in
                MainActor.assumeIsolated { log.record("completed(\(self.ymdText(date)))") }
            }
        )

        let view = DatePickerCellView()
        view.render(cell: cell, theme: Theme())
        view._simulateWheelsChange(to: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 14))!)
        view._simulateWheelsDone()

        XCTAssertEqual(ymdText(bound), "2025-6-14", "Binding へ値が書き戻される")
        XCTAssertEqual(log.events, ["completed(2025-6-14)"])
    }

    // MARK: - 選択面の文字と確定ボタンの色 (Theme の 2 項目)

    func test_Themeの選択面の2項目は既定で未指定() {
        let theme = Theme()
        XCTAssertNil(theme.pickerAccentTextColor)
        XCTAssertNil(theme.pickerConfirmButtonColor)
    }

    func test_Themeの選択面の2項目のどれか1つだけ異なると非同値() {
        XCTAssertNotEqual(Theme(), Theme(pickerAccentTextColor: .systemTeal))
        XCTAssertNotEqual(Theme(pickerAccentTextColor: .systemTeal), Theme(pickerAccentTextColor: .systemPink))
        XCTAssertNotEqual(Theme(), Theme(pickerConfirmButtonColor: .systemIndigo))
        XCTAssertNotEqual(Theme(pickerConfirmButtonColor: .systemIndigo), Theme(pickerConfirmButtonColor: .systemPink))
        // 同じ色を別の項目に指定しただけの Theme も区別する。
        XCTAssertNotEqual(Theme(pickerAccentTextColor: .systemTeal), Theme(pickerConfirmButtonColor: .systemTeal))
        XCTAssertEqual(
            Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo),
            Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo)
        )
    }

    func test_Themeの選択面の操作の文字は既定で未指定で_どれか1つだけ異なると非同値() {
        XCTAssertNil(Theme().pickerCancelText)
        XCTAssertNil(Theme().pickerConfirmText)
        let base = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        XCTAssertEqual(base, Theme(pickerCancelText: "やめる", pickerConfirmText: "決める"))
        XCTAssertNotEqual(base, Theme(pickerCancelText: "Cancel", pickerConfirmText: "決める"))
        XCTAssertNotEqual(base, Theme(pickerCancelText: "やめる", pickerConfirmText: "Done"))
        XCTAssertNotEqual(base, Theme(pickerConfirmText: "決める"))
        XCTAssertNotEqual(base, Theme(pickerCancelText: "やめる"))
    }

    // MARK: - 選択面の文字と確定ボタンの色 (ホイール型のツールバー)

    /// ツールバーのボタンを位置と表示文字列で取り出す（[取消] … [今日?] [固定幅?] [完了]）。
    private struct ToolbarButtons {
        let toolbar: UIToolbar
        let cancel: UIBarButtonItem
        let done: UIBarButtonItem
        let today: UIBarButtonItem?
    }

    private func toolbarButtons(
        _ toolbar: UIToolbar?,
        todayText: String? = nil,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws -> ToolbarButtons {
        let toolbar = try XCTUnwrap(toolbar, "ツールバーが紐づいている", file: file, line: line)
        let items = toolbar.items ?? []
        let cancel = try XCTUnwrap(items.first, file: file, line: line)
        let done = try XCTUnwrap(items.last, file: file, line: line)
        let today = todayText.flatMap { text in items.first { $0.title == text } }
        if todayText != nil {
            XCTAssertNotNil(today, "今日のボタンがある", file: file, line: line)
        }
        return ToolbarButtons(toolbar: toolbar, cancel: cancel, done: done, today: today)
    }

    /// ホイール型の 3 つの Cell（`wheels` 形式の DatePickerCell は `todayText` の有無の 2 通り）を
    /// 同じ Theme で描画し、それぞれのツールバーを返す。
    private func renderWheelToolbars(
        theme: Theme,
        accentColor: UIColor?,
        style: CellStyle = CellStyle()
    ) throws -> [(name: String, buttons: ToolbarButtons)] {
        let number = NumberPickerCellView()
        number.render(
            cell: NumberPickerCell(style: style, title: "数", value: 1, accentColor: accentColor),
            theme: theme
        )
        let time = TimePickerCellView()
        time.render(
            cell: TimePickerCell(style: style, title: "時刻", time: Date(), accentColor: accentColor),
            theme: theme
        )
        let dateWithToday = DatePickerCellView()
        dateWithToday.render(
            cell: DatePickerCell(
                style: style, title: "日付", date: Date(), accentColor: accentColor, todayText: "今日"
            ),
            theme: theme
        )
        let dateWithoutToday = DatePickerCellView()
        dateWithoutToday.render(
            cell: DatePickerCell(style: style, title: "日付", date: Date(), accentColor: accentColor),
            theme: theme
        )
        return [
            ("NumberPickerCell", try toolbarButtons(number._toolbar)),
            ("TimePickerCell", try toolbarButtons(time._toolbar)),
            ("DatePickerCell (今日あり)", try toolbarButtons(dateWithToday._wheelsToolbar, todayText: "今日")),
            ("DatePickerCell (今日なし)", try toolbarButtons(dateWithoutToday._wheelsToolbar)),
        ]
    }

    /// 何も指定しない UIToolbar の tint（親の無い状態でシステム既定へ解決された値）。
    private var unspecifiedToolbarTint: UIColor { UIToolbar().tintColor }

    func test_ホイール型_2項目を指定しないとツールバー全体のtintだけが変更前と同じに付く() throws {
        // Theme と CellStyle のアクセントの色は、ツールバーには効かない。
        let theme = Theme(cellAccentColor: .brown)
        let style = CellStyle(accentColor: .purple)

        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: .red, style: style) {
            XCTAssertEqual(b.toolbar.tintColor, UIColor.red, "\(name): Cell の accentColor がツールバー全体の tint")
            XCTAssertNil(b.cancel.tintColor, "\(name): 取消にボタンごとの tint は付かない")
            XCTAssertNil(b.done.tintColor, "\(name): 完了にボタンごとの tint は付かない")
            XCTAssertNil(b.today?.tintColor, "\(name): 今日にボタンごとの tint は付かない")
        }
        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: nil, style: style) {
            XCTAssertEqual(b.toolbar.tintColor, unspecifiedToolbarTint, "\(name): accentColor が無ければ tint を指定しない")
            XCTAssertNil(b.cancel.tintColor, "\(name)")
            XCTAssertNil(b.done.tintColor, "\(name)")
            XCTAssertNil(b.today?.tintColor, "\(name)")
        }
    }

    func test_ホイール型_字の色を指定すると取消と今日にボタンごとに付く() throws {
        let theme = Theme(cellAccentColor: .brown, pickerAccentTextColor: .systemTeal)

        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: nil) {
            XCTAssertEqual(b.cancel.tintColor, UIColor.systemTeal, "\(name): 取消")
            if let today = b.today {
                XCTAssertEqual(today.tintColor, UIColor.systemTeal, "\(name): 今日")
            }
            // 塗りの完了には字の色は付かず、文字だけの完了には付く。
            if Theme.drawsFilledConfirmButton {
                XCTAssertNil(b.done.tintColor, "\(name): 塗りの完了は変更前のまま")
            } else {
                XCTAssertEqual(b.done.tintColor, UIColor.systemTeal, "\(name): 文字だけの完了")
            }
            XCTAssertEqual(b.toolbar.tintColor, unspecifiedToolbarTint, "\(name): ツールバー全体の tint は変えない")
        }
    }

    func test_ホイール型_確定の色を指定すると塗りの完了にだけ付く() throws {
        let theme = Theme(cellAccentColor: .brown, pickerConfirmButtonColor: .systemIndigo)

        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: .red) {
            XCTAssertNil(b.cancel.tintColor, "\(name): 取消は変更前のまま")
            XCTAssertNil(b.today?.tintColor, "\(name): 今日は変更前のまま")
            if Theme.drawsFilledConfirmButton {
                XCTAssertEqual(b.done.tintColor, UIColor.systemIndigo, "\(name): 塗りの完了")
            } else {
                XCTAssertNil(b.done.tintColor, "\(name): 文字だけの完了には効かない")
            }
            XCTAssertEqual(b.toolbar.tintColor, UIColor.red, "\(name): ツールバー全体の tint は Cell の accentColor のまま")
        }
    }

    func test_ホイール型_2項目はCell固有のaccentColorより優先する() throws {
        let theme = Theme(pickerAccentTextColor: .systemTeal, pickerConfirmButtonColor: .systemIndigo)

        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: .red) {
            XCTAssertEqual(b.cancel.tintColor, UIColor.systemTeal, "\(name): 取消")
            XCTAssertEqual(b.done.tintColor, Theme.drawsFilledConfirmButton ? .systemIndigo : .systemTeal, "\(name): 完了")
            if let today = b.today {
                XCTAssertEqual(today.tintColor, UIColor.systemTeal, "\(name): 今日")
            }
        }
    }

    func test_ホイール型_完了の色は描き方に応じて選び分ける() throws {
        let target = NSObject()
        for isFilled in [true, false] {
            let built = EmbeddedPickerToolbar.build(
                title: nil,
                todayText: "今日",
                accentColor: .red,
                pickerAccentTextColor: .systemTeal,
                pickerConfirmButtonColor: .systemIndigo,
                cancelText: nil,
                confirmText: nil,
                drawsFilledConfirmButton: isFilled,
                cancelTarget: target,
                cancelAction: #selector(NSObject.copy),
                doneTarget: target,
                doneAction: #selector(NSObject.copy),
                todayTarget: target,
                todayAction: #selector(NSObject.copy)
            )
            XCTAssertEqual(built.cancelButton.tintColor, UIColor.systemTeal, "塗り=\(isFilled): 取消")
            XCTAssertEqual(built.todayButton?.tintColor, UIColor.systemTeal, "塗り=\(isFilled): 今日")
            XCTAssertEqual(
                built.doneButton.tintColor,
                isFilled ? UIColor.systemIndigo : UIColor.systemTeal,
                "塗り=\(isFilled): 完了"
            )
            XCTAssertEqual(built.toolbar.tintColor, UIColor.red, "塗り=\(isFilled): ツールバー全体")
        }
    }

    func test_ホイール型_Themeを変えたあとに開いたホイールは新しい値で描かれる() throws {
        let cell = NumberPickerCell(title: "数", value: 1)
        let view = NumberPickerCellView()
        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemTeal))
        XCTAssertEqual(try toolbarButtons(view._toolbar).cancel.tintColor, UIColor.systemTeal)

        // Theme の適用で表示中の行が描き直されると、次に開くホイールのツールバーは新しい値で組み直される。
        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemPink))
        XCTAssertEqual(try toolbarButtons(view._toolbar).cancel.tintColor, UIColor.systemPink)

        view.render(cell: cell, theme: Theme())
        let reset = try toolbarButtons(view._toolbar)
        XCTAssertNil(reset.cancel.tintColor, "未指定に戻すとボタンごとの tint は付かない")
        XCTAssertNil(reset.done.tintColor)
    }

    // MARK: - 取消と完了の文字 (ホイール型のツールバー)

    /// 実行中の OS の描かれ方で、指定した文字が入る所 (文字の項目の表示か、記号の項目の読み上げの名前) を読む。
    private func actionText(_ item: UIBarButtonItem?) -> String? {
        return Theme.drawsFilledConfirmButton ? item?.accessibilityLabel : item?.title
    }

    func test_ホイール型_指定した文字が取消と完了に入り_今日の文字は変わらない() throws {
        let theme = Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        for (name, b) in try renderWheelToolbars(theme: theme, accentColor: nil) {
            XCTAssertEqual(actionText(b.cancel), "やめる", "\(name): 取消")
            XCTAssertEqual(actionText(b.done), "決める", "\(name): 完了")
        }
        for theme in [Theme(), Theme(pickerCancelText: "", pickerConfirmText: "")] {
            for (name, b) in try renderWheelToolbars(theme: theme, accentColor: nil) {
                for item in [b.cancel, b.done] {
                    XCTAssertNil(item.title, "\(name): 標準の項目のまま")
                    XCTAssertNil(item.accessibilityLabel, "\(name): 読み上げの名前を付けない")
                }
            }
        }
    }

    func test_ホイール型_記号なら読み上げだけに_文字なら表示に指定した文字を使う() {
        let target = NSObject()
        for drawsSymbol in [true, false] {
            let built = EmbeddedPickerToolbar.build(
                title: nil,
                todayText: nil,
                accentColor: nil,
                pickerAccentTextColor: .systemTeal,
                pickerConfirmButtonColor: .systemIndigo,
                cancelText: "やめる",
                confirmText: "決める",
                drawsFilledConfirmButton: drawsSymbol,
                cancelTarget: target,
                cancelAction: #selector(NSObject.copy),
                doneTarget: target,
                doneAction: #selector(NSObject.mutableCopy),
                todayTarget: nil,
                todayAction: nil
            )
            if drawsSymbol {
                XCTAssertNil(built.cancelButton.title)
                XCTAssertNil(built.doneButton.title)
                XCTAssertEqual(built.cancelButton.accessibilityLabel, "やめる")
                XCTAssertEqual(built.doneButton.accessibilityLabel, "決める")
            } else {
                XCTAssertEqual(built.cancelButton.title, "やめる")
                XCTAssertEqual(built.doneButton.title, "決める")
                XCTAssertEqual(built.cancelButton.style, .plain)
                XCTAssertEqual(built.doneButton.style, .done)
            }
            // 文字を指定しても、動作と色の付け方は変わらない。
            XCTAssertTrue(built.cancelButton.target === target)
            XCTAssertEqual(built.cancelButton.action, #selector(NSObject.copy))
            XCTAssertTrue(built.doneButton.target === target)
            XCTAssertEqual(built.doneButton.action, #selector(NSObject.mutableCopy))
            XCTAssertEqual(built.cancelButton.tintColor, UIColor.systemTeal)
            XCTAssertEqual(built.doneButton.tintColor, drawsSymbol ? .systemIndigo : .systemTeal)
        }
    }

    // MARK: - 選択面の文字と確定ボタンの色 (Store 経由の Theme の適用)

    /// Store に接続した Controller を window に載せ、PickerCell (先頭行) と NumberPickerCell (2 行目) の
    /// 実描画を確定させる。
    ///
    /// Store 購読は `[weak self]` で張られるため、window に controller を強参照させて更新が届く
    /// 所有関係を作る。
    private func hostPickerSheetController(
        theme: Theme
    ) -> (SettingsRootStore, KsSettingsViewController, UICollectionView, UIWindow) {
        let store = SettingsRootStore(
            initialRoot: SettingsRoot(sections: [
                Section(cells: [
                    PickerCell(title: "通知種別", items: ["A", "B", "C"], selectedIndices: [1]),
                    NumberPickerCell(title: "数", value: 1),
                ])
            ]),
            initialTheme: theme
        )
        let controller = KsSettingsViewController(store: store)
        let size = CGSize(width: 375, height: 600)
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.view!.frame = CGRect(origin: .zero, size: size)
        controller.view!.layoutIfNeeded()
        let cv = controller.internalCollectionView
        cv.frame = CGRect(origin: .zero, size: size)
        awaitInitialRender(controller)
        return (store, controller, cv, window)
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

    func test_Store経由で選択面の2項目だけを変えたThemeが次に開く選択面とホイールに届く() throws {
        // 選択面の 2 項目以外は同じ Theme にして、2 項目の差だけで適用が届くことを確かめる。
        let before = Theme(cellAccentColor: .brown)
        let after = Theme(
            cellAccentColor: .brown,
            pickerAccentTextColor: .systemTeal,
            pickerConfirmButtonColor: .systemIndigo
        )
        let (store, controller, cv, window) = hostPickerSheetController(theme: before)
        defer {
            window.isHidden = true
            withExtendedLifetime(controller) {}
        }
        XCTAssertEqual(
            nextPickerList(cv)?.navigationItem.leftBarButtonItem?.tintColor, UIColor.brown,
            "前提: 選択面の取消は強調色"
        )
        XCTAssertNil(try toolbarButtons(nextWheelToolbar(cv)).cancel.tintColor, "前提: ホイールの取消に tint は付かない")

        store.applyTheme(after)
        awaitEqual(
            "Store 経由の Theme の適用が次に開く選択面の取消に届く",
            expected: UIColor.systemTeal as UIColor?,
            in: cv
        ) {
            self.nextPickerList(cv)?.navigationItem.leftBarButtonItem?.tintColor
        }

        let expectedDone: UIColor = Theme.drawsFilledConfirmButton ? .systemIndigo : .systemTeal
        let list = try XCTUnwrap(nextPickerList(cv))
        XCTAssertEqual(list.navigationItem.leftBarButtonItem?.tintColor, UIColor.systemTeal, "選択面の取消")
        XCTAssertEqual(list.navigationItem.rightBarButtonItem?.tintColor, expectedDone, "選択面の完了")
        XCTAssertEqual(list.tableView.tintColor, UIColor.brown, "選択印は強調色のまま")

        let wheel = try toolbarButtons(nextWheelToolbar(cv))
        XCTAssertEqual(wheel.cancel.tintColor, UIColor.systemTeal, "ホイールの取消")
        XCTAssertEqual(wheel.done.tintColor, expectedDone, "ホイールの完了")
    }

    func test_Store経由で操作の文字だけを変えたThemeが次に開く選択面とホイールに届く() throws {
        let (store, controller, cv, window) = hostPickerSheetController(
            theme: Theme(pickerCancelText: "やめる", pickerConfirmText: "決める")
        )
        defer {
            window.isHidden = true
            withExtendedLifetime(controller) {}
        }
        let opened = try XCTUnwrap(nextPickerList(cv))
        XCTAssertEqual(actionText(opened.navigationItem.leftBarButtonItem), "やめる")

        store.applyTheme(Theme(pickerCancelText: "Dismiss", pickerConfirmText: "Apply"))
        awaitEqual("Store 経由の文字の変更が次に開く選択面に届く", expected: "Dismiss" as String?, in: cv) {
            self.actionText(self.nextPickerList(cv)?.navigationItem.leftBarButtonItem)
        }
        XCTAssertEqual(actionText(nextPickerList(cv)?.navigationItem.rightBarButtonItem), "Apply")
        let wheel = try toolbarButtons(nextWheelToolbar(cv))
        XCTAssertEqual(actionText(wheel.cancel), "Dismiss")
        XCTAssertEqual(actionText(wheel.done), "Apply")
        XCTAssertEqual(actionText(opened.navigationItem.leftBarButtonItem), "やめる", "開いていた選択面は変わらない")
    }

    // MARK: - 選択面の文字と確定ボタンの色 (カレンダー型)

    private func makeCalendarSheet(
        theme: Theme,
        accentColor: UIColor?,
        todayText: String? = "今日"
    ) throws -> DatePickerCalendarSheetController {
        let view = DatePickerCellView()
        view.render(
            cell: DatePickerCell(
                title: "日付", date: Date(), accentColor: accentColor, uiStyle: .calendar, todayText: todayText
            ),
            theme: theme
        )
        let vc = try XCTUnwrap(view._makeCalendarSheetControllerForTesting())
        vc.loadViewIfNeeded()
        return vc
    }

    func test_カレンダー型_字の色を指定しないと取消と完了はaccentColorで今日はシステム既定() throws {
        let theme = Theme(cellAccentColor: .brown, pickerConfirmButtonColor: .systemIndigo)
        let vc = try makeCalendarSheet(theme: theme, accentColor: .red)

        XCTAssertEqual(vc._cancelButton?.tintColor, UIColor.red)
        XCTAssertEqual(vc._doneButton?.tintColor, UIColor.red, "確定の色はカレンダー型に効かない")
        let today = try XCTUnwrap(vc._todayButton)
        XCTAssertNotEqual(today.tintColor, UIColor.red, "今日は Cell の accentColor を見ない")
        XCTAssertEqual(today.tintColor, vc.view.tintColor, "今日は親の tint (システム既定) のまま")
        XCTAssertEqual(vc._datePicker.tintColor, UIColor.red)
    }

    func test_カレンダー型_accentColorも無ければ3つのボタンはシステム既定() throws {
        let vc = try makeCalendarSheet(theme: Theme(cellAccentColor: .brown), accentColor: nil)

        XCTAssertEqual(vc._cancelButton?.tintColor, vc.view.tintColor)
        XCTAssertEqual(vc._doneButton?.tintColor, vc.view.tintColor)
        XCTAssertEqual(vc._todayButton?.tintColor, vc.view.tintColor)
        XCTAssertNotEqual(vc._cancelButton?.tintColor, UIColor.brown, "Theme のアクセントの色は見ない")
    }

    func test_カレンダー型_字の色は3つのボタンに効きカレンダー本体はaccentColorのまま() throws {
        let theme = Theme(cellAccentColor: .brown, pickerAccentTextColor: .systemTeal)
        let vc = try makeCalendarSheet(theme: theme, accentColor: .red)

        XCTAssertEqual(vc._cancelButton?.tintColor, UIColor.systemTeal)
        XCTAssertEqual(vc._todayButton?.tintColor, UIColor.systemTeal)
        XCTAssertEqual(vc._doneButton?.tintColor, UIColor.systemTeal)
        XCTAssertEqual(vc._datePicker.tintColor, UIColor.red, "カレンダー本体は Cell の accentColor のまま")
    }

    func test_カレンダー型_Themeを変えたあとに開いたシートは新しい字の色で描かれる() throws {
        let cell = DatePickerCell(title: "日付", date: Date(), uiStyle: .calendar, todayText: "今日")
        let view = DatePickerCellView()
        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemTeal))
        let before = try XCTUnwrap(view._makeCalendarSheetControllerForTesting())
        before.loadViewIfNeeded()

        view.render(cell: cell, theme: Theme(pickerAccentTextColor: .systemPink))
        let after = try XCTUnwrap(view._makeCalendarSheetControllerForTesting())
        after.loadViewIfNeeded()

        XCTAssertEqual(after._cancelButton?.tintColor, UIColor.systemPink)
        XCTAssertEqual(after._todayButton?.tintColor, UIColor.systemPink)
        XCTAssertEqual(before._cancelButton?.tintColor, UIColor.systemTeal, "開いていたシートは変わらない")
    }

    // MARK: - 取消と完了の文字 (カレンダー型)

    func test_カレンダー型_指定した文字が出て_未指定と空文字では変更前の文字のまま() throws {
        let unspecified = try makeCalendarSheet(theme: Theme(), accentColor: nil)
        // テストの実行環境には翻訳が無いので、アプリの翻訳を引いた結果はキーのままになる。
        XCTAssertEqual(unspecified._cancelButton?.title(for: .normal), NSLocalizedString("Cancel", comment: ""))
        XCTAssertEqual(unspecified._doneButton?.title(for: .normal), NSLocalizedString("Done", comment: ""))

        let empty = try makeCalendarSheet(
            theme: Theme(pickerCancelText: "", pickerConfirmText: ""), accentColor: nil
        )
        XCTAssertEqual(empty._cancelButton?.title(for: .normal), unspecified._cancelButton?.title(for: .normal))
        XCTAssertEqual(empty._doneButton?.title(for: .normal), unspecified._doneButton?.title(for: .normal))

        let specified = try makeCalendarSheet(
            theme: Theme(pickerAccentTextColor: .systemTeal, pickerCancelText: "やめる", pickerConfirmText: "決める"),
            accentColor: nil
        )
        XCTAssertEqual(specified._cancelButton?.title(for: .normal), "やめる")
        XCTAssertEqual(specified._doneButton?.title(for: .normal), "決める")
        XCTAssertEqual(specified._todayButton?.title(for: .normal), "今日", "今日の文字は変わらない")
        XCTAssertEqual(specified._cancelButton?.tintColor, UIColor.systemTeal, "色の指定と両方効く")

        let cancelOnly = try makeCalendarSheet(theme: Theme(pickerCancelText: "やめる"), accentColor: nil)
        XCTAssertEqual(cancelOnly._cancelButton?.title(for: .normal), "やめる")
        XCTAssertEqual(cancelOnly._doneButton?.title(for: .normal), unspecified._doneButton?.title(for: .normal))
    }
}

/// 射影経路の検証に使う要素型。
private struct PickerOption: Equatable, Sendable {
    let name: String
}

/// 値 callback と閉じ切り callback の到着順を記録する。
@MainActor
private final class CompletionLog {

    /// 到着した通知の並び。
    private(set) var events: [String] = []

    func record(_ event: String) {
        events.append(event)
    }
}
#endif
