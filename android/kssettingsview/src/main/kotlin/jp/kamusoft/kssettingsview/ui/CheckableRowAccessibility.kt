package jp.kamusoft.kssettingsview.ui

import android.view.View
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityManager
import android.view.accessibility.AccessibilityNodeInfo
import androidx.core.view.accessibility.AccessibilityEventCompat

/**
 * 選択の印を持つ行（[CheckboxCell] / [RadioCell] / [SimpleCheckCell]）の選択の状態を、
 * 行そのものからアクセシビリティサービスへ公開する。
 *
 * 状態は「チェック可能 / チェック済み」として公開し、読み上げる言葉はサービスに任せる
 * （ライブラリは状態を表す文字列を持たない）。行の文字は、文字を描く View がそのまま読まれる。
 *
 * [mark] は読み上げの対象から外す。行と印の両方が状態を持って、二重に読まれるのを避けるためである。
 * [row] は対象に含めると明示する。無効の行はタップを受けず、明示しないと対象から外れて
 * 状態が伝わらないことがある。
 *
 * @param row 行全体の View
 * @param mark 行の中で選択の状態を描く View
 * @param roleClassName 行の役割として公開するクラス名。`null` なら役割を付けない
 * @param isChecked 今の選択の状態。問い合わせのたびに読むので、行を再利用しても前の状態は残らない
 */
internal fun exposeCheckedStateOnRow(
    row: View,
    mark: View,
    roleClassName: String? = null,
    isChecked: () -> Boolean,
) {
    mark.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
    row.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_YES
    row.accessibilityDelegate = object : View.AccessibilityDelegate() {
        override fun onInitializeAccessibilityNodeInfo(host: View, info: AccessibilityNodeInfo) {
            super.onInitializeAccessibilityNodeInfo(host, info)
            info.isCheckable = true
            info.isChecked = isChecked()
            if (roleClassName != null) info.className = roleClassName
        }

        override fun onInitializeAccessibilityEvent(host: View, event: AccessibilityEvent) {
            super.onInitializeAccessibilityEvent(host, event)
            event.isChecked = isChecked()
        }
    }
}

/**
 * [exposeCheckedStateOnRow] で公開した [row] の選択の状態が変わったことを、アクセシビリティサービスへ
 * 知らせる。
 *
 * 印は読み上げの対象から外れているため、印の描き直しだけでは変化が伝わらない。知らせないと、
 * サービスが控えた前の状態が読まれ続けることがある。
 */
internal fun notifyCheckedStateChangedOnRow(row: View) {
    val manager = row.context.getSystemService(AccessibilityManager::class.java)
    if (manager?.isEnabled != true) return
    row.parent?.notifySubtreeAccessibilityStateChanged(
        row,
        row,
        AccessibilityEventCompat.CONTENT_CHANGE_TYPE_STATE_DESCRIPTION,
    )
}
