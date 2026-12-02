package jp.kamusoft.kssettingsview.ui

import android.graphics.Paint
import android.graphics.Typeface
import android.text.InputType
import android.util.TypedValue
import android.view.ContextThemeWrapper
import android.widget.FrameLayout
import android.widget.TextView
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontSynthesis
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import androidx.recyclerview.widget.RecyclerView
import androidx.test.core.app.ApplicationProvider
import com.google.android.material.R as MaterialR
import jp.kamusoft.kssettingsview.core.RootAccessory
import jp.kamusoft.kssettingsview.core.SectionAccessory
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * Compose `TextStyle` の書体・太さ・斜体が、行の文字を描く Android `Typeface` へ写ることを検証する。
 *
 * `@GraphicsMode(NATIVE)`: 書体の違いは字幅と `Typeface` の太さ・斜体で観測するため、実際の
 * フォントを読み込む native graphics を使う。
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class TextStyleTypefaceTest {

    private val ctx: android.content.Context
        get() = ContextThemeWrapper(
            ApplicationProvider.getApplicationContext(),
            MaterialR.style.Theme_Material3_Light_NoActionBar,
        )

    private fun widthOf(typeface: Typeface, text: String): Float =
        Paint().apply {
            this.typeface = typeface
            textSize = 100f
        }.measureText(text)

    /** 等幅の書体か（細い字と太い字の幅が等しいか）。 */
    private fun isMonospace(typeface: Typeface): Boolean =
        widthOf(typeface, "iiii") == widthOf(typeface, "WWWW")

    /** [typeface] が、太さと斜体を揃えた serif の書体と同じ字幅で、既定の書体とは異なる字幅か。 */
    private fun assertSameFamilyAsSerif(typeface: Typeface) {
        val sample = "Settings"
        val weight = typeface.weight
        val italic = typeface.isItalic
        assertEquals(
            widthOf(Typeface.create(Typeface.SERIF, weight, italic), sample),
            widthOf(typeface, sample),
        )
        assertNotEquals(
            widthOf(Typeface.create(Typeface.DEFAULT, weight, italic), sample),
            widthOf(typeface, sample),
        )
    }

    // MARK: - 汎用の書体

    @Test
    fun `Monospace は等幅の書体になる`() {
        assertFalse("既定の書体は等幅でない", isMonospace(TextStyle().toTypeface()))
        assertTrue(isMonospace(TextStyle(fontFamily = FontFamily.Monospace).toTypeface()))
    }

    @Test
    fun `Serif と Cursive は既定と異なるそれぞれの書体になる`() {
        val sample = "Settings"
        val widths = listOf(
            TextStyle(),
            TextStyle(fontFamily = FontFamily.Serif),
            TextStyle(fontFamily = FontFamily.Cursive),
        ).map { widthOf(it.toTypeface(), sample) }
        assertEquals("3 つの書体の字幅が互いに異なる", 3, widths.toSet().size)
        assertEquals(widthOf(Typeface.SERIF, sample), widths[1])
        assertEquals(widthOf(Typeface.create("cursive", Typeface.NORMAL), sample), widths[2])
    }

    @Test
    fun `SansSerif は sans-serif の書体になる`() {
        val typeface = TextStyle(fontFamily = FontFamily.SansSerif).toTypeface()
        assertEquals(widthOf(Typeface.SANS_SERIF, "Settings"), widthOf(typeface, "Settings"))
        assertNotEquals(widthOf(Typeface.SERIF, "Settings"), widthOf(typeface, "Settings"))
    }

    @Test
    fun `汎用の書体に太さと斜体が重なる`() {
        val typeface = TextStyle(
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Bold,
            fontStyle = FontStyle.Italic,
        ).toTypeface()
        assertTrue(isMonospace(typeface))
        assertEquals(700, typeface.weight)
        assertTrue(typeface.isItalic)
    }

    // MARK: - 書体の未指定

    @Test
    fun `書体も太さも斜体も未指定なら既定の書体の標準の太さになる`() {
        assertEquals(Typeface.create(Typeface.DEFAULT, 400, false), TextStyle().toTypeface())
        assertEquals(
            Typeface.create(Typeface.DEFAULT, 400, false),
            TextStyle(fontFamily = FontFamily.Default).toTypeface(),
        )
    }

    @Test
    fun `書体が未指定でも太さと斜体は写る`() {
        val typeface = TextStyle(
            fontWeight = FontWeight.Medium,
            fontStyle = FontStyle.Italic,
        ).toTypeface()
        assertEquals(Typeface.create(Typeface.DEFAULT, 500, true), typeface)
    }

    @Test
    fun `fontSynthesis は結果に影響しない`() {
        val style = TextStyle(
            fontFamily = FontFamily(Typeface.MONOSPACE),
            fontWeight = FontWeight.Bold,
            fontStyle = FontStyle.Italic,
        )
        assertEquals(
            style.toTypeface(),
            style.copy(fontSynthesis = FontSynthesis.None).toTypeface(),
        )
    }

    // MARK: - Typeface から作った FontFamily

    @Test
    fun `Typeface から作った FontFamily は元の Typeface のまま使われる`() {
        val source = Typeface.create(Typeface.SERIF, 700, true)
        assertSame(source, TextStyle(fontFamily = FontFamily(source)).toTypeface())
    }

    @Test
    fun `Typeface から作った FontFamily に太さだけ指定すると元の斜体が残る`() {
        val source = Typeface.create(Typeface.SERIF, 400, true)
        val typeface = TextStyle(
            fontFamily = FontFamily(source),
            fontWeight = FontWeight.Bold,
        ).toTypeface()
        assertSameFamilyAsSerif(typeface)
        assertEquals(700, typeface.weight)
        assertTrue(typeface.isItalic)
    }

    @Test
    fun `Typeface から作った FontFamily に斜体だけ指定すると元の太さが残る`() {
        val source = Typeface.create(Typeface.SERIF, 700, false)
        val typeface = TextStyle(
            fontFamily = FontFamily(source),
            fontStyle = FontStyle.Italic,
        ).toTypeface()
        assertSameFamilyAsSerif(typeface)
        assertEquals(700, typeface.weight)
        assertTrue(typeface.isItalic)
    }

    @Test
    fun `標準の太さと立体を明示すると元の Typeface の太さと斜体を上書きする`() {
        val source = Typeface.create(Typeface.MONOSPACE, 700, true)
        val typeface = TextStyle(
            fontFamily = FontFamily(source),
            fontWeight = FontWeight.Normal,
            fontStyle = FontStyle.Normal,
        ).toTypeface()
        assertEquals(400, typeface.weight)
        assertFalse(typeface.isItalic)
        assertTrue(isMonospace(typeface))
    }

    // MARK: - 写せない書体

    @Test
    fun `Font から作った FontFamily は既定の書体になり太さと斜体は写る`() {
        val typeface = TextStyle(
            fontFamily = FontFamily(Font(resId = 1)),
            fontWeight = FontWeight.Bold,
            fontStyle = FontStyle.Italic,
        ).toTypeface()
        assertEquals(Typeface.create(Typeface.DEFAULT, 700, true), typeface)
    }

    @Test
    fun `Compose の Typeface を独自に実装した FontFamily は既定の書体になり太さは写る`() {
        val custom = object : androidx.compose.ui.text.font.Typeface {
            override val fontFamily: FontFamily? = null
        }
        val typeface = TextStyle(
            fontFamily = FontFamily(custom),
            fontWeight = FontWeight.Bold,
        ).toTypeface()
        assertEquals(Typeface.create(Typeface.DEFAULT, 700, false), typeface)
    }

    // MARK: - 行への反映

    @Test
    fun `CellStyle の各フォントの書体が行の TextView に反映される`() {
        val mono = TextStyle(fontFamily = FontFamily.Monospace)
        val holder = LabelCellViewHolder.create(FrameLayout(ctx))
        holder.bind(
            LabelCell(
                title = "title",
                description = "description",
                hintText = "hint",
                valueText = "value",
                style = CellStyle(
                    titleFont = mono,
                    descriptionFont = mono,
                    valueTextFont = mono,
                    hintTextFont = mono,
                ),
            ),
            Theme(),
        )
        with(holder.views) {
            listOf(titleView, descriptionView, valueTextView, hintTextView).forEach {
                assertTrue("「${it.text}」が等幅でない", isMonospace(it.typeface))
            }
        }
    }

    @Test
    fun `Theme の headerFont と footerFont の書体が TextView に反映される`() {
        val theme = Theme(
            headerFont = TextStyle(fontFamily = FontFamily.Monospace, fontSize = 18.sp),
            footerFont = TextStyle(fontFamily = FontFamily.Monospace),
        )
        listOf(true, false).forEach { isHeader ->
            val section = SectionTextAccessoryViewHolder.create(RecyclerView(ctx))
            section.bind(SectionAccessory.Text("text"), theme, isHeader = isHeader)
            val root = RootTextAccessoryViewHolder.create(RecyclerView(ctx))
            root.bind(RootAccessory.Text("text"), theme, isHeader = isHeader)
            listOf("Section" to section, "Root" to root).forEach { (label, holder) ->
                assertTrue(
                    "$label (isHeader=$isHeader) が等幅でない",
                    isMonospace((holder.itemView as TextView).typeface),
                )
            }
        }
    }

    // MARK: - EntryCell の入力欄

    /** sp 指定の大きさを、`TextView.textSize` が返す px へ換算する。 */
    private fun spToPx(sp: Float): Float =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, ctx.resources.displayMetrics)

    @Test
    fun `EntryCell の入力欄は書体も大きさも未指定なら題名と同じ書体と 17sp で描かれる`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        holder.bind(EntryCell(title = "メモ", text = "入力済み", placeholder = "入力例"), Theme())

        assertSame(holder.views.titleView.typeface, holder.editText.typeface)
        assertEquals(spToPx(17f), holder.editText.textSize, 0.01f)
    }

    @Test
    fun `EntryCell の入力欄は CellStyle の valueTextFont の書体と大きさで描かれる`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        holder.bind(
            EntryCell(
                title = "メモ",
                text = "入力済み",
                placeholder = "入力例",
                style = CellStyle(valueTextFont = TextStyle(fontFamily = FontFamily.Monospace, fontSize = 22.sp)),
            ),
            Theme(),
        )

        assertTrue("入力欄が等幅でない", isMonospace(holder.editText.typeface))
        assertEquals(spToPx(22f), holder.editText.textSize, 0.01f)
        // 題名には valueText の指定が漏れない。
        assertFalse("題名が等幅になっている", isMonospace(holder.views.titleView.typeface))
    }

    @Test
    fun `EntryCell の入力欄は Theme の cellValueTextFont の書体と大きさで描かれる`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        holder.bind(
            EntryCell(title = "メモ", text = "入力済み"),
            Theme(cellValueTextFont = TextStyle(fontFamily = FontFamily.Monospace, fontSize = 20.sp)),
        )

        assertTrue("入力欄が等幅でない", isMonospace(holder.editText.typeface))
        assertEquals(spToPx(20f), holder.editText.textSize, 0.01f)
    }

    @Test
    fun `EntryCell の入力欄は valueText の指定が無ければ Theme の cellTitleFont に従う`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        holder.bind(
            EntryCell(title = "メモ", text = "入力済み"),
            Theme(cellTitleFont = TextStyle(fontFamily = FontFamily.Serif, fontSize = 19.sp)),
        )

        assertSameFamilyAsSerif(holder.editText.typeface)
        assertEquals(spToPx(19f), holder.editText.textSize, 0.01f)
    }

    @Test
    fun `EntryCell の入力欄は再利用しても前の行の書体と大きさが残らない`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        val styled = EntryCell(
            id = "styled",
            title = "指定あり",
            text = "入力済み",
            style = CellStyle(valueTextFont = TextStyle(fontFamily = FontFamily.Monospace, fontSize = 22.sp)),
        )
        val plain = EntryCell(id = "plain", title = "指定なし", text = "入力済み")

        holder.bind(styled, Theme())
        assertTrue("前提: 指定した行の入力欄が等幅", isMonospace(holder.editText.typeface))

        holder.reset()
        holder.bind(plain, Theme())
        assertFalse("指定の無い行に前の行の書体が残っている", isMonospace(holder.editText.typeface))
        assertSame(holder.views.titleView.typeface, holder.editText.typeface)
        assertEquals(spToPx(17f), holder.editText.textSize, 0.01f)

        holder.reset()
        holder.bind(styled, Theme())
        assertTrue("指定した行へ戻しても等幅にならない", isMonospace(holder.editText.typeface))
        assertEquals(spToPx(22f), holder.editText.textSize, 0.01f)
    }

    @Test
    fun `EntryCell の伏せ字の行は書体が等幅のまま大きさだけ valueText に従う`() {
        val serif22 = CellStyle(valueTextFont = TextStyle(fontFamily = FontFamily.Serif, fontSize = 22.sp))
        val cases = listOf(
            "isPassword" to EntryCell(title = "パスワード", text = "secret", isPassword = true, style = serif22),
            "数字のパスワードの keyboardType" to EntryCell(
                title = "暗証番号",
                text = "1234",
                keyboardType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD,
                style = serif22,
            ),
        )
        cases.forEach { (label, cell) ->
            val holder = EntryCellViewHolder.create(FrameLayout(ctx))
            holder.bind(cell, Theme())
            assertTrue("$label: 伏せ字の行の入力欄が等幅でない", isMonospace(holder.editText.typeface))
            assertEquals("$label: 大きさが valueText に従わない", spToPx(22f), holder.editText.textSize, 0.01f)
        }
    }

    @Test
    fun `EntryCell の入力欄は伏せ字の行と伏せ字でない行を使い回しても前の行の書体が残らない`() {
        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        val password = EntryCell(id = "password", title = "パスワード", text = "secret", isPassword = true)
        val plain = EntryCell(id = "plain", title = "名前", text = "入力済み")

        holder.bind(password, Theme())
        assertTrue("前提: 伏せ字の行の入力欄が等幅", isMonospace(holder.editText.typeface))

        holder.reset()
        holder.bind(plain, Theme())
        assertFalse("伏せ字でない行に等幅の書体が残っている", isMonospace(holder.editText.typeface))
        assertSame(holder.views.titleView.typeface, holder.editText.typeface)

        holder.reset()
        holder.bind(password, Theme())
        assertTrue("伏せ字の行へ戻しても等幅にならない", isMonospace(holder.editText.typeface))
        assertEquals(spToPx(17f), holder.editText.textSize, 0.01f)
    }

    // MARK: - 太字化

    @Test
    fun `toBold は書体と斜体を保って太字にする`() {
        val bold = Typeface.create(Typeface.MONOSPACE, 400, true).toBold()
        assertTrue(isMonospace(bold))
        assertEquals(Typeface.BOLD_ITALIC, bold.style)
        assertEquals(Typeface.BOLD, Typeface.create(Typeface.DEFAULT, 400, false).toBold().style)
    }
}
