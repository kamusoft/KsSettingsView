package jp.kamusoft.kssettingsview.ui

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Canvas
import android.text.Layout
import android.view.View
import android.widget.TextView
import kotlin.math.floor

/**
 * `valueText` の TextView。[gathersAtEnd] が `true` のとき、行の始まりをそろえたまま、文字のかたまりを
 * trailing 側へ寄せて描く。`Theme.cellTitleWrapRatio` を指定した行だけが使う。
 *
 * 1 行に収まる値は、trailing 側にそろえて描いたときと同じ位置になる。
 *
 * View の幅をかたまりの幅まで縮める方法は使わない。縮めた幅で折り返しが計算し直され、行の分かれ方や
 * 高さが、測ったときと変わりうるため。
 */
// 比率を指定しない行の描画を変えないよう、共通の行のほかの文字と同じ素の TextView を基底にする。
@SuppressLint("AppCompatCustomView")
internal class WrappedValueTextView(context: Context) : TextView(context) {

    var gathersAtEnd: Boolean = false
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    override fun onDraw(canvas: Canvas) {
        val offset = if (gathersAtEnd) offsetToEnd() else 0
        if (offset == 0) {
            super.onDraw(canvas)
            return
        }
        val saved = canvas.save()
        canvas.translate(offset.toFloat(), 0f)
        super.onDraw(canvas)
        canvas.restoreToCount(saved)
    }

    /**
     * 文字のかたまりを trailing 側の端まで動かす量（px）。行末の空白は幅に数えない。
     *
     * 端数は `Gravity.END` で描くときの OS の計算と同じに切り捨て、1 行の値の位置を、折り返しの指定が
     * ない行とそろえる。
     */
    private fun offsetToEnd(): Int {
        val layout = layout ?: return 0
        if (layout.lineCount == 1) {
            // 折り返しの指定がない行の `Gravity.END` は、画面の向きではなく段落の書字方向の終わりの側に付く。
            val space = (layout.width - layout.getLineMax(0).toInt()).coerceAtLeast(0)
            return if (layout.getParagraphDirection(0) == Layout.DIR_RIGHT_TO_LEFT) -space else space
        }
        val lines = 0 until layout.lineCount
        return if (layoutDirection == View.LAYOUT_DIRECTION_RTL) {
            -floor(lines.minOf(layout::getLineLeft)).toInt().coerceAtLeast(0)
        } else {
            (layout.width - lines.maxOf(layout::getLineRight).toInt()).coerceAtLeast(0)
        }
    }
}
