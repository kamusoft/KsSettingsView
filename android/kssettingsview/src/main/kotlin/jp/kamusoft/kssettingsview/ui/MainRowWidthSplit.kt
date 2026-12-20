package jp.kamusoft.kssettingsview.ui

/**
 * 主行の幅の分け方の計算結果。`Theme.cellTitleWrapRatio` を指定した行だけが使う。
 *
 * 以下で「分ける幅」は主行の幅から title と行内の値の間の余白を引いた幅、「自然な幅」は
 * 折り返さずに描いたときの幅を指す（core/ADR-0039）。View に依存しない計算として持ち、
 * iOS の同名の計算と同じ入力・期待値の表でテストする。
 */
internal sealed interface MainRowWidthSplit {

    /** 分ける必要がない。比率を指定しないときと同じ配分で描く。 */
    data object Natural : MainRowWidthSplit

    /**
     * title を [width] にし、残りを行内の値が使う。
     *
     * @property width title の文字に割り当てる幅（行内の値との間の余白を含まない）
     */
    data class TitleWidth(val width: Float) : MainRowWidthSplit

    companion object {

        /**
         * title と `valueText` の分け方を求める。
         *
         * 1 行に並ぶなら分けない。並ばないなら比率で分け、片方の自然な幅が取り分より小さいときは、
         * 余った幅をもう片方へ渡す。
         *
         * @param available 分ける幅
         * @param titleNaturalWidth title の自然な幅
         * @param valueNaturalWidth `valueText` の自然な幅
         * @param ratio title の取り分の比率（正規化済み）
         */
        fun betweenTitleAndValue(
            available: Float,
            titleNaturalWidth: Float,
            valueNaturalWidth: Float,
            ratio: Float,
        ): MainRowWidthSplit {
            val dividable = available.coerceAtLeast(0f)
            val titleShare = dividable * ratio
            return when {
                titleNaturalWidth + valueNaturalWidth <= dividable -> Natural
                titleNaturalWidth <= titleShare -> TitleWidth(titleNaturalWidth)
                valueNaturalWidth <= dividable - titleShare -> TitleWidth(dividable - valueNaturalWidth)
                else -> TitleWidth(titleShare)
            }
        }

        /**
         * title と入力欄の分け方を求める。
         *
         * 比率は title の幅の上限として使い、title が上限に収まるなら分けない。入力欄の中身の幅は
         * 分け方に影響しない。
         *
         * @param available 分ける幅
         * @param titleNaturalWidth title の自然な幅
         * @param ratio title の幅の上限の比率（正規化済み）
         */
        fun betweenTitleAndField(
            available: Float,
            titleNaturalWidth: Float,
            ratio: Float,
        ): MainRowWidthSplit {
            val titleLimit = available.coerceAtLeast(0f) * ratio
            return if (titleNaturalWidth <= titleLimit) Natural else TitleWidth(titleLimit)
        }
    }
}
