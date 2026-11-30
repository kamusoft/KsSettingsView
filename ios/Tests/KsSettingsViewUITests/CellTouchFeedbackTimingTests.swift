// CellTouchFeedbackTimingTests.swift
// KsSettingsViewUITests
//
// 押下色 (Theme.selectedColor) が指を置いた瞬間に出るための条件を検証する。
//
//   - collection view がタッチ遅延を持たず、スライド操作のコントロールの上でだけ
//     スクロールへの横取りを避けること
//   - 押下色の表示中に render しても平常色で上書きされないこと
//   - 立ち上がりの待ちの間にキャンセルされたら押下色が出ないこと
//   - 再利用で押下色の予約・表示状態が持ち越されないこと
//   - タップ後の選択解除が、遷移が始まったかどうかで分かれること
//   - 遷移から戻った画面の選択解除が、待ちの後に取り直した遷移の状態で分かれること
//
// 待ち時間の秒数そのものは検証しない (調整値であり、契約は「遅延がある / 無い」の側にある)。

#if canImport(UIKit)
import XCTest
import UIKit
import KsSettingsViewTestSupport
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class CellTouchFeedbackTimingTests: XCTestCase {
    private static let viewSize = CGSize(width: 375, height: 700)

    private func host(
        cells: [any KsCell],
        theme: Theme = Theme()
    ) -> (KsSettingsViewController, UICollectionView, UIWindow) {
        let root = SettingsRoot(sections: [Section(cells: cells)])
        let controller = KsSettingsViewController(root: root, theme: theme, style: .classic)
        let window = UIWindow(frame: CGRect(origin: .zero, size: Self.viewSize))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        controller.view.frame = CGRect(origin: .zero, size: Self.viewSize)
        controller.view.layoutIfNeeded()
        let collectionView = controller.internalCollectionView
        collectionView.frame = CGRect(origin: .zero, size: Self.viewSize)
        awaitInitialRender(controller)
        return (controller, collectionView, window)
    }

    // MARK: - タッチ遅延

    func test_collectionViewはタッチ遅延を持たない() {
        let (_, collectionView, window) = host(cells: [LabelCell(title: "A")])
        defer { window.isHidden = true }

        XCTAssertTrue(
            collectionView is ImmediateTouchCollectionView,
            "押下を遅延なく Cell へ渡す collection view を使う"
        )
        XCTAssertFalse(
            collectionView.delaysContentTouches,
            "スクロール判定のための押下の遅延を持たない"
        )
    }

    func test_スライド操作のコントロール上ではタッチをキャンセルしない() {
        let collectionView = ImmediateTouchCollectionView(
            frame: CGRect(origin: .zero, size: Self.viewSize),
            collectionViewLayout: UICollectionViewFlowLayout()
        )

        XCTAssertFalse(
            collectionView.touchesShouldCancel(in: UISwitch()),
            "Switch のつまみ操作をスクロールへ横取りしない"
        )
        XCTAssertFalse(
            collectionView.touchesShouldCancel(in: UISlider()),
            "Slider のつまみ操作をスクロールへ横取りしない"
        )

        // SwiftUI 等のラッパー越しでも同じ判定になるよう、superview 連鎖を辿る。
        let switchControl = UISwitch()
        let descendant = UIView()
        switchControl.addSubview(descendant)
        XCTAssertFalse(
            collectionView.touchesShouldCancel(in: descendant),
            "Switch の子孫から始まったタッチもキャンセルしない"
        )

        XCTAssertTrue(
            collectionView.touchesShouldCancel(in: UIView()),
            "通常の view 上から始まったドラッグはスクロールへ渡す"
        )
        XCTAssertTrue(
            collectionView.touchesShouldCancel(in: UIButton()),
            "スライド操作を持たないコントロール上でもスクロールへ渡す"
        )
    }

    // MARK: - render との競合

    func test_押下色の表示中はrenderで平常色に上書きされない() {
        let selectedColor = UIColor.magenta
        let normalColor = UIColor.yellow
        let (_, collectionView, window) = host(
            cells: [LabelCell(style: CellStyle(backgroundColor: normalColor), title: "A")],
            theme: Theme(selectedColor: selectedColor)
        )
        defer { window.isHidden = true }
        guard let cell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0))
            as? UICollectionViewListCell else {
            return XCTFail("先頭 Cell を取得できない")
        }

        cell.isHighlighted = true
        awaitCondition(
            "押下中の背景が選択色になる",
            in: collectionView,
            actual: { "背景色 \(String(describing: cell.backgroundConfiguration?.backgroundColor))" },
            until: { cell.backgroundConfiguration?.backgroundColor?.isEqual(selectedColor) ?? false }
        )

        // タップで値が変わる Cell はタップ直後に再構成される。そこで平常色を入れると押下色が消える。
        KsCellViewSupport.applyRenderedBackgroundColor(cell)
        XCTAssertEqual(
            cell.backgroundConfiguration?.backgroundColor?.isEqual(selectedColor),
            true,
            "押下色の表示中は render が平常色で上書きしない"
        )

        cell.isHighlighted = false
        awaitCondition(
            "解除後の背景が平常時の実効背景色へ戻る",
            in: collectionView,
            actual: { "背景色 \(String(describing: cell.backgroundConfiguration?.backgroundColor))" },
            until: { cell.backgroundConfiguration?.backgroundColor?.isEqual(normalColor) ?? false }
        )

        KsCellViewSupport.applyRenderedBackgroundColor(cell)
        XCTAssertEqual(
            cell.backgroundConfiguration?.backgroundColor?.isEqual(normalColor),
            true,
            "押下していない Cell の render は平常時の実効背景色を入れる"
        )
    }

    func test_立ち上がりの待ちの間にキャンセルされたら押下色は出ない() {
        let selectedColor = UIColor.magenta
        let normalColor = UIColor.yellow
        let (_, collectionView, window) = host(
            cells: [LabelCell(style: CellStyle(backgroundColor: normalColor), title: "A")],
            theme: Theme(selectedColor: selectedColor)
        )
        defer { window.isHidden = true }
        guard let cell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0))
            as? UICollectionViewListCell else {
            return XCTFail("先頭 Cell を取得できない")
        }

        // 指を置いた直後にスクロールが始まった場合に相当する。押下状態の変化は構成更新まで
        // 遅延するため、押下が Cell へ届いてから (= 塗り始めが予約されてから) 指を滑らせる。
        cell.isHighlighted = true
        cell.layoutIfNeeded()
        XCTAssertNotNil(
            KsCellViewSupport.state(cell).pendingSelectedColorTask,
            "押下が届いた時点で塗り始めが予約される"
        )
        cell.isHighlighted = false

        // 押下色が出ないことの確認なので、待つべき正の完了条件が存在しない。
        waitForNegativeVerification(in: collectionView)
        XCTAssertEqual(
            cell.backgroundConfiguration?.backgroundColor?.isEqual(normalColor),
            true,
            "立ち上がりの待ちの間にキャンセルされたら塗り始めを捨てる"
        )
        XCTAssertFalse(
            KsCellViewSupport.state(cell).isShowingSelectedColor,
            "押下色を表示中の扱いにしない"
        )
    }

    func test_再利用で押下色の予約と表示状態がリセットされる() {
        let selectedColor = UIColor.magenta
        let normalColor = UIColor.yellow
        let (_, collectionView, window) = host(
            cells: [LabelCell(style: CellStyle(backgroundColor: normalColor), title: "A")],
            theme: Theme(selectedColor: selectedColor)
        )
        defer { window.isHidden = true }
        guard let cell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0))
            as? UICollectionViewListCell else {
            return XCTFail("先頭 Cell を取得できない")
        }

        // 押下色を表示している段階での再利用。
        cell.isHighlighted = true
        awaitCondition(
            "押下中の背景が選択色になる",
            in: collectionView,
            actual: { "背景色 \(String(describing: cell.backgroundConfiguration?.backgroundColor))" },
            until: { cell.backgroundConfiguration?.backgroundColor?.isEqual(selectedColor) ?? false }
        )

        cell.prepareForReuse()

        XCTAssertFalse(
            KsCellViewSupport.state(cell).isShowingSelectedColor,
            "再利用で押下色の表示状態を持ち越さない"
        )
        KsCellViewSupport.applyRenderedBackgroundColor(cell)
        XCTAssertEqual(
            cell.backgroundConfiguration?.backgroundColor?.isEqual(normalColor),
            true,
            "再利用後の render は平常時の実効背景色を入れる"
        )

        // 塗り始めを予約している段階での再利用。
        cell.isHighlighted = false
        cell.layoutIfNeeded()
        cell.isHighlighted = true
        cell.layoutIfNeeded()
        XCTAssertNotNil(
            KsCellViewSupport.state(cell).pendingSelectedColorTask,
            "押下が届いた時点で塗り始めが予約される"
        )

        cell.prepareForReuse()

        XCTAssertNil(
            KsCellViewSupport.state(cell).pendingSelectedColorTask,
            "再利用で塗り始めの予約を持ち越さない"
        )
        // 予約が生きていれば待ちの経過後に塗られる。塗られないことの確認なので固定待機で書く。
        waitForNegativeVerification(in: collectionView)
        KsCellViewSupport.applyRenderedBackgroundColor(cell)
        XCTAssertEqual(
            cell.backgroundConfiguration?.backgroundColor?.isEqual(normalColor),
            true,
            "再利用後は予約されていた押下色が塗られない"
        )
    }

    // MARK: - タップ後の選択解除

    func test_遷移が始まらないタップでは選択が解除される() {
        let (controller, collectionView, window) = host(
            cells: [CommandCell(title: "A", onTap: {})]
        )
        defer { window.isHidden = true }
        let indexPath = IndexPath(item: 0, section: 0)

        collectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
        controller.collectionView(collectionView, didSelectItemAt: indexPath)

        awaitCondition(
            "猶予の経過後に選択が解除される",
            in: collectionView,
            actual: { "選択 \(collectionView.indexPathsForSelectedItems ?? [])" },
            until: { (collectionView.indexPathsForSelectedItems ?? []).isEmpty }
        )
    }

    func test_tapHandlerの中で同期的に遷移が始まっても選択が残る() {
        // UIKit から直接使う場合、tapHandler の中で pushViewController が同期的に走り、
        // その場で viewWillDisappear が届く。
        var controllerRef: KsSettingsViewController?
        let cell = CommandCell(title: "A", onTap: { @Sendable in
            MainActor.assumeIsolated {
                controllerRef?.viewWillDisappear(false)
            }
        })
        let (controller, collectionView, window) = host(cells: [cell])
        defer { window.isHidden = true }
        controllerRef = controller
        let indexPath = IndexPath(item: 0, section: 0)

        collectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
        controller.collectionView(collectionView, didSelectItemAt: indexPath)

        // 解除されないことの確認なので、待つべき正の完了条件が存在しない。
        waitForNegativeVerification(in: collectionView)
        XCTAssertEqual(
            collectionView.indexPathsForSelectedItems ?? [],
            [indexPath],
            "tapHandler の中で届いた遷移の合図も猶予の判定に効く"
        )
    }

    func test_タップで遷移が始まった場合は選択が残る() {
        let (controller, collectionView, window) = host(
            cells: [CommandCell(title: "A", onTap: {})]
        )
        defer { window.isHidden = true }
        let indexPath = IndexPath(item: 0, section: 0)

        collectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
        controller.collectionView(collectionView, didSelectItemAt: indexPath)
        // タップで push 遷移のように viewWillDisappear が届く遷移が起きた場合に相当する
        // (pageSheet の present では届かないため、遷移しないタップと同じ扱いになる)。
        controller.viewWillDisappear(false)

        // 解除されないことの確認なので、待つべき正の完了条件が存在しない。
        waitForNegativeVerification(in: collectionView)
        XCTAssertEqual(
            collectionView.indexPathsForSelectedItems ?? [],
            [indexPath],
            "遷移のあいだは押下色を残すため選択を解除しない"
        )
    }

    // MARK: - 遷移から戻ったときの選択解除

    func test_待つ間に戻りの遷移が終わったら選択が解除される() {
        let returning = hostReturning(isInteractive: true)
        defer { returning.window.isHidden = true }

        returning.transitions.current = nil

        awaitDeselection(returning.collectionView, "終わった遷移の完了を待たずに選択が解除される")
    }

    func test_待つ間は戻りの遷移の情報を保持しない() {
        let returning = hostReturning(isInteractive: true)
        defer { returning.window.isHidden = true }

        returning.transitions.current = nil

        // 待ちが明ける前に確かめるため、ここまで RunLoop を回さない。
        XCTAssertNil(returning.transition, "終わった遷移の情報を待ちの間に掴んだままにしない")
    }

    func test_待つ間に画面が隠れ始めたら選択が残る() {
        let returning = hostReturning(isInteractive: true)
        defer { returning.window.isHidden = true }

        // 取り消されたエッジスワイプや、戻った直後に始まった次の遷移に相当する。
        // 待ちの後に取り直せるのは、その時点の遷移の情報になる。
        returning.controller.beginAppearanceTransition(false, animated: true)
        returning.transitions.current = FakeTransitionCoordinator(isInteractive: false)

        // 解除されないことの確認なので、待つべき正の完了条件が存在しない。
        waitForNegativeVerification(in: returning.collectionView)
        XCTAssertEqual(
            returning.collectionView.indexPathsForSelectedItems ?? [],
            [returning.indexPath],
            "画面が隠れ始めていたら押下色を残すため選択を解除しない"
        )
    }

    func test_インタラクティブでない戻りでは遷移の途中で選択が解除される() {
        // 待つ前と後で別の状態にし、待ちの後に取り直した側で判定されることを確かめる。
        let returning = hostReturning(isInteractive: true)
        defer { returning.window.isHidden = true }
        let transition = FakeTransitionCoordinator(isInteractive: false)
        returning.transitions.current = transition

        awaitDeselection(returning.collectionView, "遷移の完了を待たずに選択が解除される")
    }

    func test_インタラクティブな戻りでは完了してから選択が解除される() {
        let returning = hostReturning(isInteractive: false)
        defer { returning.window.isHidden = true }
        let transition = FakeTransitionCoordinator(isInteractive: true)
        returning.transitions.current = transition

        awaitCompletionRegistration(transition, in: returning.collectionView)
        XCTAssertEqual(
            returning.collectionView.indexPathsForSelectedItems ?? [],
            [returning.indexPath],
            "行き先が決まるまで選択を解除しない"
        )

        transition.complete(isCancelled: false)

        awaitDeselection(returning.collectionView, "戻り切ったら選択が解除される")
    }

    func test_インタラクティブな戻りが取り消されたら選択が残る() {
        let returning = hostReturning(isInteractive: false)
        defer { returning.window.isHidden = true }
        let transition = FakeTransitionCoordinator(isInteractive: true)
        returning.transitions.current = transition

        awaitCompletionRegistration(transition, in: returning.collectionView)
        transition.complete(isCancelled: true)

        // 解除されないことの確認なので、待つべき正の完了条件が存在しない。
        waitForNegativeVerification(in: returning.collectionView)
        XCTAssertEqual(
            returning.collectionView.indexPathsForSelectedItems ?? [],
            [returning.indexPath],
            "元の画面に留まった場合は押下色を残すため選択を解除しない"
        )
    }

    func test_実際の戻る遷移では戻り始めに選択が残り_その後に解除される() {
        // 遷移の情報を差し替えず、画面が UIKit から受け取る情報で判定されることを確かめる。
        let (controller, collectionView, window) = host(cells: [LabelCell(title: "A")])
        defer { window.isHidden = true }
        let navigation = UINavigationController(rootViewController: UIViewController())
        window.rootViewController = navigation
        navigation.pushViewController(controller, animated: false)
        navigation.view.layoutIfNeeded()
        awaitInitialRender(controller)
        let indexPath = IndexPath(item: 0, section: 0)
        collectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
        navigation.pushViewController(UIViewController(), animated: false)
        navigation.view.layoutIfNeeded()

        navigation.popViewController(animated: true)
        navigation.view.layoutIfNeeded()

        XCTAssertEqual(
            collectionView.indexPathsForSelectedItems ?? [],
            [indexPath],
            "戻り始めと同時には選択を解除しない"
        )
        awaitDeselection(collectionView, "戻りの遷移で選択が解除される")
    }

    /// 選択を残したまま隠れた画面へ、遷移で戻り始めた状態。
    private struct Returning {
        let controller: KsSettingsViewController
        let transitions: TransitionSource
        let collectionView: UICollectionView
        let window: UIWindow
        let indexPath: IndexPath
        /// 戻り始めた時点の遷移の情報。保持するのは `transitions` だけにする。
        weak var transition: FakeTransitionCoordinator?
    }

    /// 選択を残したまま隠れた画面へ、`isInteractive` の遷移で戻り始める。
    ///
    /// 待ちが明ける前に返す。
    private func hostReturning(isInteractive: Bool) -> Returning {
        let (controller, collectionView, window) = host(cells: [LabelCell(title: "A")])
        let transitions = TransitionSource()
        controller.resolveTransitionCoordinator = { _ in transitions.current }

        let indexPath = IndexPath(item: 0, section: 0)
        collectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
        controller.beginAppearanceTransition(false, animated: true)
        controller.endAppearanceTransition()

        return autoreleasepool {
            let transition = FakeTransitionCoordinator(isInteractive: isInteractive)
            transitions.current = transition
            controller.beginAppearanceTransition(true, animated: true)
            XCTAssertEqual(
                collectionView.indexPathsForSelectedItems ?? [],
                [indexPath],
                "戻り始めた時点では選択が残っている"
            )
            return Returning(
                controller: controller,
                transitions: transitions,
                collectionView: collectionView,
                window: window,
                indexPath: indexPath,
                transition: transition
            )
        }
    }

    private func awaitDeselection(_ collectionView: UICollectionView, _ message: String) {
        awaitCondition(
            message,
            in: collectionView,
            actual: { "選択 \(collectionView.indexPathsForSelectedItems ?? [])" },
            until: { (collectionView.indexPathsForSelectedItems ?? []).isEmpty }
        )
    }

    private func awaitCompletionRegistration(
        _ transition: FakeTransitionCoordinator,
        in collectionView: UICollectionView
    ) {
        awaitCondition(
            "待ちの後に取り直した遷移へ、完了時の処理が登録される",
            in: collectionView,
            actual: { "登録 \(transition.pendingCompletions.count) 件" },
            until: { transition.pendingCompletions.count == 1 }
        )
    }
}

/// 画面から見える進行中の遷移。`nil` は遷移が終わっていることを表す。
@MainActor
private final class TransitionSource {
    var current: FakeTransitionCoordinator?
}

/// 遷移の状態と完了をテストが決める、偽の遷移の情報。
private final class FakeTransitionCoordinator: NSObject, UIViewControllerTransitionCoordinator {
    let isInteractive: Bool
    private(set) var isCancelled = false
    private(set) var pendingCompletions: [(any UIViewControllerTransitionCoordinatorContext) -> Void] = []

    init(isInteractive: Bool) {
        self.isInteractive = isInteractive
    }

    func complete(isCancelled: Bool) {
        self.isCancelled = isCancelled
        let completions = pendingCompletions
        pendingCompletions = []
        completions.forEach { $0(self) }
    }

    func animate(
        alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
        completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?
    ) -> Bool {
        if let completion { pendingCompletions.append(completion) }
        return true
    }

    // 以下は検証に使わない、プロトコルが求めるメンバー。

    let isAnimated = true
    let presentationStyle: UIModalPresentationStyle = .none
    let initiallyInteractive = false
    let isInterruptible = false
    let transitionDuration: TimeInterval = 0
    let percentComplete: CGFloat = 0
    let completionVelocity: CGFloat = 0
    let completionCurve: UIView.AnimationCurve = .easeInOut
    let containerView = UIView()
    let targetTransform: CGAffineTransform = .identity

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? { nil }

    func view(forKey key: UITransitionContextViewKey) -> UIView? { nil }

    func animateAlongsideTransition(
        in view: UIView?,
        animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
        completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?
    ) -> Bool { false }

    func notifyWhenInteractionEnds(
        _ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void
    ) {}

    func notifyWhenInteractionChanges(
        _ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void
    ) {}
}
#endif
