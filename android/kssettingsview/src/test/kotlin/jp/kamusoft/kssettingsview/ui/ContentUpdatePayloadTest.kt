package jp.kamusoft.kssettingsview.ui

import android.widget.FrameLayout
import androidx.recyclerview.widget.SimpleItemAnimator
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * Cell の内容更新が **同一 ViewHolder への再 bind** として届くことを検証する。
 *
 * payload なしの `notifyItemChanged` では `SimpleItemAnimator.canReuseUpdatedViewHolder` が
 * false を返し、RecyclerView が更新行の ViewHolder を新規生成して旧行とクロスフェードする。
 * EntryCell では EditText ごと差し替わって IME 接続が切れるため、
 * 「payload が付いていること」と「change アニメーションが無効であること」の双方が必要になる。
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class ContentUpdatePayloadTest {

    private val ctx: android.content.Context
        get() = ApplicationProvider.getApplicationContext()

    private fun rowOf(text: String) = CellListItem.CellRow(
        sectionId = "s1",
        cell = EntryCell(id = "c1", title = "名前", text = text),
    )

    /** コミット済みの平坦リストを、失敗メッセージ用に行種別と内容へ要約する。 */
    private fun committedSummary(adapter: KsSettingsListAdapter): List<String> =
        adapter.currentList.map { item ->
            when (item) {
                is CellListItem.SectionHeader -> "header"
                is CellListItem.SectionFooter -> "footer"
                is CellListItem.CellRow -> "cell(text=${(item.cell as? EntryCell)?.text})"
            }
        }

    @Test
    fun `submitContentUpdate は payload 付きで notifyItemChanged を発行する`() {
        val adapter = KsSettingsListAdapter()
        adapter.submitList(listOf(rowOf("")))
        idle()

        val observer = ChangeRecordingObserver()
        adapter.registerAdapterDataObserver(observer)

        adapter.submitContentUpdate(listOf(rowOf("あ")), "c1")
        awaitDifferCommit({ committedSummary(adapter) }) { observer.changedPositions.isNotEmpty() }

        assertEquals(listOf(0), observer.changedPositions)
        // payload が非空であることが canReuseUpdatedViewHolder = true の条件。
        assertEquals(listOf<Any?>(KsSettingsView.PAYLOAD_CONTENT), observer.payloads)
    }

    @Test
    fun `複数 Cell の同時内容更新でも全てに payload が付く`() {
        val adapter = KsSettingsListAdapter()
        val initial = listOf(
            CellListItem.CellRow(sectionId = "s1", cell = EntryCell(id = "c1", title = "姓", text = "")),
            CellListItem.CellRow(sectionId = "s1", cell = EntryCell(id = "c2", title = "名", text = "")),
        )
        adapter.submitList(initial)
        idle()

        val observer = ChangeRecordingObserver()
        adapter.registerAdapterDataObserver(observer)

        val updated = listOf(
            CellListItem.CellRow(sectionId = "s1", cell = EntryCell(id = "c1", title = "姓", text = "山")),
            CellListItem.CellRow(sectionId = "s1", cell = EntryCell(id = "c2", title = "名", text = "太")),
        )
        adapter.submitContentUpdate(updated, listOf("c1", "c2"))
        awaitDifferCommit({ committedSummary(adapter) }) { observer.changedPositions.size >= 2 }

        assertEquals(listOf(0, 1), observer.changedPositions)
        assertEquals(
            listOf<Any?>(KsSettingsView.PAYLOAD_CONTENT, KsSettingsView.PAYLOAD_CONTENT),
            observer.payloads,
        )
    }

    // MARK: - commit より前に続けて提出したとき

    /*
     * 差分計算の結果はメインスレッドへ post されて届くため、間に idle() を挟まずに続けて提出すると、
     * 先の提出の結果は必ず捨てられて最後の提出だけが commit される。
     */

    private fun rowsOf(vararg cells: Pair<String, String>): List<CellListItem> =
        cells.map { (id, text) ->
            CellListItem.CellRow(sectionId = "s1", cell = EntryCell(id = id, title = id, text = text))
        }

    /** [initial] を表示済みにした Adapter と、それ以降の通知を記録する Observer を作る。 */
    private fun adapterShowing(
        initial: List<CellListItem>,
    ): Pair<KsSettingsListAdapter, ChangeRecordingObserver> {
        val adapter = KsSettingsListAdapter()
        adapter.submitList(initial)
        idle()
        val observer = ChangeRecordingObserver()
        adapter.registerAdapterDataObserver(observer)
        return adapter to observer
    }

    private fun awaitLatestCommit(adapter: KsSettingsListAdapter) {
        awaitDifferCommit({ committedSummary(adapter) }) { adapter.hasCommittedLatestSubmission }
    }

    private fun changed(position: Int) = "changed($position,1,payload=${KsSettingsView.PAYLOAD_CONTENT})"

    @Test
    fun `続けて提出した内容更新は先の対象にも通知する`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to "", "c3" to ""))

        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to "", "c3" to ""), "c1")
        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to "", "c3" to "川"), "c3")
        awaitLatestCommit(adapter)

        assertEquals(listOf(changed(0), changed(2)), observer.notifications)
    }

    @Test
    fun `内容更新の直後に構造だけを提出しても先の対象へ通知する`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to ""))

        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to ""), "c1")
        adapter.submitList(rowsOf("c0" to "", "c1" to "山", "c2" to ""))
        awaitLatestCommit(adapter)

        // 通知の位置は、挿入を反映した後の並びで決まる。
        assertEquals(listOf("inserted(0,1)", changed(1)), observer.notifications)
    }

    @Test
    fun `full 更新の直後に別の Cell を内容更新しても full 更新の対象へ通知する`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to ""))

        adapter.submitFullUpdate(rowsOf("c1" to "山", "c2" to ""), listOf("c1"))
        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to "川"), "c2")
        awaitLatestCommit(adapter)

        assertEquals(listOf(changed(0), changed(1)), observer.notifications)
    }

    @Test
    fun `通知を済ませた対象は次の提出へ持ち越さない`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to ""))
        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to ""), "c1")
        awaitLatestCommit(adapter)
        observer.notifications.clear()

        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to "川"), "c2")
        awaitLatestCommit(adapter)

        assertEquals(listOf(changed(1)), observer.notifications)
    }

    @Test
    fun `内容更新の直後に消えた Cell へは通知せず後で同じ id が現れても持ち越さない`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to ""))

        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to ""), "c1")
        adapter.submitList(rowsOf("c2" to ""))
        awaitLatestCommit(adapter)
        adapter.submitList(rowsOf("c1" to "海", "c2" to ""))
        awaitLatestCommit(adapter)

        assertEquals(listOf("removed(0,1)", "inserted(0,1)"), observer.notifications)
    }

    @Test
    fun `挿入の直後に内容を更新した Cell へは内容通知を重ねない`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to ""))

        adapter.submitList(rowsOf("c1" to "", "c2" to ""))
        adapter.submitContentUpdate(rowsOf("c1" to "", "c2" to "川"), "c2")
        awaitLatestCommit(adapter)

        // 新しい行は挿入の通知で最新の内容が bind される。
        assertEquals(listOf("inserted(1,1)"), observer.notifications)
    }

    @Test
    fun `内容通知は commit を待つ処理の再開より前に済む`() {
        val (adapter, observer) = adapterShowing(rowsOf("c1" to "", "c2" to ""))
        val notificationsAtResume = mutableListOf<List<String>>()
        adapter.onListCommitted = { notificationsAtResume += observer.notifications.toList() }

        adapter.submitContentUpdate(rowsOf("c1" to "山", "c2" to ""), "c1")
        adapter.submitList(rowsOf("c1" to "山"))
        awaitLatestCommit(adapter)

        assertEquals(listOf(listOf("removed(1,1)", changed(0))), notificationsAtResume)
    }

    @Test
    fun `payload 付き再 bind でも Cell の内容が反映される`() {
        val adapter = KsSettingsListAdapter()
        adapter.submitList(listOf(rowOf("")))
        idle()

        val holder = EntryCellViewHolder.create(FrameLayout(ctx))
        adapter.onBindViewHolder(holder, 0)
        assertEquals("", holder.editText.text?.toString())

        adapter.submitContentUpdate(listOf(rowOf("あ")), "c1")
        awaitDifferCommit({ committedSummary(adapter) }) {
            val row = adapter.currentList.firstOrNull() as? CellListItem.CellRow
            (row?.cell as? EntryCell)?.text == "あ"
        }

        // 内容 payload は 3 引数版 onBindViewHolder から 2 引数版へ委譲され、
        // フル bind となる（内容は完全に反映される）。
        adapter.onBindViewHolder(holder, 0, listOf(KsSettingsView.PAYLOAD_CONTENT))
        assertEquals("あ", holder.editText.text?.toString())
    }

    @Test
    fun `KsSettingsView の RecyclerView は change アニメーションを無効化している`() {
        val view = KsSettingsView(ctx)
        val animator = view.internalRecyclerView().itemAnimator
        assertNotNull(animator)
        assertFalse((animator as SimpleItemAnimator).supportsChangeAnimations)
    }
}
