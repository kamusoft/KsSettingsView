// AccessoryMeasureInvalidationTests.swift
// KsSettingsViewUITests
//
// accessory の中身がサイズを変えたときに、領域の高さを測り直す口が Store から Host へ届くことを
// 実描画で確認する。

#if canImport(UIKit)
import XCTest
import UIKit
import KsSettingsViewTestSupport
@testable import KsSettingsViewUI
@testable import KsSettingsViewCore

@MainActor
final class AccessoryMeasureInvalidationTests: XCTestCase {

    /// 内容高さを後から変えられる accessory の中身。
    private final class ProbeView: UIView {
        var contentHeight: CGFloat

        init(height: CGFloat) {
            self.contentHeight = height
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) は使用しない")
        }

        override var intrinsicContentSize: CGSize {
            CGSize(width: UIView.noIntrinsicMetric, height: contentHeight)
        }
    }

    @MainActor
    private struct Attachment {
        let store: SettingsRootStore
        let controller: KsSettingsViewController
        let window: UIWindow

        var collectionView: UICollectionView { controller.internalCollectionView }
    }

    private func attach(_ root: SettingsRoot) -> Attachment {
        let store = SettingsRootStore(initialRoot: root)
        let controller = KsSettingsViewController(store: store)
        let size = CGSize(width: 375, height: 600)
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.view!.frame = CGRect(origin: .zero, size: size)
        controller.view!.layoutIfNeeded()
        let attachment = Attachment(store: store, controller: controller, window: window)
        attachment.collectionView.frame = CGRect(origin: .zero, size: size)
        awaitInitialRender(controller)
        return attachment
    }

    private func headerHeight(_ attachment: Attachment, section: Int) -> CGFloat? {
        return attachment.collectionView.supplementaryView(
            forElementKind: UICollectionView.elementKindSectionHeader,
            at: IndexPath(item: 0, section: section)
        )?.frame.height
    }

    private func footerHeight(_ attachment: Attachment, section: Int) -> CGFloat? {
        return attachment.collectionView.supplementaryView(
            forElementKind: UICollectionView.elementKindSectionFooter,
            at: IndexPath(item: 0, section: section)
        )?.frame.height
    }

    // MARK: - Section 対象

    /// Store の再計測要求で、対象 Section の header 高さが中身の新しい高さへ追従する。
    func test_Store経由の要求でsection_headerの高さが追従する() throws {
        let inner = ProbeView(height: 70)
        let sectionID = UUID()
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                id: sectionID,
                header: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")]
            )
        ]))
        defer { attachment.window.isHidden = true }

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 70, accuracy: 0.5,
                       "前提: 初期高さが中身の高さになっていない")

        inner.contentHeight = 140
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .sectionHeader(sectionID: sectionID))
        layoutNow(attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 140, accuracy: 0.5,
                       "再計測要求が header 領域の高さへ届いていない")
    }

    /// footer も同じ経路で追従する。
    func test_Store経由の要求でsection_footerの高さが追従する() throws {
        let inner = ProbeView(height: 50)
        let sectionID = UUID()
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                id: sectionID,
                header: .text("H"),
                footer: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")]
            )
        ]))
        defer { attachment.window.isHidden = true }

        XCTAssertEqual(try XCTUnwrap(footerHeight(attachment, section: 0)), 50, accuracy: 0.5)

        inner.contentHeight = 120
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .sectionFooter(sectionID: sectionID))
        layoutNow(attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(footerHeight(attachment, section: 0)), 120, accuracy: 0.5,
                       "再計測要求が footer 領域の高さへ届いていない")
    }

    /// 固定高さの header では、再計測要求を出しても高さが変わらない。
    func test_固定高さのheaderは再計測要求で変化しない() throws {
        let inner = ProbeView(height: 40)
        let sectionID = UUID()
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                id: sectionID,
                header: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")],
                headerHeight: 80
            )
        ]))
        defer { attachment.window.isHidden = true }

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 80, accuracy: 0.5,
                       "前提: 固定高さが適用されていない")

        inner.contentHeight = 200
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .sectionHeader(sectionID: sectionID))
        layoutNow(attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 80, accuracy: 0.5,
                       "固定高さの領域は中身の変化に追従しない")
    }

    /// 現在状態に存在しない sectionID への要求は、表示を変えない。
    func test_未知のsectionIDへの要求は表示を変えない() throws {
        let inner = ProbeView(height: 70)
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                header: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")]
            )
        ]))
        defer { attachment.window.isHidden = true }

        inner.contentHeight = 140
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .sectionHeader(sectionID: UUID()))
        waitForNegativeVerification(in: attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 70, accuracy: 0.5,
                       "別の対象への要求で高さが変わってはいけない")
    }

    /// Store 購読を切ったあとの要求は Host に届かない。
    func test_購読解除後の要求は届かない() throws {
        let inner = ProbeView(height: 70)
        let sectionID = UUID()
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                id: sectionID,
                header: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")]
            )
        ]))
        defer { attachment.window.isHidden = true }

        attachment.controller.disconnectStore()
        inner.contentHeight = 140
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .sectionHeader(sectionID: sectionID))
        waitForNegativeVerification(in: attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 70, accuracy: 0.5,
                       "購読解除後の要求が表示へ届いている")
    }

    // MARK: - Root 対象

    /// Root header も同じ経路で追従する。
    func test_Store経由の要求でroot_headerの高さが追従する() throws {
        let inner = ProbeView(height: 60)
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(cells: [LabelCell(title: "X")])
        ]))
        defer { attachment.window.isHidden = true }

        attachment.store.updateAccessory(
            target: .rootHeader,
            accessory: .root(.view(KsAnyView.uiKit { inner }))
        )

        func rootHeaderHeight() -> CGFloat? {
            attachment.collectionView.visibleSupplementaryViews(
                ofKind: KsSettingsViewController.rootHeaderElementKind
            ).first?.frame.height
        }

        // 生成されただけでは自己計測が済んでいないことがあるため、中身の高さ + 既定 margin へ
        // 落ち着くところまでを初期反映の完了条件にする。
        awaitCondition(
            "Root header の boundary supplementary が中身の高さで確定する",
            in: attachment.collectionView,
            actual: { "Root header 高さ \(String(describing: rootHeaderHeight()))" },
            until: {
                guard let height = rootHeaderHeight() else { return false }
                return abs(height - (60 + 22)) <= 0.5
            }
        )

        // Root accessory は Section 単位余白を自身の内側に持つため、領域の高さは
        // 中身の高さ + Classic 既定 margin の top (22pt) になる。
        XCTAssertEqual(try XCTUnwrap(rootHeaderHeight()), 60 + 22, accuracy: 0.5,
                       "前提: Root header の初期高さが中身の高さ + 既定 margin になっていない")

        inner.contentHeight = 130
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .rootHeader)
        layoutNow(attachment.collectionView)

        XCTAssertEqual(try XCTUnwrap(rootHeaderHeight()), 130 + 22, accuracy: 0.5,
                       "Root header の再計測要求が領域の高さへ届いていない")
    }

    /// 未設定の Root footer への要求は表示を変えない。
    func test_未設定のroot_footerへの要求は表示を変えない() throws {
        let inner = ProbeView(height: 70)
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(
                header: .view(KsAnyView.uiKit { inner }),
                cells: [LabelCell(title: "X")]
            )
        ]))
        defer { attachment.window.isHidden = true }

        // 一覧全体の測り直しが起きれば追従する変化を、要求を出さずに残しておく。
        inner.contentHeight = 140
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: .rootFooter)
        waitForNegativeVerification(in: attachment.collectionView)

        XCTAssertTrue(
            attachment.collectionView.visibleSupplementaryViews(
                ofKind: KsSettingsViewController.rootFooterElementKind
            ).isEmpty,
            "未設定の Root footer に領域が生まれてはいけない"
        )
        XCTAssertEqual(try XCTUnwrap(headerHeight(attachment, section: 0)), 70, accuracy: 0.5,
                       "対象の無い要求でほかの領域を測り直してはいけない")
    }

    // MARK: - 対象以外の領域

    /// Root / Section の Header / Footer をすべて持つ画面。領域の中身の高さは推定値 (20pt) と違える。
    @MainActor
    private struct AllAccessories {
        /// 表示中の領域の高さ。
        struct Heights: Equatable, CustomStringConvertible {
            var rootHeader: CGFloat
            var header0: CGFloat
            var footer0: CGFloat
            var header1: CGFloat
            var footer1: CGFloat
            var rootFooter: CGFloat

            /// 0.5pt 未満の差を同じとみなした比較用の値。
            private var rounded: [Int] {
                [rootHeader, header0, footer0, header1, footer1, rootFooter].map {
                    Int(($0 * 2).rounded())
                }
            }

            static func == (lhs: Heights, rhs: Heights) -> Bool { lhs.rounded == rhs.rounded }

            var description: String {
                "RH \(rootHeader) / SH0 \(header0) / SF0 \(footer0)"
                    + " / SH1 \(header1) / SF1 \(footer1) / RF \(rootFooter)"
            }
        }

        let rootHeader = ProbeView(height: 60)
        let header0 = ProbeView(height: 40)
        let footer0 = ProbeView(height: 30)
        let header1 = ProbeView(height: 45)
        let footer1 = ProbeView(height: 35)
        let rootFooter = ProbeView(height: 50)
        let sectionIDs = [UUID(), UUID()]

        /// 初期の高さ。Root Header は Section 単位余白 (Classic 既定の top 22pt) を内側に持つ。
        let initial = Heights(
            rootHeader: 60 + 22, header0: 40, footer0: 30, header1: 45, footer1: 35, rootFooter: 50
        )

        var root: SettingsRoot {
            SettingsRoot(sections: [
                KsSettingsViewCore.Section(
                    id: sectionIDs[0],
                    header: .view(KsAnyView.uiKit { header0 }),
                    footer: .view(KsAnyView.uiKit { footer0 }),
                    cells: [LabelCell(title: "A")]
                ),
                KsSettingsViewCore.Section(
                    id: sectionIDs[1],
                    header: .view(KsAnyView.uiKit { header1 }),
                    footer: .view(KsAnyView.uiKit { footer1 }),
                    cells: [LabelCell(title: "B")]
                )
            ])
        }
    }

    private func heights(_ attachment: Attachment) -> AllAccessories.Heights {
        func root(_ kind: String) -> CGFloat {
            attachment.collectionView.visibleSupplementaryViews(ofKind: kind).first?.frame.height ?? -1
        }
        return AllAccessories.Heights(
            rootHeader: root(KsSettingsViewController.rootHeaderElementKind),
            header0: headerHeight(attachment, section: 0) ?? -1,
            footer0: footerHeight(attachment, section: 0) ?? -1,
            header1: headerHeight(attachment, section: 1) ?? -1,
            footer1: footerHeight(attachment, section: 1) ?? -1,
            rootFooter: root(KsSettingsViewController.rootFooterElementKind)
        )
    }

    private func attachAll(_ all: AllAccessories, file: StaticString, line: UInt) -> Attachment {
        let attachment = attach(all.root)
        attachment.store.updateAccessory(
            target: .rootHeader,
            accessory: .root(.view(KsAnyView.uiKit { all.rootHeader }))
        )
        attachment.store.updateAccessory(
            target: .rootFooter,
            accessory: .root(.view(KsAnyView.uiKit { all.rootFooter }))
        )
        awaitCondition(
            "すべての Header / Footer が中身の高さで確定する",
            in: attachment.collectionView,
            actual: { "\(heights(attachment))" },
            file: file,
            line: line,
            until: { heights(attachment) == all.initial }
        )
        return attachment
    }

    /// 1 つの領域の中身の大きさを変えて再計測を要求し、その領域だけが追従することを確かめる。
    private func assertOnlyTargetFollows(
        _ target: (AllAccessories) -> AccessoryTarget,
        probe: (AllAccessories) -> ProbeView,
        contentHeight: CGFloat,
        expected: (inout AllAccessories.Heights) -> Void,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let all = AllAccessories()
        let attachment = attachAll(all, file: file, line: line)
        defer { attachment.window.isHidden = true }

        let inner = probe(all)
        inner.contentHeight = contentHeight
        inner.invalidateIntrinsicContentSize()
        attachment.store.invalidateAccessoryMeasurement(target: target(all))
        layoutNow(attachment.collectionView)

        var heightsAfter = all.initial
        expected(&heightsAfter)
        XCTAssertEqual(heights(attachment), heightsAfter,
                       "対象の領域だけが追従し、ほかの領域の高さは保たれる", file: file, line: line)
        // 次の表示更新を経ても変わらない。
        waitForNegativeVerification(in: attachment.collectionView)
        XCTAssertEqual(heights(attachment), heightsAfter,
                       "表示更新の後も各領域の高さは保たれる", file: file, line: line)
    }

    func test_root_headerの要求で対象だけが追従しほかの領域の高さは保たれる() {
        assertOnlyTargetFollows({ _ in .rootHeader }, probe: \.rootHeader, contentHeight: 130) {
            $0.rootHeader = 130 + 22
        }
    }

    func test_root_footerの要求で対象だけが追従しほかの領域の高さは保たれる() {
        assertOnlyTargetFollows({ _ in .rootFooter }, probe: \.rootFooter, contentHeight: 120) {
            $0.rootFooter = 120
        }
    }

    func test_section_headerの要求で対象だけが追従しほかの領域の高さは保たれる() {
        assertOnlyTargetFollows(
            { .sectionHeader(sectionID: $0.sectionIDs[0]) },
            probe: \.header0,
            contentHeight: 90
        ) {
            $0.header0 = 90
        }
    }

    func test_section_footerの要求で対象だけが追従しほかの領域の高さは保たれる() {
        assertOnlyTargetFollows(
            { .sectionFooter(sectionID: $0.sectionIDs[1]) },
            probe: \.footer1,
            contentHeight: 80
        ) {
            $0.footer1 = 80
        }
    }

    // MARK: - 無効化の範囲

    /// layout に届いた無効化の記録。
    ///
    /// 中身の変化を待つ領域は、対象を限定した無効化でも同じレイアウトの中で測り直されることがあり、
    /// 高さからは無効化の範囲を見分けられない。このため layout が受け取る無効化そのものを読む。
    @MainActor
    private final class LayoutInvalidationSpy {
        /// 対象を限定しない無効化 (`invalidateLayout()` または全体を指す context) の回数。
        private(set) var wholeCount = 0
        /// 対象を限定した無効化が指した supplementary。
        private(set) var supplementaries: [[String: [IndexPath]]] = []
        /// 対象を限定した無効化が指した行・decoration の数。
        private(set) var otherElementCount = 0

        private let layout: UICollectionViewLayout
        private let originalClass: AnyClass
        private let spyClass: AnyClass

        /// layout の実体だけを、無効化を記録する動的なサブクラスへ差し替える。
        init(_ layout: UICollectionViewLayout) throws {
            self.layout = layout
            let original: AnyClass = try XCTUnwrap(object_getClass(layout))
            originalClass = original
            let name = "KsLayoutInvalidationSpy_" + UUID().uuidString.replacingOccurrences(of: "-", with: "_")
            spyClass = try XCTUnwrap(objc_allocateClassPair(original, name, 0))

            let wholeSelector = #selector(UICollectionViewLayout.invalidateLayout as (UICollectionViewLayout) -> () -> Void)
            let contextSelector = #selector(UICollectionViewLayout.invalidateLayout(with:))
            typealias Whole = @convention(c) (AnyObject, Selector) -> Void
            typealias WithContext = @convention(c) (AnyObject, Selector, AnyObject) -> Void
            let wholeMethod = try XCTUnwrap(class_getInstanceMethod(original, wholeSelector))
            let contextMethod = try XCTUnwrap(class_getInstanceMethod(original, contextSelector))
            let callWhole = unsafeBitCast(method_getImplementation(wholeMethod), to: Whole.self)
            let callContext = unsafeBitCast(method_getImplementation(contextMethod), to: WithContext.self)

            let whole: @convention(block) (AnyObject) -> Void = { [weak self] object in
                MainActor.assumeIsolated { self?.wholeCount += 1 }
                callWhole(object, wholeSelector)
            }
            let context: @convention(block) (AnyObject, AnyObject) -> Void = { [weak self] object, argument in
                MainActor.assumeIsolated { self?.record(argument) }
                callContext(object, contextSelector, argument)
            }
            class_addMethod(spyClass, wholeSelector, imp_implementationWithBlock(whole),
                            method_getTypeEncoding(wholeMethod))
            class_addMethod(spyClass, contextSelector, imp_implementationWithBlock(context),
                            method_getTypeEncoding(contextMethod))
            objc_registerClassPair(spyClass)
            object_setClass(layout, spyClass)
        }

        private func record(_ argument: AnyObject) {
            guard let context = argument as? UICollectionViewLayoutInvalidationContext else { return }
            if context.invalidateEverything {
                wholeCount += 1
                return
            }
            if let paths = context.invalidatedSupplementaryIndexPaths {
                supplementaries.append(paths)
            }
            otherElementCount += context.invalidatedItemIndexPaths?.count ?? 0
            otherElementCount += context.invalidatedDecorationIndexPaths?.values.joined().count ?? 0
        }

        /// layout の実体を元のクラスへ戻す。
        func stop() {
            object_setClass(layout, originalClass)
        }
    }

    /// 無効化は、iOS 18 以降は要求した領域だけ、iOS 17 以前は layout 全体へ届く。
    func test_無効化の範囲はiOS18以降では要求した領域だけになる() throws {
        let all = AllAccessories()
        let attachment = attachAll(all, file: #filePath, line: #line)
        defer { attachment.window.isHidden = true }
        let header = UICollectionView.elementKindSectionHeader
        let footer = UICollectionView.elementKindSectionFooter
        let cases: [(target: AccessoryTarget, expected: [String: [IndexPath]])] = [
            (.rootHeader, [KsSettingsViewController.rootHeaderElementKind: [IndexPath(index: 0)]]),
            (.rootFooter, [KsSettingsViewController.rootFooterElementKind: [IndexPath(index: 0)]]),
            (.sectionHeader(sectionID: all.sectionIDs[0]), [header: [IndexPath(item: 0, section: 0)]]),
            (.sectionFooter(sectionID: all.sectionIDs[1]), [footer: [IndexPath(item: 0, section: 1)]]),
        ]

        for (target, expected) in cases {
            let spy = try LayoutInvalidationSpy(attachment.collectionView.collectionViewLayout)
            attachment.store.invalidateAccessoryMeasurement(target: target)
            spy.stop()

            if #available(iOS 18, *) {
                XCTAssertEqual(spy.supplementaries, [expected], "\(target): 要求した領域だけを無効化する")
                XCTAssertEqual(spy.wholeCount, 0, "\(target): layout 全体は無効化しない")
                XCTAssertEqual(spy.otherElementCount, 0, "\(target): 行と decoration は無効化しない")
            } else {
                XCTAssertEqual(spy.supplementaries, [], "\(target): 対象を限定した無効化を使わない")
                XCTAssertGreaterThan(spy.wholeCount, 0, "\(target): layout 全体を無効化する")
            }
            layoutNow(attachment.collectionView)
        }
    }

    /// 対象が表示対象に存在しない要求は、どの OS でも layout を無効化しない。
    func test_対象の無い要求はlayoutを無効化しない() throws {
        let hiddenID = UUID()
        let attachment = attach(SettingsRoot(sections: [
            KsSettingsViewCore.Section(header: .text("H"), cells: [LabelCell(title: "X")]),
            KsSettingsViewCore.Section(
                id: hiddenID, header: .text("H"), cells: [LabelCell(title: "Y")], isVisible: false
            )
        ]))
        defer { attachment.window.isHidden = true }
        let targets: [AccessoryTarget] = [
            .rootHeader, .rootFooter,
            .sectionHeader(sectionID: UUID()), .sectionFooter(sectionID: UUID()),
            .sectionHeader(sectionID: hiddenID), .sectionFooter(sectionID: hiddenID)
        ]

        for target in targets {
            let spy = try LayoutInvalidationSpy(attachment.collectionView.collectionViewLayout)
            attachment.store.invalidateAccessoryMeasurement(target: target)
            spy.stop()

            XCTAssertEqual(spy.wholeCount, 0, "\(target): layout 全体を無効化してはいけない")
            XCTAssertEqual(spy.supplementaries, [], "\(target): どの領域も無効化してはいけない")
            XCTAssertEqual(spy.otherElementCount, 0, "\(target): 行も decoration も無効化してはいけない")
        }
    }
}
#endif
