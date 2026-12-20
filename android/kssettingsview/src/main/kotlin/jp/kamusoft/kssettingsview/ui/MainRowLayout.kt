package jp.kamusoft.kssettingsview.ui

import android.content.Context
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.roundToInt

/**
 * 本体行（主行）の水平 LinearLayout。title の折り返しの比率（[titleWrapRatio]）が指定されている
 * ときだけ、測る時点の幅から title と行内の値の幅を決める（core/ADR-0039）。
 *
 * 比率が未指定のときは `LinearLayout` の測り方をそのまま使い、weight による配分
 * （android/ADR-0002 / core/ADR-0026）から何も変えない。
 *
 * 幅の分け方は主行の幅が決まらないと求まらず、主行の幅は icon とアクセサリの幅で変わる。bind の
 * 時点ではどちらも決まっていないため、計算は [onMeasure] で行う。行の幅だけが変わったときも、
 * 再 bind なしで測り直しのたびに合い直す。
 *
 * 計算した title の幅は測る間だけ `LayoutParams` へ書き、測り終えたら元へ戻す。`LayoutParams` には
 * 常に [applyTitleWidthMode] が選んだ配分だけが残るので、再利用や再 bind へ前の幅が漏れない。
 */
internal class MainRowLayout(context: Context) : LinearLayout(context) {

    private lateinit var titleView: TextView
    private lateinit var valueTextView: TextView

    /**
     * 正規化済みの title の折り返しの比率（[EffectiveStyle.titleWrapRatio]）。`null` は未指定。
     *
     * title と `valueText` を折り返す設定にするのは呼び出し側（[applyTitleWrapping]）が受け持つ。
     */
    var titleWrapRatio: Float? = null
        set(value) {
            if (field == value) return
            field = value
            // 未指定の測り方は揃え方に触れないため、折り返した行の揃え方をここで既定へ戻す。
            if (value == null) centerChildrenVertically(false)
            requestLayout()
        }

    /** 主行の title と `valueText` を、この順で子に加える。 */
    fun addTexts(titleView: TextView, valueTextView: TextView) {
        this.titleView = titleView
        this.valueTextView = valueTextView
        addView(titleView)
        addView(valueTextView)
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val ratio = titleWrapRatio
        if (ratio == null) {
            super.onMeasure(widthMeasureSpec, heightMeasureSpec)
            return
        }

        // 同じ文字を自然な幅と分けた幅の 2 通りで測る。View の測定結果のキャッシュが効くと寸法だけが
        // 返り、文字の組み（lineCount）が前に測った幅のまま残るため、毎回測り直させる。
        titleView.forceLayout()
        valueTextView.forceLayout()

        val titleParams = titleView.layoutParams as LayoutParams
        val assignedWidth = titleParams.width
        titleWidthFor(widthMeasureSpec, ratio)?.let { titleParams.width = it }
        try {
            // ベースラインの位置は揃え方が既定の子についてだけ測る間に集計されるため、いったん既定へ
            // 戻してから測り、行数が決まった後で中央揃えにするかを選ぶ。揃え方は高さには影響しない。
            centerChildrenVertically(false)
            super.onMeasure(widthMeasureSpec, heightMeasureSpec)
            if (hasMultilineText()) centerChildrenVertically(true)
        } finally {
            titleParams.width = assignedWidth
        }
    }

    /**
     * title の View に割り当てる幅（px）。分ける必要がない行では `null` を返し、`LayoutParams` の配分に
     * 任せる。
     */
    private fun titleWidthFor(widthMeasureSpec: Int, ratio: Float): Int? {
        if (MeasureSpec.getMode(widthMeasureSpec) == MeasureSpec.UNSPECIFIED) return null
        val trailing = inlineTrailing() ?: return null

        val rowWidth = MeasureSpec.getSize(widthMeasureSpec)
        // title と行内の値の間の余白は title の padding が持つ。
        val clearance = titleView.compoundPaddingLeft + titleView.compoundPaddingRight
        val available = (rowWidth - clearance).toFloat()
        val titleNaturalWidth = (naturalWidthOf(titleView) - clearance).toFloat()
        val split = if (trailing === valueTextView) {
            MainRowWidthSplit.betweenTitleAndValue(
                available = available,
                titleNaturalWidth = titleNaturalWidth,
                valueNaturalWidth = naturalWidthOf(valueTextView).toFloat(),
                ratio = ratio,
            )
        } else {
            MainRowWidthSplit.betweenTitleAndField(
                available = available,
                titleNaturalWidth = titleNaturalWidth,
                ratio = ratio,
            )
        }
        return when (split) {
            MainRowWidthSplit.Natural -> null
            is MainRowWidthSplit.TitleWidth -> (split.width.roundToInt() + clearance).coerceAtMost(rowWidth)
        }
    }

    /** 表示中の行内の値（`valueText` か入力欄）。値のない行では `null`。 */
    private fun inlineTrailing(): View? =
        (0 until childCount).map(::getChildAt).firstOrNull { it !== titleView && it.visibility != GONE }

    /**
     * 折り返さずに描いたときの [view] の幅（px、padding 込み）。
     *
     * 文字列の幅を別に計算せず View 自身に測らせる。コンテンツ幅の配分（`wrap_content`）と同じ値に
     * なるので、1 行に並ぶと判定した行が丸めの差で折り返すことがない。
     */
    private fun naturalWidthOf(view: TextView): Int {
        val unspecified = MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED)
        view.measure(unspecified, unspecified)
        return view.measuredWidth
    }

    /** 測り終えた title か `valueText` が複数行か。入力欄の行数は揃え方に影響しない。 */
    private fun hasMultilineText(): Boolean =
        titleView.lineCount > 1 || (valueTextView.visibility != GONE && valueTextView.lineCount > 1)

    /** 子の縦の揃え方を切り替える。`true` は互いの縦の中央、`false` は既定のベースライン。 */
    private fun centerChildrenVertically(centered: Boolean) {
        val gravity = if (centered) Gravity.CENTER_VERTICAL else UNSPECIFIED_CHILD_GRAVITY
        for (index in 0 until childCount) {
            (getChildAt(index).layoutParams as LayoutParams).gravity = gravity
        }
    }

    private companion object {
        /** `LinearLayout.LayoutParams.gravity` の未指定。ベースライン揃えはこの値の子に効く。 */
        const val UNSPECIFIED_CHILD_GRAVITY = -1
    }
}
