package jp.kamusoft.kssettingsview.ui

import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * title の折り返しの比率を指定した行で、主行の幅を分ける計算を検証する（core/ADR-0039）。
 *
 * 入力と期待値の表は iOS の `MainRowWidthSplitTests` と同じもので、片方だけを変えない。
 */
class MainRowWidthSplitTest {

    /** [titleWidth] の `null` は「分けない」を表す。 */
    private class ValueCase(
        val name: String,
        val available: Float,
        val title: Float,
        val value: Float,
        val ratio: Float,
        val titleWidth: Float?,
    )

    /** [titleWidth] の `null` は「分けない」を表す。 */
    private class FieldCase(
        val name: String,
        val available: Float,
        val title: Float,
        val ratio: Float,
        val titleWidth: Float?,
    )

    @Test
    fun `title と valueText の分け方`() {
        val cases = listOf(
            ValueCase("余裕を持って並ぶ", 300f, 100f, 50f, 0.7f, null),
            ValueCase("ちょうど並ぶ", 300f, 200f, 100f, 0.5f, null),
            ValueCase("並ぶなら title が比率の取り分を超えても分けない", 300f, 200f, 50f, 0.3f, null),
            ValueCase("並ぶなら値が比率の取り分を超えても分けない", 300f, 50f, 200f, 0.7f, null),
            ValueCase("わずかに並ばない", 300f, 200f, 101f, 0.5f, 199f),
            ValueCase("両方が取り分を超える", 300f, 400f, 500f, 0.7f, 210f),
            ValueCase("両方が取り分を超える (title 側が狭い)", 300f, 400f, 500f, 0.3f, 90f),
            ValueCase("値だけが余る", 300f, 400f, 60f, 0.5f, 240f),
            ValueCase("値が取り分にちょうど収まる", 300f, 400f, 150f, 0.5f, 150f),
            ValueCase("title だけが余る", 300f, 60f, 400f, 0.7f, 60f),
            ValueCase("title が取り分にちょうど収まる", 300f, 210f, 400f, 0.7f, 210f),
            ValueCase("値が 1 割より小さい幅になる", 300f, 400f, 10f, 0.9f, 290f),
            ValueCase("title が 1 割より小さい幅になる", 300f, 10f, 400f, 0.1f, 10f),
            ValueCase("比率の下の端", 300f, 400f, 500f, 0.1f, 30f),
            ValueCase("比率の上の端", 300f, 400f, 500f, 0.9f, 270f),
            ValueCase("分ける幅がない", 0f, 400f, 500f, 0.7f, 0f),
            ValueCase("分ける幅が負", -10f, 400f, 500f, 0.7f, 0f),
        )
        for (case in cases) {
            val split = MainRowWidthSplit.betweenTitleAndValue(
                available = case.available,
                titleNaturalWidth = case.title,
                valueNaturalWidth = case.value,
                ratio = case.ratio,
            )
            assertSplit(case.name, case.titleWidth, split)
        }
    }

    @Test
    fun `title と入力欄の分け方`() {
        val cases = listOf(
            FieldCase("title が上限に収まる", 300f, 100f, 0.7f, null),
            FieldCase("title が上限にちょうど収まる", 300f, 150f, 0.5f, null),
            FieldCase("title が上限を超える", 300f, 151f, 0.5f, 150f),
            FieldCase("title が分ける幅を超える", 300f, 900f, 0.7f, 210f),
            FieldCase("比率の下の端", 300f, 900f, 0.1f, 30f),
            FieldCase("比率の上の端", 300f, 900f, 0.9f, 270f),
            FieldCase("分ける幅がない", 0f, 900f, 0.7f, 0f),
            FieldCase("分ける幅が負", -10f, 900f, 0.7f, 0f),
        )
        for (case in cases) {
            val split = MainRowWidthSplit.betweenTitleAndField(
                available = case.available,
                titleNaturalWidth = case.title,
                ratio = case.ratio,
            )
            assertSplit(case.name, case.titleWidth, split)
        }
    }

    private fun assertSplit(name: String, expectedTitleWidth: Float?, actual: MainRowWidthSplit) {
        if (expectedTitleWidth == null || actual !is MainRowWidthSplit.TitleWidth) {
            assertEquals(name, expectedTitleWidth?.let(MainRowWidthSplit::TitleWidth) ?: MainRowWidthSplit.Natural, actual)
        } else {
            assertEquals(name, expectedTitleWidth, actual.width, 0.001f)
        }
    }
}
