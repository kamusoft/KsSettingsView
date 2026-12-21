package jp.kamusoft.kssettingsview.ui

import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Rect
import android.graphics.drawable.ColorDrawable
import android.os.Bundle
import android.text.InputType
import android.text.Layout
import android.text.StaticLayout
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.TextView
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.sp
import androidx.fragment.app.FragmentActivity
import com.google.android.material.R as MaterialR
import jp.kamusoft.kssettingsview.core.Cell
import jp.kamusoft.kssettingsview.core.CellTitleAlignment
import jp.kamusoft.kssettingsview.core.Section
import jp.kamusoft.kssettingsview.core.SettingsRoot
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.android.controller.ActivityController
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.time.LocalTime
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.roundToInt

/**
 * `Theme.cellTitleWrapRatio` を指定した行の、title と行内の値の幅の分け方・折り返し・行の高さを
 * 検証する（core/ADR-0039）。比率を指定しない行の幅配分は [CellRowWidthAllocationTest] が固定する。
 *
 * 行は Store → Host → RecyclerView の実際の経路で描かせる。「全文が描かれている」は行数では判定せず、
 * その幅で全文に必要な高さと、描画範囲に入った文字の範囲の両方で確かめる（[isFullyDrawn]）。
 *
 * `@GraphicsMode(NATIVE)`: legacy graphics では末尾の省略と文字の幅が実物と違うため、実 Skia を使う。
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class TitleWrappingTest {

    /** [KsSettingsView] を載せる器だけを持つホスト Activity。 */
    class HostActivity : FragmentActivity() {
        lateinit var container: FrameLayout

        override fun onCreate(savedInstanceState: Bundle?) {
            setTheme(MaterialR.style.Theme_Material3_Light_NoActionBar)
            super.onCreate(savedInstanceState)
            container = FrameLayout(this)
            setContentView(container)
        }
    }

    private val controller: ActivityController<HostActivity> by lazy {
        Robolectric.buildActivity(HostActivity::class.java).setup()
    }

    private val activity: HostActivity get() = controller.get()

    @After
    fun tearDown() {
        controller.close()
    }

    // MARK: - 比率を指定しないときの維持

    /** 非有限値は未指定と同じに描く。値のない行・値のある行・入力欄の行とも 1 行 + 末尾省略のまま。 */
    @Test
    fun `未指定と非有限値では title が 1 行で末尾省略される`() {
        val cells = listOf(
            LabelCell(id = "a", title = LONG_TITLE),
            LabelCell(id = "b", title = LONG_TITLE, valueText = LONG_VALUE),
            EntryCell(id = "c", title = LONG_TITLE, text = "入力"),
            ButtonCell(id = "d", title = LONG_TITLE),
        )
        val plain = Host(cells, theme(null))
        for (ratio in listOf(null, Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY)) {
            val host = Host(cells, theme(ratio))
            for (position in cells.indices) {
                val row = host.row(position)
                assertTrue("$ratio 行 $position は 1 行の設定", row.title.isSingleLine)
                assertEquals("$ratio 行 $position は 1 行", 1, row.title.lineCount)
                assertTrue(
                    "$ratio 行 $position は末尾が省略される",
                    row.title.layout.getEllipsisCount(0) > 0,
                )
                assertEquals("行の高さは最低の高さ", minRowHeight, row.root.height)
                assertEquals(RowGeometry(plain.row(position)), RowGeometry(row))
            }
        }
    }

    /** 未指定のときは、空文字の `valueText` を値のある行として扱う。 */
    @Test
    fun `未指定では空文字の valueText の扱いを変えない`() {
        val row = Host(listOf(LabelCell(title = "通知", valueText = "")), theme(null)).row(0)
        assertEquals(View.VISIBLE, row.value.visibility)
        assertTrue("title はコンテンツ幅のまま", row.title.width < row.main.width)
    }

    // MARK: - 値のない行

    @Test
    fun `スイッチの行の長い title が折り返す`() {
        val row = Host(listOf(SwitchCell(title = LONG_TITLE, icon = icon, isOn = true)), theme(0.7)).row(0)

        assertWrapped(row.title)
        assertEquals("title は主行の全幅を使う", row.main.width, row.title.width)
        assertTrue("最低の高さより高い", row.root.height > minRowHeight)
        assertHeightFitsContent(row)
        assertVerticallyCentered(row.icon, row)
        assertVerticallyCentered(row.accessory, row)
        assertTrue("主行はスイッチの手前まで", row.main.right <= row.accessory.left)
    }

    @Test
    fun `値のない行の折り返す位置は比率で変わらない`() {
        val cells = listOf(SwitchCell(id = "a", title = LONG_TITLE), ButtonCell(id = "b", title = LONG_TITLE))
        val narrow = Host(cells, theme(0.3))
        val wide = Host(cells, theme(0.7))
        for (position in cells.indices) {
            val row = narrow.row(position)
            assertEquals("title は主行の全幅を使う", row.main.width, row.title.width)
            assertWrapped(row.title)
            assertEquals(lineStarts(wide.row(position).title), lineStarts(row.title))
            assertEquals(RowGeometry(wide.row(position)), RowGeometry(row))
        }
    }

    @Test
    fun `すべての組み込みの Cell で長い title が全文描かれる`() {
        val cells = listOf(
            LabelCell(id = "label", title = LONG_TITLE),
            CommandCell(id = "command", title = LONG_TITLE),
            ButtonCell(id = "button", title = LONG_TITLE),
            ButtonCell(id = "button-icon", title = LONG_TITLE, icon = icon),
            SwitchCell(id = "switch", title = LONG_TITLE),
            CheckboxCell(id = "checkbox", title = LONG_TITLE),
            RadioCell(id = "radio", title = LONG_TITLE, groupId = "g", value = "1", selectedValue = "1"),
            SimpleCheckCell(id = "check", title = LONG_TITLE, isChecked = true),
            PickerCell(id = "picker", title = LONG_TITLE, items = listOf(PickerItem("項目")), selectedIndex = 0),
            NumberPickerCell(id = "number", title = LONG_TITLE, value = 20, unit = "枚"),
            TimePickerCell(id = "time", title = LONG_TITLE, time = LocalTime.of(19, 0)),
            DatePickerCell(id = "date", title = LONG_TITLE),
            EntryCell(id = "entry", title = LONG_TITLE, text = "入力"),
        )
        val host = Host(cells, theme(0.6))
        for ((position, cell) in cells.withIndex()) {
            val row = host.row(position)
            assertWrapped(row.title, cell.id)
            if (row.hasValue) assertFullyDrawn(row.value, cell.id)
            assertHeightFitsContent(row, cell.id)
            assertVerticallyCentered(row.accessory, row, cell.id)
        }
    }

    @Test
    fun `ボタンの行では折り返した各行が titleAlignment にそろう`() {
        for (aux in listOf<KsImage?>(null, icon)) {
            for (alignment in CellTitleAlignment.entries) {
                val cell = ButtonCell(title = LONG_TITLE, icon = aux, titleAlignment = alignment)
                val title = Host(listOf(cell), theme(0.5)).row(0).title
                assertWrapped(title)
                assertEachLineAligned(title, alignment)
            }
        }
    }

    @Test
    fun `折り返した title の下に description が続く`() {
        val cells = listOf(
            SwitchCell(id = "a", title = LONG_TITLE, description = LONG_VALUE),
            LabelCell(id = "b", title = LONG_TITLE, valueText = LONG_VALUE, description = LONG_VALUE),
        )
        val host = Host(cells, theme(0.7))
        for (position in cells.indices) {
            val row = host.row(position)
            assertWrapped(row.title)
            assertFullyDrawn(row.description)
            assertTrue("description は主行の下に続く", row.description.top >= row.main.bottom)
            assertHeightFitsContent(row)
        }
    }

    @Test
    fun `空文字の valueText の行は値のない行として折り返す`() {
        val cells = listOf(
            LabelCell(id = "a", title = LONG_TITLE, valueText = ""),
            LabelCell(id = "b", title = LONG_TITLE),
        )
        val host = Host(cells, theme(0.4))
        assertEquals(host.row(0).main.width, host.row(0).title.width)
        assertWrapped(host.row(0).title)
        assertEquals(RowGeometry(host.row(1)), RowGeometry(host.row(0)))
    }

    // MARK: - valueText のある行

    @Test
    fun `1 行に並ぶ行は指定しないときと同じ配分になる`() {
        val cells = listOf(
            LabelCell(id = "a", title = "学習のお知らせを受け取る", valueText = "毎日"),
            LabelCell(id = "b", title = "通知", valueText = "毎日 19:00 と 21:00"),
        )
        val plain = Host(cells, theme(null))
        val host = Host(cells, theme(0.3))
        assertTrue(
            "前提: title が 3 割を超える",
            naturalWidth(host.row(0).title) > availableWidth(host.row(0)) * 0.3,
        )
        for (position in cells.indices) {
            val row = host.row(position)
            assertEquals(1, row.title.lineCount)
            assertEquals(1, row.value.lineCount)
            assertFullyDrawn(row.title)
            assertFullyDrawn(row.value)
            assertEquals(RowGeometry(plain.row(position)), RowGeometry(row))
            assertTrue("描いた画像も同じ", draw(plain.row(position)).sameAs(draw(row)))
        }
    }

    /** 1 行に並ぶ行の値は、指定しないときと同じ画素に描く。 */
    @Test
    fun `1 行に並ぶ行の値は指定しないときと同じ位置に描かれる`() {
        // ヘブライ文字は、テスト環境でも幅に端数が出る。端数の扱いの違いを見るために入れる。
        val cells = listOf("オン", "1,234.5 km", "Wi-Fi הביתית", "Wi-Fi הסנכרון", "末尾の空白  ", "שלום", "הסנכרון Wi-Fi")
            .mapIndexed { index, text -> LabelCell(id = "$index", title = "通信", valueText = text) }
        declareRtlSupport()
        for (direction in listOf(View.LAYOUT_DIRECTION_LTR, View.LAYOUT_DIRECTION_RTL)) {
            activity.container.layoutDirection = direction
            assertSingleLineValuesMatchUnspecified(cells)
        }
    }

    private fun assertSingleLineValuesMatchUnspecified(cells: List<LabelCell>) {
        val plain = Host(cells, theme(null))
        val host = Host(cells, theme(0.7))
        for (width in listOf(320, 333, 390)) {
            plain.layout(width)
            host.layout(width)
            assertTrue(
                "前提: 端数のある幅の値がある",
                cells.indices.any { host.row(it).value.layout.getLineRight(0) % 1f != 0f },
            )
            for (position in cells.indices) {
                val value = host.row(position).value
                assertEquals("前提: 1 行の値", 1, value.lineCount)
                assertTrue("前提: 値の列に余白がある", value.layout.width - value.layout.getLineMax(0) > value.textSize)
                assertTrue(
                    "${cells[position].valueText} 幅 $width 向き ${host.view.layoutDirection}",
                    draw(plain.row(position)).sameAs(draw(host.row(position))),
                )
            }
        }
    }

    /** 自然な幅の和が分ける幅にちょうど収まる幅では分けず、1px 狭いと分ける。 */
    @Test
    fun `ちょうど収まる幅を境に分け方が切り替わる`() {
        val host = Host(listOf(LabelCell(title = "学習のお知らせ", valueText = "毎日 19:00")), theme(0.5))
        val natural = naturalWidth(host.row(0).title) + naturalWidth(host.row(0).value)
        val exactWidth = host.row(0).root.width - availableWidth(host.row(0)) + natural

        host.layout(width = exactWidth)
        assertEquals(1, host.row(0).title.lineCount)
        assertEquals(1, host.row(0).value.lineCount)

        host.layout(width = exactWidth - 1)
        assertTrue(host.row(0).title.lineCount + host.row(0).value.lineCount > 2)
        assertFullyDrawn(host.row(0).title)
        assertFullyDrawn(host.row(0).value)
    }

    @Test
    fun `どちらも長い行は比率で分けて折り返す`() {
        val host = Host(
            listOf(CommandCell(title = LONG_TITLE, valueText = LONG_VALUE, icon = icon)),
            theme(0.7),
        )
        val row = host.row(0)

        assertTitleShare(row, 0.7)
        assertWrapped(row.title)
        assertWrapped(row.value)
        assertHeightFitsContent(row)
        assertEquals("title と値は縦の中央でそろう", centerY(row.title), centerY(row.value), 0.5f)
        assertVerticallyCentered(row.icon, row)
        assertVerticallyCentered(row.accessory, row)
    }

    /** 折り返した値は、行の始まりがそろい、最も長い行が trailing の端に届く。 */
    @Test
    fun `折り返した値は行の始まりがそろいかたまりが trailing 側に寄る`() {
        // 1 行に 1 語しか入らず、どの行も値の列の幅に届かない値。行の長さには差を付ける。
        val value = "Synchronize connections\nWi-Fi"
        val row = Host(listOf(LabelCell(title = LONG_TITLE, valueText = value)), theme(0.6)).row(0)
        assertWrapped(row.value)
        assertBlock(row.value, startsAtLeft = true)
    }

    /** 1 行に収まる値は、並ぶ行でも title を折り返した行でも trailing の端に付く。 */
    @Test
    fun `1 行の値は trailing の端に付く`() {
        for (title in listOf("通信", LONG_TITLE)) {
            val value = Host(listOf(LabelCell(title = title, valueText = "オン")), theme(0.5)).row(0).value
            val (_, end) = inkExtents(value).single()
            assertTrue("$title 右の余白", contentWidth(value) - 1 - end <= value.textSize * 0.5f)
        }
    }

    /** 左から右へ並べる画面に、右から左へ書く文字の値を出すと、行の始まりの右端が trailing の端に付く。 */
    @Test
    fun `画面と逆向きに書く値は行の始まりが trailing の端にそろう`() {
        declareRtlSupport()
        val row = Host(listOf(LabelCell(title = LONG_TITLE, valueText = RTL_VALUE)), theme(0.6)).row(0)
        assertWrapped(row.value)
        assertEquals(
            "前提: 値の段落は右から左",
            Layout.DIR_RIGHT_TO_LEFT,
            row.value.layout.getParagraphDirection(0),
        )
        assertEachLineAligned(row.value, CellTitleAlignment.END)
    }

    /** 右から左へ並べる画面では、行の始まりが右、trailing の端が左になる。 */
    @Test
    fun `右から左へ並べる画面では折り返した値の向きが逆になる`() {
        declareRtlSupport()
        activity.container.layoutDirection = View.LAYOUT_DIRECTION_RTL
        // 1 行に 1 語しか入らず、どの行も値の列の幅に届かない値。
        val value = "האלחוטית האלחוטית האלחוטית"
        val row = Host(listOf(LabelCell(title = LONG_TITLE, valueText = value)), theme(0.7)).row(0)
        assertTrue("前提: 値の列が左にある", row.value.left < row.title.left)
        assertWrapped(row.value)
        assertBlock(row.value, startsAtLeft = false)
    }

    @Test
    fun `title と値の書体の大きさが違う行も内容の高さになる`() {
        val theme = theme(0.5).copy(cellValueTextFont = TextStyle(fontSize = 30.sp))
        val cells = listOf(
            LabelCell(id = "a", title = LONG_TITLE, valueText = LONG_VALUE.take(16)),
            LabelCell(id = "b", title = LONG_TITLE + LONG_TITLE, valueText = "オン"),
        )
        val host = Host(cells, theme)
        for (position in cells.indices) {
            val row = host.row(position)
            assertWrapped(row.title)
            assertFullyDrawn(row.value)
            assertHeightFitsContent(row)
            assertEquals(centerY(row.title), centerY(row.value), 0.5f)
        }
    }

    @Test
    fun `値が短い行では余った幅を title が使う`() {
        val row = Host(listOf(LabelCell(title = LONG_TITLE, valueText = "オン")), theme(0.5)).row(0)

        assertEquals("値は自然な幅", naturalWidth(row.value), row.value.width)
        assertEquals(1, row.value.lineCount)
        assertFullyDrawn(row.value)
        assertEquals(availableWidth(row) - naturalWidth(row.value), contentWidth(row.title))
        assertWrapped(row.title)
        assertEquals(centerY(row.title), centerY(row.value), 0.5f)
    }

    @Test
    fun `title が短い行では余った幅を値が使う`() {
        val row = Host(listOf(LabelCell(title = "接続", valueText = LONG_VALUE)), theme(0.7)).row(0)

        assertEquals("title は自然な幅", naturalWidth(row.title), contentWidth(row.title))
        assertEquals(1, row.title.lineCount)
        assertFullyDrawn(row.title)
        assertEquals(availableWidth(row) - naturalWidth(row.title), row.value.width)
        assertWrapped(row.value)
        assertEquals(centerY(row.title), centerY(row.value), 0.5f)
    }

    @Test
    fun `端の比率でも title と値のどちらも消えない`() {
        val cells = listOf(LabelCell(title = LONG_TITLE, valueText = LONG_VALUE))
        val expected = listOf(0.0 to 0.1, -5.0 to 0.1, 0.1 to 0.1, 1.0 to 0.9, 7.0 to 0.9, 0.9 to 0.9)
        for ((ratio, share) in expected) {
            val row = Host(cells, theme(ratio), height = 4000).row(0)
            assertTitleShare(row, share)
            assertTrue("$ratio title が消えない", contentWidth(row.title) > 0)
            assertTrue("$ratio 値が消えない", row.value.width > 0)
            assertFullyDrawn(row.title, "$ratio")
            assertFullyDrawn(row.value, "$ratio")
        }
    }

    @Test
    fun `改行を含む title は幅に余裕があっても行を分ける`() {
        val host = Host(
            listOf(
                LabelCell(id = "a", title = "学習の\nお知らせ", valueText = "オン"),
                SwitchCell(id = "b", title = "学習の\nお知らせ"),
                EntryCell(id = "c", title = "学習の\nお知らせ", text = "入力"),
            ),
            theme(0.7),
        )
        for (position in 0..2) {
            val title = host.row(position).title
            assertEquals("行 $position", listOf(0, 4), lineStarts(title))
            assertFullyDrawn(title)
        }
        val row = host.row(0)
        assertEquals("title は最も長い行の幅", naturalWidth(row.title), contentWidth(row.title))
        assertEquals(1, row.value.lineCount)
        assertEquals(centerY(row.title), centerY(row.value), 0.5f)
        val entry = host.row(2)
        assertEquals(centerY(entry.title), centerY(entry.field), 0.5f)
    }

    @Test
    fun `Picker 系の Cell の自動の値も分かれる`() {
        val cells = listOf(
            PickerCell(id = "a", title = LONG_TITLE, items = listOf(PickerItem(LONG_VALUE)), selectedIndex = 0),
            TimePickerCell(id = "b", title = LONG_TITLE, time = LocalTime.of(19, 0)),
        )
        val host = Host(cells, theme(0.6))
        assertTitleShare(host.row(0), 0.6)
        assertWrapped(host.row(0).value)
        for (position in cells.indices) {
            val row = host.row(position)
            assertTrue("値が表示される", row.hasValue)
            assertWrapped(row.title)
            assertFullyDrawn(row.value)
            assertTrue("矢印がある", row.accessory.height > 0)
            assertVerticallyCentered(row.accessory, row)
        }
    }

    @Test
    fun `値を持つスイッチの行は値のある行として分かれる`() {
        val host = Host(
            listOf(
                SwitchCell(id = "a", title = LONG_TITLE, valueText = LONG_VALUE),
                SwitchCell(id = "b", title = "通知"),
            ),
            theme(0.6),
        )
        val row = host.row(0)
        assertTitleShare(row, 0.6)
        assertWrapped(row.title)
        assertWrapped(row.value)
        assertTrue(row.accessory.width > 0)
        assertEquals("スイッチの幅は縮まない", host.row(1).accessory.width, row.accessory.width)
    }

    /** 文字の見え方は保証しない幅でも、測り直しが終わって行が並ぶ。 */
    @Test
    fun `主行が極端に狭い行でも測り直しが終わる`() {
        val host = Host(
            listOf(
                SwitchCell(id = "a", title = LONG_TITLE, valueText = LONG_VALUE, icon = icon),
                EntryCell(id = "b", title = LONG_TITLE, text = "入力", icon = icon),
                CommandCell(id = "c", title = LONG_TITLE, icon = icon),
            ),
            theme(0.7),
            height = 20_000,
        )
        for (width in listOf(0, 1, 20, 48, 72, 100, 110, 120, 130, 140)) {
            host.layout(width = width)
            assertFalse("幅 $width のレイアウトが確定する", host.view.isLayoutRequested)
            for (position in 0..2) {
                val row = host.rowOrNull(position) ?: continue
                assertTrue("title は主行からはみ出さない", row.title.right <= row.main.width)
            }
        }
        host.layout(width = DEFAULT_WIDTH)
        for (position in 0..2) assertWrapped(host.row(position).title)
    }

    // MARK: - 入力欄の行

    @Test
    fun `入力欄の行では title の上限が比率になり入力欄の幅が残る`() {
        val row = Host(listOf(EntryCell(title = LONG_TITLE, text = "入力")), theme(0.7)).row(0)

        assertTitleShare(row, 0.7)
        assertWrapped(row.title)
        assertEquals(availableWidth(row) * 0.3, row.field.width.toDouble(), 1.0)
        assertEquals("入力欄は主行の右端まで占める", row.main.width, row.field.right)
        assertEquals(centerY(row.title), centerY(row.field), 0.5f)
        assertHeightFitsContent(row)
    }

    @Test
    fun `入力欄の行では上限に収まる title が指定しないときと同じになる`() {
        val cells = listOf(EntryCell(title = "名前", text = LONG_VALUE))
        val row = Host(cells, theme(0.5)).row(0)
        assertEquals(naturalWidth(row.title), contentWidth(row.title))
        assertEquals(RowGeometry(Host(cells, theme(null)).row(0)), RowGeometry(row))
    }

    @Test
    fun `入力しても title の折り返しとフォーカスは変わらない`() {
        val cell = EntryCell(id = "entry", title = LONG_TITLE, text = "")
        val host = Host(listOf(cell), theme(0.7))
        val before = RowGeometry(host.row(0))
        val field = host.row(0).field
        assertTrue(field.requestFocus())

        val typed = "abcdefghijklmnopqrstuvwxyz".repeat(3)
        for (char in typed) {
            val keyCode = KeyEvent.KEYCODE_A + (char - 'a')
            field.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
            field.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, keyCode))
        }
        host.replace(cell.copy(text = typed))

        assertEquals(before, RowGeometry(host.row(0)))
        assertWrapped(host.row(0).title)
        assertEquals(typed, host.row(0).field.text.toString())
        assertTrue("同じ入力欄が使われ続ける", field === host.row(0).field)
        assertTrue("フォーカスは入力欄に残る", field.isFocused)
    }

    @Test
    fun `複数行の入力の設定は折り返しを指定しても変わらない`() {
        // 比率を指定しない長い title の行は入力欄の幅が 0 になり、フォーカスを受け取れない。
        for ((ratio, title) in listOf(null to "メモ", 0.7 to LONG_TITLE)) {
            val cell = EntryCell(
                id = "entry",
                title = title,
                text = "あ",
                keyboardType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_MULTI_LINE,
            )
            val host = Host(listOf(cell), theme(ratio))
            val row = host.row(0)
            val titleLines = lineStarts(row.title)
            val titleWidth = row.title.width
            assertTrue(row.field.requestFocus())
            (row.field as EditText).setSelection(1)
            row.field.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER))
            row.field.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_ENTER))
            host.layout()

            assertEquals("$ratio Enter で改行が入る", "あ\n", row.field.text.toString())
            assertEquals("$ratio 入力欄は 2 行になる", 2, row.field.lineCount)
            assertEquals(titleWidth, host.row(0).title.width)
            assertEquals(titleLines, lineStarts(host.row(0).title))
        }
    }

    // MARK: - 表示中の行の追随

    @Test
    fun `表示中に文字を大きくすると行が伸びる`() {
        val host = Host(
            listOf(
                SwitchCell(id = "a", title = "学習のお知らせを受け取る"),
                LabelCell(id = "b", title = "学習のお知らせ", valueText = "毎日 19:00"),
            ),
            theme(0.6),
        )
        for (position in 0..1) {
            assertEquals(1, host.row(position).title.lineCount)
            assertEquals(minRowHeight, host.row(position).root.height)
        }
        val shown = (0..1).map { host.row(it).root }

        host.applyTheme(theme(0.6, fontSize = 44))

        for (position in 0..1) {
            val row = host.row(position)
            assertTrue("同じ行が使われ続ける", shown[position] === row.root)
            assertWrapped(row.title)
            if (row.hasValue) assertFullyDrawn(row.value)
            assertTrue(row.root.height > minRowHeight)
            assertHeightFitsContent(row)
        }
    }

    @Test
    fun `表示中に比率を替えて外すと元の描画に戻る`() {
        val cells = listOf(
            LabelCell(id = "a", title = LONG_TITLE, valueText = LONG_VALUE),
            SwitchCell(id = "b", title = LONG_TITLE, isOn = true),
            EntryCell(id = "c", title = LONG_TITLE, text = "入力"),
            LabelCell(id = "d", title = "通知", valueText = "オン"),
            ButtonCell(id = "e", title = LONG_TITLE),
            LabelCell(id = "f", title = "通知", valueText = LONG_VALUE),
            LabelCell(id = "g", title = "通知", valueText = ""),
        )
        // 縦の揃え方 (中央とベースライン) の違いが位置に出るよう、値の書体だけを大きくする。
        fun theme(ratio: Double?) = this.theme(ratio).copy(cellValueTextFont = TextStyle(fontSize = 30.sp))
        val plain = Host(cells, theme(null))
        val host = Host(cells, theme(0.7))
        assertTitleShare(host.row(0), 0.7)

        host.applyTheme(theme(0.3))
        assertTitleShare(host.row(0), 0.3)
        assertWrapped(host.row(0).title)
        assertWrapped(host.row(0).value)
        assertHeightFitsContent(host.row(0))

        host.applyTheme(theme(null))
        for (position in cells.indices) {
            val row = host.row(position)
            assertTrue("行 $position は 1 行の設定に戻る", row.title.isSingleLine && row.value.isSingleLine)
            assertEquals("行 $position", RowGeometry(plain.row(position)), RowGeometry(row))
            assertTrue("行 $position の画像が同じ", draw(plain.row(position)).sameAs(draw(row)))
        }
    }

    /** 高さの変わらない値の変更も含めて、そのつど初めて描いたときと同じ形になる。 */
    @Test
    fun `表示中の行の値が変わると幅と高さが合い直す`() {
        val theme = theme(0.5)
        fun cell(value: String?) = LabelCell(id = "cell", title = "学習の同期に使う接続の名前", valueText = value)
        val host = Host(listOf(cell("Wi-Fi")), theme)
        val values = listOf(
            LONG_VALUE + LONG_VALUE, "Wi-Fi", "自宅の無線 LAN を使う", "オン", LONG_VALUE, null, "Wi-Fi", "", "オン",
        )
        for (value in values) {
            host.replace(cell(value))

            val row = host.row(0)
            assertEquals("値 $value", RowGeometry(Host(listOf(cell(value)), theme).row(0)), RowGeometry(row))
            assertFullyDrawn(row.title)
            if (row.hasValue) assertFullyDrawn(row.value)
            if ((value?.length ?: 0) > 40) assertTrue(row.root.height > minRowHeight)
        }
    }

    /** 行の高さも値の行数も変わらない値の変更でも、title の幅が合い直す。 */
    @Test
    fun `値の行数が変わらない更新でも title の幅が合い直す`() {
        val theme = theme(0.5)
        fun cell(value: String) = LabelCell(id = "cell", title = LONG_TITLE, valueText = value)
        val host = Host(listOf(cell("毎日 19:00")), theme)
        val before = host.row(0).title.width

        host.replace(cell("オン"))

        assertTrue("title の幅が広がる", host.row(0).title.width > before)
        assertEquals(RowGeometry(Host(listOf(cell("オン")), theme).row(0)), RowGeometry(host.row(0)))
    }

    @Test
    fun `同じ行でアクセサリの有無が変わると分け直す`() {
        fun cell(hideArrow: Boolean) =
            CommandCell(id = "cell", title = LONG_TITLE, valueText = LONG_VALUE, hideArrow = hideArrow)
        val host = Host(listOf(cell(true)), theme(0.7))
        val widths = listOf(true, false, true).map { hideArrow ->
            host.replace(cell(hideArrow))
            val row = host.row(0)
            assertTitleShare(row, 0.7)
            assertWrapped(row.title)
            assertWrapped(row.value)
            assertHeightFitsContent(row)
            row.title.width
        }
        assertTrue("矢印があると狭まる ($widths)", widths[1] < widths[0])
        assertEquals(widths[0], widths[2])
    }

    @Test
    fun `表示中に幅が変わると折り返しと高さが合い直す`() {
        val host = Host(
            listOf(
                SwitchCell(id = "a", title = LONG_TITLE),
                LabelCell(id = "b", title = LONG_TITLE, valueText = "毎日 19:00"),
                EntryCell(id = "c", title = LONG_TITLE, text = "入力"),
            ),
            theme(0.6),
        )
        val before = (0..2).map { RowGeometry(host.row(it)) }
        for (position in 0..2) {
            assertWrapped(host.row(position).title)
            assertTrue(host.row(position).root.height > minRowHeight)
        }

        repeat(2) {
            host.layout(width = 1600)
            for (position in 0..2) {
                assertEquals(1, host.row(position).title.lineCount)
                assertFullyDrawn(host.row(position).title)
                assertEquals(minRowHeight, host.row(position).root.height)
            }

            host.layout(width = DEFAULT_WIDTH)
            assertEquals(before, (0..2).map { RowGeometry(host.row(it)) })
            for (position in 0..2) assertWrapped(host.row(position).title)
        }
    }

    /** 行を描いた後に同じ指定を当て直しても、折り返しの設定と幅の配分は測り直しを増やさない。 */
    @Test
    fun `折り返しの設定と配分は値が変わらなければ測り直しを求めない`() {
        val theme = theme(0.6)
        val cells = listOf(
            LabelCell(id = "a", title = LONG_TITLE, valueText = LONG_VALUE),
            LabelCell(id = "b", title = "通知", valueText = LONG_VALUE),
            SwitchCell(id = "c", title = LONG_TITLE),
            EntryCell(id = "d", title = LONG_TITLE, text = "入力"),
        )
        val host = Host(cells, theme)
        for (position in cells.indices) {
            val row = host.row(position)
            assertFalse(row.main.isLayoutRequested)
            applyTitleWrapping(row.views, EffectiveStyle.effectiveTitleWrapRatio(theme))
            applyTitleWidthMode(row.views, fillsRow = position == 2)
            assertFalse("行 $position", row.main.isLayoutRequested)
        }
    }

    // MARK: - 再利用

    @Test
    fun `再利用された行に前の折り返しが残らない`() {
        val theme = theme(0.6)
        // 同じ型の Cell だけを並べ、違う形の行どうしで ViewHolder を使い回させる。
        val kinds = listOf(
            LONG_TITLE to LONG_VALUE,
            "通知" to "オン",
            LONG_TITLE + LONG_TITLE to null,
            "通知" to LONG_VALUE,
            LONG_TITLE to "オン",
            "通知" to null,
        )
        val expected = kinds.map { (title, value) ->
            RowGeometry(Host(listOf(LabelCell(title = title, valueText = value)), theme).row(0))
        }
        val cells = (0 until 60).map { index ->
            val (title, value) = kinds[index % kinds.size]
            LabelCell(id = "cell-$index", title = title, valueText = value)
        }
        val host = Host(cells, theme, height = 500)
        val drawnKindsByView = mutableMapOf<View, MutableSet<Int>>()

        fun check(step: String) {
            val positions = host.visiblePositions()
            assertTrue("$step: 行が見えている", positions.isNotEmpty())
            for (position in positions) {
                val row = host.row(position)
                assertEquals("$step 行 $position", expected[position % kinds.size], RowGeometry(row))
                assertFullyDrawn(row.title, "$step 行 $position")
                if (row.hasValue) assertFullyDrawn(row.value, "$step 行 $position")
                drawnKindsByView.getOrPut(row.root) { mutableSetOf() } += position % kinds.size
            }
        }

        check("先頭")
        while (host.recyclerView.canScrollVertically(1)) {
            host.recyclerView.scrollBy(0, 300)
            check("下へ ${host.recyclerView.computeVerticalScrollOffset()}")
        }
        assertTrue("端まで送った", cells.lastIndex in host.visiblePositions())
        while (host.recyclerView.canScrollVertically(-1)) {
            host.recyclerView.scrollBy(0, -300)
            check("上へ ${host.recyclerView.computeVerticalScrollOffset()}")
        }
        assertTrue("先頭へ戻した", 0 in host.visiblePositions())
        assertTrue(
            "違う形の行に使い回された View がないと、残りの検証にならない",
            drawnKindsByView.values.any { it.size > 1 },
        )
    }

    // MARK: - 固定の高さ

    @Test
    fun `固定の高さの行は折り返しても伸びず隣の行へはみ出さない`() {
        val longTitle = LONG_TITLE + LONG_TITLE
        val theme = theme(0.7).copy(hasUnevenRows = false, rowHeight = 70)
        val rowHeight = (70 * density).toInt()
        val cells = listOf(
            LabelCell(id = "a", title = longTitle, valueText = LONG_VALUE + LONG_VALUE),
            SwitchCell(id = "b", title = longTitle, description = LONG_VALUE),
            LabelCell(id = "c", title = ""),
        )
        val host = Host(cells, theme)
        for (position in 0..1) {
            val row = host.row(position)
            assertEquals(rowHeight, row.root.height)
            assertTrue("折り返している", row.title.lineCount > 1)
            assertEquals(row.root.bottom, host.row(position + 1).root.top)
        }

        // 一覧ごと描き、文字のない 3 行目に上の行の文字が届いていないことを画素で確かめる。
        val emptyRow = host.row(2).root
        val bitmap = Bitmap.createBitmap(host.view.width, host.view.height, Bitmap.Config.ARGB_8888)
        host.view.draw(Canvas(bitmap))
        val below = (emptyRow.top + 2 until emptyRow.bottom - 2).flatMap { y ->
            (0 until bitmap.width).map { x -> bitmap.getPixel(x, y) }
        }
        assertEquals("3 行目は背景の色だけ", 1, below.toSet().size)
        val above = (0 until emptyRow.top).flatMap { y -> (0 until bitmap.width).map { x -> bitmap.getPixel(x, y) } }
        assertTrue("前提: 上の行には文字が描かれている", above.toSet().size > 1)
    }

    // MARK: - Helper: 一覧

    private val density: Float get() = activity.resources.displayMetrics.density

    private val minRowHeight: Int get() = (EffectiveStyle.MIN_ROW_HEIGHT_DP * density).toInt()

    private val icon: KsImage = KsImage.Drawable(ColorDrawable(0xFF00AA00.toInt()))

    private fun theme(ratio: Double?, fontSize: Int = 16) = Theme(
        cellTitleFont = TextStyle(fontSize = fontSize.sp),
        cellTitleWrapRatio = ratio,
    )

    /**
     * 利用側のアプリが右から左の表示への対応（`android:supportsRtl`）を宣言した状態にする。宣言が無い
     * アプリでは、OS が View の向きと文字の揃え方の指定をどちらも無視する。
     */
    private fun declareRtlSupport() {
        activity.applicationInfo.flags = activity.applicationInfo.flags or ApplicationInfo.FLAG_SUPPORTS_RTL
    }

    /** 設定画面を Activity に載せ、Store から一覧の実際の経路で行を描かせる。 */
    private inner class Host(cells: List<Cell>, theme: Theme, private val height: Int = 3000) {
        private val store = SettingsRootStore(
            initialRoot = SettingsRoot(sections = listOf(Section(id = "section", cells = cells))),
            initialTheme = theme,
        )
        private var width = DEFAULT_WIDTH

        val view = KsSettingsView(activity)

        val recyclerView get() = view.internalRecyclerView()

        init {
            activity.container.addView(view)
            view.bind(store)
            awaitConvergence(view) { committedCellIds(view) == cells.map { it.id } }
            layout()
        }

        fun layout(width: Int = this.width) {
            this.width = width
            // Activity 自身が行うレイアウトでも同じ大きさになるよう、器の側の指定も合わせる。
            view.layoutParams = FrameLayout.LayoutParams(width, height)
            view.measure(
                View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY),
            )
            view.layout(0, 0, width, height)
        }

        fun applyTheme(theme: Theme) {
            store.applyTheme(theme)
            awaitConvergence(view) { view.theme == theme }
            layout()
        }

        fun replace(cell: Cell) {
            store.replaceCell(cell.id, cell)
            awaitConvergence(view) {
                view.internalMainListAdapter().currentList.any { (it as? CellListItem.CellRow)?.cell == cell }
            }
            layout()
        }

        fun rowOrNull(position: Int): Row? =
            recyclerView.findViewHolderForAdapterPosition(position)?.let { Row(baseViewsOf(it)) }

        fun row(position: Int): Row = requireNotNull(rowOrNull(position)) { "行 $position が表示されていない" }

        fun visiblePositions(): List<Int> = (0 until recyclerView.childCount)
            .map(recyclerView::getChildAt)
            .filter { it.bottom > 0 && it.top < recyclerView.height }
            .map(recyclerView::getChildAdapterPosition)
    }

    private fun baseViewsOf(holder: Any): CellBaseViews = when (holder) {
        is LabelCellViewHolder -> holder.views
        is CommandCellViewHolder -> holder.views
        is ButtonCellViewHolder -> holder.views
        is SwitchCellViewHolder -> holder.views
        is CheckboxCellViewHolder -> holder.views
        is RadioCellViewHolder -> holder.views
        is SimpleCheckCellViewHolder -> holder.views
        is PickerCellViewHolder -> holder.views
        is NumberPickerCellViewHolder -> holder.views
        is TimePickerCellViewHolder -> holder.views
        is DatePickerCellViewHolder -> holder.views
        is EntryCellViewHolder -> holder.views
        else -> error("共通の行ではない: $holder")
    }

    /** 表示中の 1 行。 */
    private class Row(val views: CellBaseViews) {
        val root: ViewGroup get() = views.root
        val main: ViewGroup get() = views.contentRow
        val title: TextView get() = views.titleView
        val value: TextView get() = views.valueTextView
        val description: TextView get() = views.descriptionView
        val icon: View get() = views.iconView
        val accessory: View get() = views.accessoryHolder
        val hasValue: Boolean get() = value.visibility == View.VISIBLE

        /** 入力欄。`EntryCell` の行だけが持つ。 */
        val field: TextView get() = main.getChildAt(2) as TextView
    }

    /** 行の形。内容が同じ行どうしで、幅の分け方・揃え方・高さを比べるために使う。 */
    private data class RowGeometry(val rowHeight: Int, val frames: List<Rect>) {
        constructor(row: Row) : this(
            rowHeight = row.root.height,
            frames = (visibleChildren(row.root) + visibleChildren(row.main))
                .map { Rect(it.left, it.top, it.right, it.bottom) },
        )

        private companion object {
            fun visibleChildren(parent: ViewGroup): List<View> =
                (0 until parent.childCount).map(parent::getChildAt).filter { it.visibility == View.VISIBLE }
        }
    }

    /** 分ける幅（主行の幅から title と行内の値の間の余白を引いた幅）。 */
    private fun availableWidth(row: Row): Int = row.main.width - row.title.compoundPaddingRight

    private fun contentWidth(view: TextView): Int =
        view.width - view.compoundPaddingLeft - view.compoundPaddingRight

    private fun centerY(view: View): Float = (view.top + view.bottom) / 2f

    // MARK: - Helper: 文字の描画の判定

    /** 折り返さずに描いたときの文字の幅（padding を含まない）。View の設定に依らず、文字とフォントから求める。 */
    private fun naturalWidth(view: TextView): Int =
        ceil(Layout.getDesiredWidth(view.text, view.paint)).toInt()

    /** [view] の文字を今の幅で組み直した結果。View が持つ組みとは独立に、必要な高さを求める。 */
    private fun expectedLayout(view: TextView): StaticLayout =
        StaticLayout.Builder.obtain(view.text, 0, view.text.length, view.paint, contentWidth(view))
            .setIncludePad(view.includeFontPadding)
            .setUseLineSpacingFromFallbacks(view.isFallbackLineSpacing)
            .setBreakStrategy(view.breakStrategy)
            .setHyphenationFrequency(view.hyphenationFrequency)
            .build()

    private fun lineStarts(view: TextView): List<Int> =
        (0 until view.lineCount).map { view.layout.getLineStart(it) }

    /** 全文に必要な高さがあり、描画範囲に入る行が省略なしで末尾の文字まで含むか。 */
    private fun isFullyDrawn(view: TextView): Boolean {
        val layout = view.layout ?: return false
        val drawnEnd = (0 until layout.lineCount)
            .filter { layout.getLineBottom(it) <= view.height && layout.getEllipsisCount(it) == 0 }
            .maxOfOrNull { layout.getLineEnd(it) } ?: 0
        val widest = (0 until layout.lineCount).maxOf { layout.getLineMax(it) }
        return view.height >= expectedLayout(view).height &&
            drawnEnd == view.text.length &&
            widest <= contentWidth(view)
    }

    private fun assertFullyDrawn(view: TextView, what: String = "") {
        assertTrue(
            "$what「${view.text}」の全文が描かれていない: 大きさ ${view.width}x${view.height} / " +
                "必要な高さ ${expectedLayout(view).height}",
            isFullyDrawn(view),
        )
    }

    /** 2 行以上に折り返し、全文が描かれている。 */
    private fun assertWrapped(view: TextView, what: String = "") {
        assertTrue("$what 折り返している", view.lineCount > 1)
        assertFullyDrawn(view, what)
    }

    /** 描く直前の位置の補正まで済ませて、行を画像に描く。 */
    private fun draw(row: Row): Bitmap {
        row.root.viewTreeObserver.dispatchOnPreDraw()
        return Bitmap.createBitmap(row.root.width, row.root.height, Bitmap.Config.ARGB_8888)
            .also { row.root.draw(Canvas(it)) }
    }

    /** 実際に描いた画像で、各行の文字の左右の余白が揃え方のとおりかを確かめる。 */
    private fun assertEachLineAligned(view: TextView, alignment: CellTitleAlignment) {
        // 字形の左右の空きの分を許す。
        val tolerance = view.textSize * 0.5f
        var sawSlack = false
        inkExtents(view).forEachIndexed { line, (start, end) ->
            val left = start.toFloat()
            val right = (contentWidth(view) - 1 - end).toFloat()
            sawSlack = sawSlack || left + right > view.textSize * 2
            when (alignment) {
                CellTitleAlignment.START -> assertTrue("行 $line 左の余白 $left", left <= tolerance)
                CellTitleAlignment.CENTER -> assertTrue("行 $line 余白 $left / $right", abs(left - right) <= tolerance * 2)
                CellTitleAlignment.END -> assertTrue("行 $line 右の余白 $right", right <= tolerance)
            }
        }
        assertTrue("余白のある行がないと揃え方の検証にならない", sawSlack)
    }

    /** 各行の始まりがそろい、最も長い行が反対側の端に届くことを、実際に描いた画像で確かめる。 */
    private fun assertBlock(view: TextView, startsAtLeft: Boolean) {
        val last = contentWidth(view) - 1
        // 行の始まりから測った、文字の始まりと終わり。
        val extents = inkExtents(view).map { (left, right) -> if (startsAtLeft) left to right else last - right to last - left }
        // 字形の左右の空きの分を許す。
        val tolerance = view.textSize * 0.5f
        val starts = extents.map { it.first }
        assertTrue("行の始まり $starts", starts.max() - starts.min() <= tolerance)
        assertTrue("trailing の端 $extents", last - extents.maxOf { it.second } <= tolerance)
        assertTrue("前提: かたまりを寄せる余白がある $starts", starts.min() > tolerance)
    }

    /** View を画像に描き、行ごとの文字の左端と右端（px）を返す。 */
    private fun inkExtents(view: TextView): List<Pair<Int, Int>> {
        val layout = view.layout
        val bitmap = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        view.draw(Canvas(bitmap))
        return (0 until layout.lineCount).map { line ->
            val inked = (0 until contentWidth(view)).filter { x ->
                (layout.getLineTop(line) until layout.getLineBottom(line)).any { y -> bitmap.getPixel(x, y) ushr 24 > 60 }
            }
            assertTrue("行 $line に文字が描かれている", inked.isNotEmpty())
            inked.first() to inked.last()
        }
    }

    // MARK: - Helper: 行の形の判定

    /** title の幅が、分ける幅の [share] である。 */
    private fun assertTitleShare(row: Row, share: Double) {
        assertEquals((availableWidth(row) * share).roundToInt().toDouble(), contentWidth(row.title).toDouble(), 1.0)
        assertEquals("残りは行内の値が使う", row.main.width, row.main.getChildAt(if (row.hasValue) 1 else 2).right)
    }

    private fun assertVerticallyCentered(view: View, row: Row, what: String = "") {
        if (view.visibility != View.VISIBLE) return
        assertEquals("$what 行の縦の中央にある", row.root.height / 2f, centerY(view), 1f)
    }

    /** 行の高さが、最低の高さか、内容に上下の余白を足した高さのどちらか高い方である。 */
    private fun assertHeightFitsContent(row: Row, what: String = "") {
        val texts = listOfNotNull(row.title, row.value.takeIf { row.hasValue })
        val description = row.description.takeIf { it.visibility == View.VISIBLE }
        val content = texts.maxOf { expectedLayout(it).height } + (description?.let { expectedLayout(it).height } ?: 0)
        val margins = (CELL_ROW_VERTICAL_MARGIN_DP * density).toInt() * 2
        assertEquals("$what 行の高さ", maxOf(minRowHeight, content + margins).toFloat(), row.root.height.toFloat(), 1f)
    }

    private companion object {
        const val DEFAULT_WIDTH = 360
        const val LONG_TITLE = "毎日決まった時刻に学習のお知らせを受け取って、まだ終えていない復習を思い出せるようにする"
        const val LONG_VALUE = "自宅の無線ネットワーク home-network-5G-extended を使って同期する"

        /** 右から左へ書く文字 (ヘブライ文字) の長い値。 */
        const val RTL_VALUE = "הסנכרון מתבצע רק ברשת האלחוטית הביתית"
    }
}
