package jp.kamusoft.kssettingsview.compose

import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.view.View
import android.view.ViewGroup
import androidx.activity.ComponentActivity
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import jp.kamusoft.kssettingsview.ui.PickerCell
import jp.kamusoft.kssettingsview.ui.PickerCellViewHolder
import jp.kamusoft.kssettingsview.ui.PickerItem
import jp.kamusoft.kssettingsview.ui.PickerSelectionMode
import jp.kamusoft.kssettingsview.ui.PickerSelectionSheet
import jp.kamusoft.kssettingsview.ui.Theme
import jp.kamusoft.kssettingsview.ui.awaitConvergence
import jp.kamusoft.kssettingsview.ui.idle
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowDialog
import jp.kamusoft.kssettingsview.ui.KsSettingsView as KsSettingsViewLayout

/**
 * DSL 方式の入口を通しても、Theme の選択面の 3 色（`pickerAccentTextColor` / `pickerConfirmButtonColor` /
 * `pickerConfirmButtonTextColor`）と操作の文字（`pickerCancelText` / `pickerConfirmText`）の変更が
 * 次に開く選択面へ届くことの検証。Store 方式と DSL 方式は
 * 同じ観測結果になることを両方で確かめる決まりになっている（core/ADR-0018）。
 *
 * Store 方式の同じ検証は `jp.kamusoft.kssettingsview.ui.ThemeAppearanceResolutionTest` にある。DSL 方式は
 * 宣言の再評価から Store へ流し込む経路が別なので、片方だけでは再評価で届かない回帰を拾えない。
 * 観測点は開いた選択面の実描画値（取消の文字色・確定の塗り・確定の文字色と、取消・確定の文字）とする。
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class DSLPickerSheetColorTest {

    @get:Rule
    val composeRule = createAndroidComposeRule<ComponentActivity>()

    @Test
    fun `DSL の再評価で選択面の 3 色だけを変えた Theme が次に開く選択面へ届く`() {
        val base = Theme(backgroundColor = BACKGROUND, cellAccentColor = ACCENT)
        var theme by mutableStateOf(base)
        composeRule.setContent {
            KsSettingsView(theme = theme) {
                Section(header = "見出し") {
                    cell(
                        PickerCell(
                            id = "p1",
                            title = "言語",
                            items = listOf(PickerItem("A"), PickerItem("B")),
                            selectionMode = PickerSelectionMode.Multiple,
                        ),
                    )
                }
            }
        }
        composeRule.waitForIdle()
        val layout = requireNotNull(findLayout()) { "KsSettingsView が View ツリーから見つかりません" }

        // 前提: 3 色を指定しない Theme では、取消と確定の塗りは強調色、確定の字は下地色で描かれる。
        val before = openPickerSheet(layout)
        assertEquals(ACCENT.toArgb(), before.cancelView.currentTextColor)
        assertEquals(ACCENT.toArgb(), confirmPillColor(before))
        assertEquals(BACKGROUND.toArgb(), before.confirmView.currentTextColor)
        before.dismiss()
        idle()

        theme = base.copy(
            pickerAccentTextColor = TEXT_B,
            pickerConfirmButtonColor = FILL_D,
            pickerConfirmButtonTextColor = ON_FILL_E,
        )
        composeRule.waitForIdle()
        awaitConvergence(
            layout,
            extraDiagnostics = { "Theme: ${layout.internalTheme()}" },
        ) { layout.internalTheme().pickerConfirmButtonTextColor == ON_FILL_E }
        // Theme の適用は行の再 bind を通知するだけなので、レイアウトを通して行を新しい Theme で描き直させる。
        layoutView(layout)

        val after = openPickerSheet(layout)
        assertEquals("DSL の再評価で取消の字の色が届く", TEXT_B.toArgb(), after.cancelView.currentTextColor)
        assertEquals("DSL の再評価で確定の塗りが届く", FILL_D.toArgb(), confirmPillColor(after))
        assertEquals("DSL の再評価で確定の字の色が届く", ON_FILL_E.toArgb(), after.confirmView.currentTextColor)
    }

    @Test
    fun `DSL の再評価で操作の文字だけを変えた Theme が次に開く選択面へ届く`() {
        var theme by mutableStateOf(Theme(pickerCancelText = "やめる", pickerConfirmText = "決める"))
        composeRule.setContent {
            KsSettingsView(theme = theme) {
                Section(header = "見出し") {
                    cell(
                        PickerCell(
                            id = "p1",
                            title = "言語",
                            items = listOf(PickerItem("A"), PickerItem("B")),
                            selectionMode = PickerSelectionMode.Multiple,
                        ),
                    )
                }
            }
        }
        composeRule.waitForIdle()
        val layout = requireNotNull(findLayout()) { "KsSettingsView が View ツリーから見つかりません" }
        val before = openPickerSheet(layout)
        assertEquals("やめる", before.cancelView.text.toString())
        assertEquals("決める", before.confirmView.text.toString())
        before.dismiss()
        idle()

        theme = theme.copy(pickerCancelText = "Dismiss", pickerConfirmText = "Apply")
        composeRule.waitForIdle()
        awaitConvergence(
            layout,
            extraDiagnostics = { "Theme: ${layout.internalTheme()}" },
        ) { layout.internalTheme().pickerConfirmText == "Apply" }
        layoutView(layout)

        val after = openPickerSheet(layout)
        assertEquals("Dismiss", after.cancelView.text.toString())
        assertEquals("Apply", after.confirmView.text.toString())
    }

    /** 行をタップして選択面を提示し、提示されたシートを返す。 */
    private fun openPickerSheet(layout: KsSettingsViewLayout): PickerSelectionSheet {
        val rv = layout.internalRecyclerView()
        val holders = (0 until rv.childCount).map { rv.getChildViewHolder(rv.getChildAt(it)) }
        val holder = holders.filterIsInstance<PickerCellViewHolder>().singleOrNull()
        requireNotNull(holder) { "PickerCell 行が生成されていません: $holders" }.views.root.performClick()
        idle()
        return ShadowDialog.getLatestDialog() as PickerSelectionSheet
    }

    /** 確定ボタンの塗りの色。 */
    private fun confirmPillColor(sheet: PickerSelectionSheet): Int {
        val ripple = sheet.confirmView.background as RippleDrawable
        return (ripple.getDrawable(0) as GradientDrawable).color!!.defaultColor
    }

    /** 画面の大きさで measure / layout を通す。 */
    private fun layoutView(layout: KsSettingsViewLayout) {
        val metrics = layout.resources.displayMetrics
        layout.measure(
            View.MeasureSpec.makeMeasureSpec(metrics.widthPixels, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(metrics.heightPixels, View.MeasureSpec.EXACTLY),
        )
        layout.layout(0, 0, metrics.widthPixels, metrics.heightPixels)
        idle()
    }

    private fun findLayout(): KsSettingsViewLayout? =
        findLayoutIn(composeRule.activity.window.decorView as ViewGroup)

    private fun findLayoutIn(parent: ViewGroup): KsSettingsViewLayout? {
        for (index in 0 until parent.childCount) {
            val child = parent.getChildAt(index)
            if (child is KsSettingsViewLayout) return child
            if (child is ViewGroup) findLayoutIn(child)?.let { return it }
        }
        return null
    }

    private companion object {
        val BACKGROUND = Color(0xFFF2EFE6)
        val ACCENT = Color(0xFFDBA529)
        val TEXT_B = Color(0xFF8F6500)
        val FILL_D = Color(0xFFBE8B00)
        val ON_FILL_E = Color(0xFFFFFFFF)
    }
}
