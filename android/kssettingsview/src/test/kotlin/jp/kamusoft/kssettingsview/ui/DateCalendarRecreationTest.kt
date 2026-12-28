package jp.kamusoft.kssettingsview.ui

import android.os.Bundle
import android.os.Looper
import android.os.Parcelable
import android.util.SparseArray
import android.view.View
import android.widget.FrameLayout
import androidx.activity.ComponentActivity
import androidx.core.os.BundleCompat
import androidx.compose.material3.DisplayMode
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.text.TextLayoutResult
import androidx.recyclerview.widget.RecyclerView
import androidx.test.core.app.ApplicationProvider
import jp.kamusoft.kssettingsview.R
import jp.kamusoft.kssettingsview.core.Cell
import jp.kamusoft.kssettingsview.core.Section
import jp.kamusoft.kssettingsview.core.SettingsRoot
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ActivityController
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import org.robolectric.shadows.ShadowDialog
import java.time.LocalDate

/**
 * Activity 再生成（画面回転など）をまたいだカレンダー選択面の表示継続を検証する（android/ADR-0019）。
 *
 * 選択面は `DialogFragment` ではないため、Activity と共に破棄される。継続は [KsSettingsView] が
 * View 階層のインスタンス状態として (対象 Cell の id・選択日・表示月・表示モード) を保存し、
 * 再生成後に同一 id の [DatePickerCell]（[DatePickerUIStyle.Material]）が現 root にちょうど 1 つ
 * あるときだけ提示し直すことで成立する。対応付けできないときは提示せず、どの Cell へも値を
 * 書き込まない。
 *
 * 選択面は `KsSettingsView` の行タップ（RecyclerView が生成した実際の行）から開き、行から
 * 保存・復元までの配線ごと検証する。ホストは `FragmentActivity` ではない [ComponentActivity] で、
 * XML テーマも Material3 派生にしない（android/ADR-0020）。
 */
@OptIn(ExperimentalMaterial3Api::class)
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], qualifiers = "ja")
class DateCalendarRecreationTest {

    /**
     * `KsSettingsView` を自前で組み立てるホスト Activity。
     *
     * 再生成後も同じ手順で組み直されるよう、View の生成と root の反映を `onCreate` に置く。
     * 生成内容はコンパニオンの設定値から読む（テストごとに差し替える）。
     *
     * [separatesSaveContainers] を立てると、AndroidX Fragment が Fragment の View に対して行うのと同じ形で、
     * `KsSettingsView` ごとに保存の入れ物を分ける。`KsSettingsView` を 1 つだけ持つ親に「親からの保存を
     * 受けない」設定を付け、その親以下の状態を Activity の保存状態の中の専用の入れ物へ保存し、
     * 再生成の後にそこから戻す。
     */
    class HostActivity : ComponentActivity() {

        lateinit var container: FrameLayout

        /** 保存の入れ物を分けた範囲の根（並びは [rootsProvider] と対応する）。分けないときは空。 */
        private var separatedRoots: List<View> = emptyList()

        override fun onCreate(savedInstanceState: Bundle?) {
            // Material3 派生ではないフレームワーク標準テーマ。
            setTheme(android.R.style.Theme_Material_Light_NoActionBar)
            super.onCreate(savedInstanceState)
            container = FrameLayout(this)
            setContentView(container)
            val roots = mutableListOf<View>()
            settingsViews = rootsProvider().mapIndexed { index, root ->
                KsSettingsView(this).also { view ->
                    explicitViewIds.getOrNull(index)?.let { view.id = it }
                    view.restoreTodayProvider = todayProvider
                    if (separatesSaveContainers) {
                        val separatedRoot = FrameLayout(this).also { it.addView(view) }
                        separatedRoot.isSaveFromParentEnabled = false
                        container.addView(separatedRoot)
                        roots += separatedRoot
                    } else {
                        container.addView(view)
                    }
                    view.setRootDirect(root, hostTheme)
                }
            }
            separatedRoots = roots
            roots.forEachIndexed { index, separatedRoot ->
                savedInstanceState
                    ?.let { BundleCompat.getSparseParcelableArray(it, separatedStateKey(index), Parcelable::class.java) }
                    ?.let { separatedRoot.restoreHierarchyState(it) }
            }
        }

        override fun onSaveInstanceState(outState: Bundle) {
            super.onSaveInstanceState(outState)
            separatedRoots.forEachIndexed { index, separatedRoot ->
                val states = SparseArray<Parcelable>()
                separatedRoot.saveHierarchyState(states)
                outState.putSparseParcelableArray(separatedStateKey(index), states)
            }
        }

        private fun separatedStateKey(index: Int): String = "separated-view-state-$index"

        companion object {
            /** `onCreate` で組み立てる `KsSettingsView` の数と、それぞれに反映する root。 */
            var rootsProvider: () -> List<SettingsRoot> = { listOf(SettingsRoot()) }

            /** ホストが明示的に与える View の ID（並びは [rootsProvider] と対応する）。 */
            var explicitViewIds: List<Int> = emptyList()

            /** 各 `KsSettingsView` に反映する Theme。 */
            var hostTheme: Theme = Theme()

            /** 復元した選択面の「今日」操作が参照する今日。 */
            var todayProvider: () -> LocalDate = { FIXED_TODAY }

            /** 直近の `onCreate` で組み立てた View 群。 */
            var settingsViews: List<KsSettingsView> = emptyList()

            /** `KsSettingsView` ごとに保存の入れ物を分けるか（分けないときは Activity の保存に任せる）。 */
            var separatesSaveContainers: Boolean = false
        }
    }

    /**
     * 選択面の Compose を、Compose のテスト基盤が管理するフレームで動かす。
     *
     * Activity の再生成（`ActivityController.recreate`）は、Robolectric の内部でメインスレッドの
     * キューを流し切る。再生成で提示し直された選択面は Compose の `Popup` を含み、これが毎フレーム
     * 次のフレームを要求し続けるため、既定のままでは流し切りが終わらない（Robolectric は
     * フレームの要求を受けるたびに、次のフレームをその場で配る）。この rule の下では、選択面の
     * Compose は rule が用意する `Recomposer` とフレームの時計で動き、流し切りが終わる。
     */
    @get:Rule
    val composeRule = createEmptyComposeRule()

    private var controller: ActivityController<HostActivity>? = null

    @Before
    fun resetHostConfiguration() {
        HostActivity.rootsProvider = { listOf(SettingsRoot()) }
        HostActivity.explicitViewIds = emptyList()
        HostActivity.hostTheme = Theme()
        HostActivity.todayProvider = { FIXED_TODAY }
        HostActivity.settingsViews = emptyList()
        HostActivity.separatesSaveContainers = false
    }

    @After
    fun tearDown() {
        controller?.close()
        controller = null
    }

    // MARK: - 構成変更をまたぐ状態維持

    @Test
    fun `再生成をまたいで選択日と表示月と表示モードを維持して提示し直す`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell()))
        val dialog = openDialog(HostActivity.settingsViews.single())
        moveTo(dialog, selected = PICKED_DATE, month = OTHER_MONTH, textInput = true)
        // 再生成前の状態が初期値と区別できることを先に確かめる（維持の検証が空振りしないように）。
        assertEquals(PICKED_DATE, selectedDate(dialog))
        assertEquals(OTHER_MONTH, displayedMonth(dialog))

        recreate(ctrl, rootOf(dateCell(onValueChanged = { notified.add(it) })))

        val restored = requireNotNull(shownDialog()) { "再生成後に選択面が提示されていない" }
        assertEquals(PICKED_DATE, selectedDate(restored))
        assertEquals(OTHER_MONTH, displayedMonth(restored))
        assertEquals(DisplayMode.Input, restored.state.displayMode)
        assertTrue("再生成そのもので通知された: $notified", notified.isEmpty())
    }

    @Test
    fun `再生成後の選択面の確定は維持した選択日を1回だけ通知する`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(ctrl, rootOf(dateCell(onValueChanged = { notified.add(it) })))
        val restored = requireNotNull(shownDialog())
        restored.confirmSelection()

        assertEquals(listOf(PICKED_DATE), notified)
        assertFalse("確定後も選択面が開いている", restored.isShowing)
    }

    @Test
    fun `再生成後の選択面でも取消では通知しない`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(ctrl, rootOf(dateCell(onValueChanged = { notified.add(it) })))
        val restored = requireNotNull(shownDialog())
        restored.cancel()

        assertTrue("非確定の閉じ方で通知された: $notified", notified.isEmpty())
        assertFalse(restored.isShowing)
    }

    @Test
    fun `再生成後の選択面の確定でも閉じ切り callback が値 callback の後に届く`() {
        val events = mutableListOf<String>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(ctrl, rootOf(recordingCell(events)))
        val restored = requireNotNull(shownDialog())
        restored.confirmSelection()

        // 閉じ切りの通知は dismiss リスナー経由で届くため、確定操作の直後にはまだ出ていない。
        assertEquals(listOf("changed:$PICKED_DATE"), events)

        awaitMainLooperCondition(diagnostics = { "受け取った通知: $events" }) { events.size == 2 }
        assertEquals(listOf("changed:$PICKED_DATE", "completed:$PICKED_DATE"), events)
    }

    @Test
    fun `再生成後の選択面でも取消では閉じ切り callback を発火しない`() {
        val events = mutableListOf<String>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(ctrl, rootOf(recordingCell(events)))
        val restored = requireNotNull(shownDialog())
        restored.cancel()
        drainMainLooperForUnchangedCheck()

        assertTrue("非確定の閉じ方で通知された: $events", events.isEmpty())
        assertFalse(restored.isShowing)
    }

    /** 値 callback と閉じ切り callback を発生順に記録する Cell を作る。 */
    private fun recordingCell(events: MutableList<String>): DatePickerCell = dateCell(
        onValueChanged = { events.add("changed:$it") },
        onValueCompleted = { events.add("completed:$it") },
    )

    @Test
    fun `再生成後の選択面でも今日ジャンプが成立し通知しない`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell(todayText = "今日")))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE, month = OTHER_MONTH)

        recreate(ctrl, rootOf(dateCell(todayText = "今日", onValueChanged = { notified.add(it) })))
        val restored = requireNotNull(shownDialog())
        assertEquals("今日操作が提示されていない", "今日", restored.todayText)
        restored.jumpToToday()

        assertEquals(FIXED_TODAY, selectedDate(restored))
        assertEquals(FIXED_TODAY.withDayOfMonth(1), displayedMonth(restored))
        assertTrue("今日ジャンプで通知された: $notified", notified.isEmpty())
        assertTrue("今日ジャンプで選択面が閉じている", restored.isShowing)
    }

    @Test
    fun `再生成後の選択面は提示時と同じ色ロールで組み立てられる`() {
        HostActivity.hostTheme = Theme(
            backgroundColor = Color(THEME_BACKGROUND),
            cellAccentColor = Color(THEME_ACCENT),
            cellTitleColor = Color(THEME_TEXT),
        )
        val ctrl = launch(rootOf(dateCell()))
        val before = openDialog(HostActivity.settingsViews.single())
        assertEquals("提示時の色ロールがホストの Theme を反映していない", THEME_ACCENT, before.colors.accent)

        recreate(ctrl, rootOf(dateCell()))

        val restored = requireNotNull(shownDialog())
        assertEquals("復元後の色ロールが提示時とずれている", before.colors, restored.colors)
    }

    /**
     * 再生成のあとに提示し直したカレンダーは、提示し直した時点の Theme の字の色で操作の文字を描く。
     *
     * 再生成前の選択面は開いた時点の色を持ったまま閉じられ、提示し直した選択面は組み直した
     * View が受け取った Theme から色を解決し直す。
     */
    @Test
    fun `再生成後に提示し直したカレンダーは提示し直した時点の Theme の字の色になる`() {
        HostActivity.hostTheme = Theme(
            cellAccentColor = Color(THEME_ACCENT),
            pickerAccentTextColor = Color(PICKER_TEXT_BEFORE),
        )
        val ctrl = launch(rootOf(dateCell(todayText = "今日")))
        val before = openDialog(HostActivity.settingsViews.single())
        assertEquals(PICKER_TEXT_BEFORE, before.colors.actionText)

        HostActivity.hostTheme = Theme(
            cellAccentColor = Color(THEME_ACCENT),
            pickerAccentTextColor = Color(PICKER_TEXT_AFTER),
        )
        recreate(ctrl, rootOf(dateCell(todayText = "今日")))

        val restored = requireNotNull(shownDialog()) { "再生成後に選択面が提示されていない" }
        assertEquals("提示し直したカレンダーが新しい Theme の字の色でない", PICKER_TEXT_AFTER, restored.colors.actionText)
        assertEquals("強調色は字の色に引きずられない", THEME_ACCENT, restored.colors.accent)
    }

    /**
     * 行のタップで開いたカレンダーも、再生成のあとに提示し直したカレンダーも、操作行に Theme の文字を描く。
     *
     * 提示し直した選択面は、組み直した View が受け取った Theme から文字を決め直す。
     */
    @Test
    fun `操作行の文字は Theme の指定で描かれ 再生成後は提示し直した時点の Theme の文字になる`() {
        val events = mutableListOf<String>()
        HostActivity.hostTheme = Theme(pickerCancelText = "やめる", pickerConfirmText = "決める")
        val ctrl = launch(rootOf(dateCell()))
        openDialog(HostActivity.settingsViews.single())
        composeRule.onNodeWithText("やめる").assertExists()
        composeRule.onNodeWithText("決める").assertExists()

        HostActivity.hostTheme = Theme(pickerCancelText = "Dismiss", pickerConfirmText = "Apply")
        recreate(ctrl, rootOf(recordingCell(events)))

        val restored = requireNotNull(shownDialog()) { "再生成後に選択面が提示されていない" }
        composeRule.onAllNodesWithText("やめる").assertCountEquals(0)
        composeRule.onNodeWithText("Dismiss").assertExists()
        composeRule.onNodeWithText("Apply").performClick()
        composeRule.waitForIdle()
        awaitMainLooperCondition(diagnostics = { "受け取った通知: $events" }) { events.size == 2 }
        drainMainLooperForUnchangedCheck()

        assertFalse(restored.isShowing)
        assertEquals(
            "指定した文字の確定で、値と閉じ切りの通知がこの順に 1 回ずつ届く",
            listOf("changed:$INITIAL_DATE", "completed:$INITIAL_DATE"),
            events,
        )
    }

    /** 指定した文字の取消は、値を届けずに選択面を閉じる。 */
    @Test
    fun `指定した文字の取消をタップすると通知せずに閉じる`() {
        val events = mutableListOf<String>()
        HostActivity.hostTheme = Theme(pickerCancelText = "やめる")
        launch(rootOf(recordingCell(events)))
        val dialog = openDialog(HostActivity.settingsViews.single())

        composeRule.onNodeWithText("やめる").performClick()
        composeRule.waitForIdle()
        drainMainLooperForUnchangedCheck()

        assertFalse(dialog.isShowing)
        assertTrue("取消で通知された: $events", events.isEmpty())
    }

    /**
     * 幅に収まらない文字を渡しても、操作行の文字は折り返さず 1 行で描く。
     *
     * 既定の描画モードは文字の幅を実際より小さく測り、折り返しが起きないので、実測のモードで描く。
     */
    @Test
    @Config(qualifiers = "ja-w320dp-h640dp")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun `幅に収まらない取消と確定の文字も 1 行で描く`() {
        val cancelText = "Discard the changes and close"
        val confirmText = "Use the selected date"
        HostActivity.hostTheme = Theme(pickerCancelText = cancelText, pickerConfirmText = confirmText)
        launch(rootOf(dateCell(todayText = "今日")))
        openDialog(HostActivity.settingsViews.single())

        listOf(cancelText, confirmText).forEach { text ->
            assertEquals("「$text」が折り返された", 1, textLayoutOf(text).lineCount)
        }
    }

    /** 空文字を渡した確定は OS の文字を出し、1 行に保つ指定を持たない。取消の指定にも影響されない。 */
    @Test
    fun `空文字を渡した確定の文字は折り返しの決まりを変えない`() {
        HostActivity.hostTheme = Theme(pickerCancelText = "やめる", pickerConfirmText = "")

        assertOnlySpecifiedIsSingleLine(specified = "やめる", standardId = android.R.string.ok)
    }

    /** 未指定の取消は OS の文字を出し、1 行に保つ指定を持たない。確定の指定にも影響されない。 */
    @Test
    fun `未指定の取消の文字は折り返しの決まりを変えない`() {
        HostActivity.hostTheme = Theme(pickerConfirmText = "決める")

        assertOnlySpecifiedIsSingleLine(specified = "決める", standardId = android.R.string.cancel)
    }

    /** カレンダーを開き、[specified] だけが 1 行に保たれ、[standardId] の OS の文字は折り返せることを確かめる。 */
    private fun assertOnlySpecifiedIsSingleLine(specified: String, standardId: Int) {
        launch(rootOf(dateCell()))
        openDialog(HostActivity.settingsViews.single())

        assertFalse("指定した文字が折り返しうる", textLayoutOf(specified).layoutInput.softWrap)
        val standardText = ApplicationProvider.getApplicationContext<android.content.Context>().getString(standardId)
        val standard = textLayoutOf(standardText).layoutInput
        assertTrue("OS の文字が折り返さなくなった", standard.softWrap)
        assertEquals("OS の文字の行数が制限された", Int.MAX_VALUE, standard.maxLines)
    }

    /** 表示中の選択面で [text] を描いているノードのレイアウト結果。 */
    private fun textLayoutOf(text: String): TextLayoutResult {
        val layouts = mutableListOf<TextLayoutResult>()
        composeRule.onNodeWithText(text, useUnmergedTree = true)
            .performSemanticsAction(SemanticsActions.GetTextLayoutResult) { it(layouts) }
        return layouts.single()
    }

    @Test
    fun `再生成後の選択面は現 Cell の範囲制限を反映する`() {
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        // 再生成後の Cell は選択日より後を下限にしている。範囲外の状態のまま提示しない。
        recreate(ctrl, rootOf(dateCell(minDate = NARROWED_MIN, maxDate = NARROWED_MAX)))

        val restored = requireNotNull(shownDialog())
        assertEquals(NARROWED_MIN, selectedDate(restored))
        assertFalse(restored.state.selectableDates.isSelectableDate(PICKED_DATE.toEpochMilliUtc()))
    }

    @Test
    fun `選択面を開いていなければ再生成後に提示されない`() {
        val ctrl = launch(rootOf(dateCell()))

        recreate(ctrl, rootOf(dateCell()))

        assertNull("開いていないのに選択面が提示された", shownDialog())
    }

    @Test
    fun `状態保存だけで破棄が続かなければ選択面は開いたまま選択も保つ`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell(onValueChanged = { notified.add(it) })))
        val dialog = openDialog(HostActivity.settingsViews.single())
        moveTo(dialog, selected = PICKED_DATE, month = OTHER_MONTH)
        assertTrue("前提: 選択面が表示状態になっていない", dialog.isShowing)

        // ホーム画面や他アプリへ移るときも状態保存だけが起こる（Activity は破棄されない）。
        ctrl.saveInstanceState(Bundle())

        assertTrue("状態保存だけで選択面が閉じられた", dialog.isShowing)
        assertEquals("状態保存で選択日が失われた", PICKED_DATE, selectedDate(dialog))
        assertEquals("状態保存で表示月が失われた", OTHER_MONTH, displayedMonth(dialog))
        assertTrue("状態保存で通知された: $notified", notified.isEmpty())
    }

    @Test
    fun `ホストの破棄をまたぐときは再生成前の選択面が閉じられ通知しない`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell(onValueChanged = { notified.add(it) })))
        val dialog = openDialog(HostActivity.settingsViews.single())
        moveTo(dialog, selected = PICKED_DATE)
        assertTrue("前提: 選択面が表示状態になっていない", dialog.isShowing)

        recreate(ctrl, rootOf(dateCell(onValueChanged = { notified.add(it) })))

        assertFalse("再生成前の選択面が開いたまま残っている", dialog.isShowing)
        assertTrue("閉じる際に通知された: $notified", notified.isEmpty())
    }

    // MARK: - 対応付け不能時のフォールバック

    @Test
    fun `該当 id が現 root に無ければ再提示せず誤発火しない`() {
        val notified = mutableListOf<String>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(
            ctrl,
            rootOf(
                dateCell(id = "other-a", onValueChanged = { notified.add("a") }),
                dateCell(id = "other-b", onValueChanged = { notified.add("b") }),
            ),
        )

        assertNull("対応付けできないのに選択面が提示された", shownDialog())
        assertEquals(emptyList<String>(), notified)
    }

    @Test
    fun `uiStyle が変更されていたら再提示しない`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(
            ctrl,
            rootOf(dateCell(uiStyle = DatePickerUIStyle.Spinner, onValueChanged = { notified.add(it) })),
        )

        assertNull("同型でないのに選択面が提示された", shownDialog())
        assertEquals(emptyList<LocalDate>(), notified)
    }

    @Test
    fun `同一 id の候補が複数なら再提示しない`() {
        val notified = mutableListOf<LocalDate>()
        val ctrl = launch(rootOf(dateCell()))
        moveTo(openDialog(HostActivity.settingsViews.single()), selected = PICKED_DATE)

        recreate(
            ctrl,
            SettingsRoot(
                sections = listOf(
                    Section(id = "s1", cells = listOf(dateCell(onValueChanged = { notified.add(it) }))),
                    Section(id = "s2", cells = listOf(dateCell(onValueChanged = { notified.add(it) }))),
                ),
            ),
        )

        assertNull("候補が一意でないのに選択面が提示された", shownDialog())
        assertEquals(emptyList<LocalDate>(), notified)
    }

    // MARK: - View の ID と復元の成立条件

    @Test
    fun `ID 未設定の KsSettingsView はライブラリ既定の ID を自分へ付ける`() {
        val view = KsSettingsView(ApplicationProvider.getApplicationContext())

        assertEquals(R.id.ks_settings_view, view.id)
    }

    @Test
    fun `ホストが与えた ID は上書きしない`() {
        val attrs = Robolectric.buildAttributeSet()
            .addAttribute(android.R.attr.id, "@android:id/list")
            .build()

        val view = KsSettingsView(ApplicationProvider.getApplicationContext(), attrs)

        assertEquals(android.R.id.list, view.id)
    }

    @Test
    fun `ホストが個別の ID を与えた複数インスタンスでは対象の View だけが復元する`() {
        val notified = mutableListOf<String>()
        HostActivity.explicitViewIds = listOf(android.R.id.list, android.R.id.text1)
        val ctrl = launch(rootOf(dateCell(id = FIRST_CELL_ID)), rootOf(dateCell(id = SECOND_CELL_ID)))
        assertEquals("2 インスタンス構成になっていない", 2, HostActivity.settingsViews.size)
        moveTo(openDialog(HostActivity.settingsViews.first()), selected = PICKED_DATE)

        HostActivity.explicitViewIds = listOf(android.R.id.list, android.R.id.text1)
        recreate(
            ctrl,
            rootOf(dateCell(id = FIRST_CELL_ID, onValueChanged = { notified.add("first") })),
            rootOf(dateCell(id = SECOND_CELL_ID, onValueChanged = { notified.add("second") })),
        )

        val restored = requireNotNull(shownDialog()) { "対象の View で選択面が提示されていない" }
        assertEquals(PICKED_DATE, selectedDate(restored))
        assertEquals(
            "提示された選択面が 1 つでない",
            1,
            ShadowDialog.getShownDialogs().filterIsInstance<DateCalendarDialog>().count { it.isShowing },
        )
        restored.confirmSelection()
        assertEquals(listOf("first"), notified)
    }

    @Test
    fun `保存の入れ物を分けたホストの下の ID 未設定の複数インスタンスでは対象の View だけが復元する`() {
        val notified = mutableListOf<String>()
        HostActivity.separatesSaveContainers = true
        val ctrl = launch(rootOf(dateCell(id = FIRST_CELL_ID)), rootOf(dateCell(id = SECOND_CELL_ID)))
        assertEquals(
            "どちらも既定 ID の 2 インスタンス構成になっていない",
            listOf(R.id.ks_settings_view, R.id.ks_settings_view),
            HostActivity.settingsViews.map { it.id },
        )
        moveTo(openDialog(HostActivity.settingsViews.first()), selected = PICKED_DATE)

        recreate(
            ctrl,
            rootOf(dateCell(id = FIRST_CELL_ID, onValueChanged = { notified.add("first") })),
            rootOf(dateCell(id = SECOND_CELL_ID, onValueChanged = { notified.add("second") })),
        )

        val restored = requireNotNull(shownDialog()) { "対象の View で選択面が提示されていない" }
        assertEquals(PICKED_DATE, selectedDate(restored))
        assertEquals(
            "提示された選択面が 1 つでない",
            1,
            ShadowDialog.getShownDialogs().filterIsInstance<DateCalendarDialog>().count { it.isShowing },
        )
        restored.confirmSelection()
        assertEquals(listOf("first"), notified)
    }

    @Test
    fun `ID 未設定のインスタンスが複数あるときは復元しない`() {
        val notified = mutableListOf<String>()
        val ctrl = launch(rootOf(dateCell(id = FIRST_CELL_ID)), rootOf(dateCell(id = SECOND_CELL_ID)))
        assertEquals("2 インスタンス構成になっていない", 2, HostActivity.settingsViews.size)
        // 同じ ID の保存先は後から保存したインスタンスが勝つ。所有者を取り違えたまま復元が成立
        // しうるのは、最後に保存するインスタンスが選択面を持っている場合である。
        moveTo(openDialog(HostActivity.settingsViews.last()), selected = PICKED_DATE)

        recreate(
            ctrl,
            rootOf(dateCell(id = FIRST_CELL_ID, onValueChanged = { notified.add("first") })),
            rootOf(dateCell(id = SECOND_CELL_ID, onValueChanged = { notified.add("second") })),
        )

        assertNull("所有者が一意でないのに選択面が提示された", shownDialog())
        assertEquals(emptyList<String>(), notified)
    }

    // MARK: - 起動と再生成

    private fun launch(vararg roots: SettingsRoot): ActivityController<HostActivity> {
        HostActivity.rootsProvider = { roots.toList() }
        val ctrl = Robolectric.buildActivity(HostActivity::class.java).setup()
        controller = ctrl
        awaitRootsApplied()
        layoutAll(ctrl.get())
        awaitRowsAndScheduledWork()
        return ctrl
    }

    private fun recreate(controller: ActivityController<HostActivity>, vararg roots: SettingsRoot) {
        HostActivity.rootsProvider = { roots.toList() }
        controller.recreate()
        awaitRootsApplied()
        layoutAll(controller.get())
        awaitRowsAndScheduledWork()
    }

    /**
     * 組み立て直後の各 `KsSettingsView` が、与えた root の Cell を Adapter へコミットするまで待つ。
     *
     * コミットは差分計算をまたぐため `setRootDirect` の呼び出しでは完了しない。行を生成する
     * [layoutAll] はコミット済みのリストを前提にするので、その成立をここで待つ。
     */
    private fun awaitRootsApplied() {
        awaitMainLooperCondition(
            diagnostics = {
                "コミット済み: ${HostActivity.settingsViews.map { committedCellIds(it) }}" +
                    " / 内部 root: ${HostActivity.settingsViews.map { rootCellIds(it) }}"
            },
        ) {
            HostActivity.settingsViews.isNotEmpty() &&
                HostActivity.settingsViews.all { committedCellIds(it) == rootCellIds(it) }
        }
    }

    /**
     * レイアウト後に、行の `ViewHolder` が生成され、View が予約した処理が消化されるまで待つ。
     *
     * 行タップの起点になる先頭行は生成されている必要がある。加えて `KsSettingsView` は引き継いだ
     * 表示状態からの選択面の提示を次のメッセージへ回すため、その予約分まで消化されて初めて
     * 「再生成の結果」が確定する。どちらも満たした時点で戻る。
     */
    private fun awaitRowsAndScheduledWork() {
        awaitMainLooperCondition(
            diagnostics = {
                "先頭行: ${HostActivity.settingsViews.map { firstRowHolder(it) }}" +
                    " / 未消化の予約: ${!shadowOf(Looper.getMainLooper()).isIdle}"
            },
        ) {
            HostActivity.settingsViews.all { firstRowHolder(it) != null } &&
                shadowOf(Looper.getMainLooper()).isIdle
        }
    }

    /** RecyclerView が生成した先頭行の `ViewHolder`（未生成なら `null`）。 */
    private fun firstRowHolder(view: KsSettingsView): RecyclerView.ViewHolder? =
        view.internalRecyclerView().findViewHolderForAdapterPosition(0)

    /** レイアウトを走らせ、各 `KsSettingsView` の RecyclerView に行を生成させる。 */
    private fun layoutAll(activity: HostActivity) {
        val metrics = activity.resources.displayMetrics
        for (view in HostActivity.settingsViews) {
            view.measure(
                View.MeasureSpec.makeMeasureSpec(metrics.widthPixels, View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(metrics.heightPixels, View.MeasureSpec.EXACTLY),
            )
            view.layout(0, 0, metrics.widthPixels, metrics.heightPixels)
        }
    }

    // MARK: - 選択面の操作と参照

    /** 先頭行をタップして選択面を開く。 */
    private fun openDialog(view: KsSettingsView): DateCalendarDialog {
        val holder = view.internalRecyclerView().findViewHolderForAdapterPosition(0)
        assertTrue(
            "DatePickerCell 行の ViewHolder が生成されていない (実際: $holder)",
            holder is DatePickerCellViewHolder,
        )
        (holder as DatePickerCellViewHolder).todayProvider = { FIXED_TODAY }
        holder.views.root.performClick()
        val dialog = ShadowDialog.getLatestDialog()
        assertTrue("行タップで選択面が提示されていない (実際: $dialog)", dialog is DateCalendarDialog)
        return dialog as DateCalendarDialog
    }

    /** 表示中のカレンダー選択面（無ければ `null`）。 */
    private fun shownDialog(): DateCalendarDialog? =
        ShadowDialog.getShownDialogs()
            .filterIsInstance<DateCalendarDialog>()
            .lastOrNull { it.isShowing }

    /**
     * カレンダー上での選択・モード切替・月送りと同じ状態変更。
     *
     * モード切替は表示月を選択日の月へ戻す（`DatePickerState` の仕様）ため、月送りは切替の後に行う。
     */
    private fun moveTo(
        dialog: DateCalendarDialog,
        selected: LocalDate? = null,
        month: LocalDate? = null,
        textInput: Boolean = false,
    ) {
        selected?.let { dialog.state.selectedDateMillis = it.toEpochMilliUtc() }
        if (textInput) dialog.state.displayMode = DisplayMode.Input
        month?.let { dialog.state.displayedMonthMillis = it.withDayOfMonth(1).toEpochMilliUtc() }
    }

    private fun selectedDate(dialog: DateCalendarDialog): LocalDate? =
        dialog.state.selectedDateMillis?.toLocalDateUtc()

    private fun displayedMonth(dialog: DateCalendarDialog): LocalDate =
        dialog.state.displayedMonthMillis.toLocalDateUtc()

    // MARK: - 素材

    private fun rootOf(vararg cells: Cell): SettingsRoot =
        SettingsRoot(sections = listOf(Section(id = "section", cells = cells.toList())))

    private fun dateCell(
        id: String = FIRST_CELL_ID,
        date: LocalDate = INITIAL_DATE,
        minDate: LocalDate? = null,
        maxDate: LocalDate? = null,
        todayText: String? = null,
        uiStyle: DatePickerUIStyle = DatePickerUIStyle.Material,
        onValueChanged: ((LocalDate) -> Unit)? = null,
        onValueCompleted: ((LocalDate) -> Unit)? = null,
    ): DatePickerCell = DatePickerCell(
        id = id,
        title = "予定日",
        date = date,
        minDate = minDate,
        maxDate = maxDate,
        todayText = todayText,
        uiStyle = uiStyle,
        onValueChanged = onValueChanged,
        onValueCompleted = onValueCompleted,
    )

    private companion object {
        private const val FIRST_CELL_ID = "settings.plan.date"
        private const val SECOND_CELL_ID = "settings.deadline.date"

        /** 実行時刻に依存させないための固定の「今日」。 */
        private val FIXED_TODAY: LocalDate = LocalDate.of(2026, 8, 27)

        /** 行タップで開いた時点の選択日。 */
        private val INITIAL_DATE: LocalDate = LocalDate.of(2026, 8, 2)

        /** 開いた後にカレンダー上で選び直す日付。 */
        private val PICKED_DATE: LocalDate = LocalDate.of(2026, 8, 19)

        /** 開いた後に月送りで移る月（の初日）。 */
        private val OTHER_MONTH: LocalDate = LocalDate.of(2026, 10, 1)

        /** 再生成後に狭めた範囲（[PICKED_DATE] を含まない）。 */
        private val NARROWED_MIN: LocalDate = LocalDate.of(2026, 9, 1)
        private val NARROWED_MAX: LocalDate = LocalDate.of(2026, 9, 30)

        private const val THEME_BACKGROUND: Int = 0xFFF2EFE6.toInt()
        private const val THEME_ACCENT: Int = 0xFFFFBF00.toInt()
        private const val THEME_TEXT: Int = 0xFF555555.toInt()

        /** 再生成前の Theme の選択面の字の色。 */
        private const val PICKER_TEXT_BEFORE: Int = 0xFF8F6500.toInt()

        /** 再生成までに適用した Theme の選択面の字の色。 */
        private const val PICKER_TEXT_AFTER: Int = 0xFF00897B.toInt()
    }
}
