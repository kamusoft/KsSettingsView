# Exploration: ios-transition-coordinator-use-after-free

## 課題 / 動機

起票元: ../ColorAnalyzer/

- 何が起きたか: ColorAnalyzer (KMP 版) 4.0.3 (2048) の TestFlight のクラッシュ報告 (2026-11-30、iPhone15,4、iOS 26.7.1)。報告者のコメントは「ログイン後画面戻るでクラッシュ」。KsSettingsView は 0.1.0-beta.10
- 落ちた箇所: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:544` の `coordinator.isInteractive` (`viewWillAppear(_:)` の Task の中)
- 落ち方: メインスレッドの EXC_BAD_ACCESS。スタックは `objc_msgSend` ← `closure #1 in KsSettingsViewController.viewWillAppear(_:)` ← `completeTaskWithClosure`
- 原因: `viewWillAppear` で取った `transitionCoordinator` を Task が保持し、`returnDeselectDelay` (0.08 秒) の待ちの後で `isInteractive` を読む
- 解放済みになる理由: coordinator は Task が強参照しているが、coordinator は遷移の本体 (`_mainContext`) を保持しない。待ちの間に遷移が終わって本体が解放されると、解放済みの本体へ問い合わせて落ちる
- 原因の裏付け: クラッシュと同じ UUID の UIKitCore (iOS 26.7.1) を逆アセンブルした
  - `-[_UIViewControllerTransitionCoordinator isInteractive]` は、オフセット 8 の本体を読み、`isCurrentlyInteractive` を末尾呼び出しするだけ
  - 本体は `initWithMainContext:` で retain せずに格納され、`.cxx_destruct` の解放の対象にも入っていない
  - クラッシュ時の `x17` (`0x205186dc0`) は、`objc_msgSend$isCurrentlyInteractive` の中継コードが設定する値 (`0x1ee63edc0` + スライド `0x16b48000`) と一致する
- 混入: `ab6ad29` (2026-09-18、`kasane/changes/archive/2026-09-18-ios-cell-highlight-delayed-on-touchdown/`)。タグでは 0.1.0-beta.5〜0.1.0-beta.10 にあり (0.1.0-beta.4 には無い)、HEAD (`7e76cc5`) にもある
- 当時の所見: 同 change の review-003 の「エッジスワイプの完了待ちが登録されないことがある」は、待ちが明ける前に遷移が終わる同じ状況を、登録の漏れとして挙げていた
- 相手に関係する理由: 公開済みの ColorAnalyzer 4.0.0〜4.0.2 も 0.1.0-beta.10 を使う。ColorAnalyzer の側には回避策を入れない (`../ColorAnalyzer/kasane/handbook/upstream-library-issues.md`)

### 再現

KsSettingsView そのものではなく、`viewWillAppear` の同じ処理だけを持つ view controller を SwiftUI の `NavigationStack` に載せた最小アプリで試した (iOS 26.0 シミュレータ、`MallocScribble` あり)。アプリは残していない。

| 操作 | 結果 |
|---|---|
| 戻る遷移を始めてから 410 / 430 / 445 / 460ms 後に、戻り先の画面の中で view controller を新しく作る・作り直す (各 1 回、計 8 回) | 8 回とも、待ちの間に本体が解放されて落ちた。スタックは報告と同じ形 |
| 同じことを 380ms 後に行う (2 回) | 落ちない (待ちの後も本体が生きている) |
| 普通に戻る (`path` を空にする) | 本体は戻り始めから約 0.5 秒生きていて落ちない |
| 普通に戻り、途中でメインスレッドを 350〜800ms 止める | 落ちない (Task が先に動いた) |
| 素早いエッジスワイプで戻り切る (2 回) | 落ちない |

遷移の終わり際に view controller が現れることが条件になる。試していないもの: エッジスワイプの取り消し、0.08 秒未満で終わる遷移、実機。

### 利用側の引き金 (推測。実機のどの画面で落ちたかはログから分からない)

`../ColorAnalyzer/kmp/iosApp/iosApp/Account/AccountView.swift` のアカウントの画面は、ログインの状態で KsSettingsView の画面へ差し替わり、メールアドレスか補足の文が変わると `.id(...)` で画面ごと作り直す (同 :81)。ログインの完了で戻る遷移の終わり際にこれが重なると、上の条件に当たる。

調査 (ksn-autopilot 2026-11-30、起点 606becf):

- 箇所は起点でも変わっていない。`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:538` で取った coordinator を Task が捕捉し、0.08 秒の待ちの後に `:544` の `isInteractive` と `:551` の `animate(alongsideTransition:completion:)` で使う
- 遷移情報を取って後で使う箇所は、`ios/Sources/` (SwiftUI・Bridge を含む)・`maui/` を `transitionCoordinator` で検索した範囲で、ここだけ
- `isDisappearing` は `viewWillAppear` で false、`viewWillDisappear` で true になる (`:534`・`:563`) ので、待つ間に隠れ始めたかの判定にそのまま使える
- `KsSettingsViewController` は final。親の `transitionCoordinator` の override が子の問い合わせに使われないことは、実装中に分かった (`deviation.md`)

## 検討した選択肢 (却下案と理由を含む)

- A. 待ちの後に `self.transitionCoordinator` を取り直す (採用): 保持した coordinator に触らない。遷移が終わっていれば nil になる。実機の体感で決めた押下色の消え方をほぼ保てる
- B. `viewWillAppear` の中で `isInteractive` を読み、エッジスワイプの完了時の処理もその場で登録する (却下): coordinator を待ちの後に使わない点は安全だが、素早いエッジスワイプで、押下色の消え始めが今より遅れて遷移の完了後になり、見え方の再調整が要る

最小アプリで A・B とも 10 回 (上の 380〜460ms の 5 通り × 新しく作る・作り直す) 落ちなかった。ただし、待ちの間に本体が解放された (今の実装なら落ちる) のは A で 6 回、B で 7 回。B は同期で読む部分だけ、A は取り直す部分だけを試し、押下色の解除・エッジスワイプの判定は試していない。

## 決定事項

オーナーの判断 (2026-11-30): 案 A で直す。

- 待ちの後は `viewWillAppear` で取った coordinator を使わず、`self.transitionCoordinator` を取り直す。Task はその coordinator を捕捉しない
- 取り直した結果で分ける
  - 待つ間に画面が隠れ始めていたら (`isDisappearing`) 何もしない。取り消されたエッジスワイプで元の画面に留まったときに押下色を残すため。取り直した coordinator が次の遷移のものだったときも、ここで外れる
  - nil (遷移が終わっている) なら、押下色を解除する
  - あって、インタラクティブでないなら、今と同じく遷移の途中で解除する
  - あって、インタラクティブなら、今と同じく完了を待ち、取り消されていないときだけ解除する
- `returnDeselectDelay` の秒数と公開 API は変えない
- 待ちの間に遷移が終わったときに、落ちずに押下色が解除されることをテストで確かめる。置き場所は `ios/Tests/KsSettingsViewUITests/CellTouchFeedbackTimingTests.swift`
- 通常の戻る・エッジスワイプの完了・エッジスワイプの取り消しでの押下色の消え方を、実機で確かめる
- 自律決定 (ksn-autopilot、根拠: 優先順の 1・「対象」の表の前倒しの判断): 実機の 3 操作 (通常の戻る・エッジスワイプの完了・取り消し) はシミュレータの証跡で代え、実機での確認は報告の「確かめてほしいこと」に残す。テストは、テスト用の親画面が偽の遷移情報を返す形で 4 分岐と取り消しを固定する。クラッシュは Sample に一時的に足した画面で、修正前後をシミュレータで比べる (画面は確認後に戻す)

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

無し。単発のバグ修正で、`kasane/decisions/ios/0005-cell-press-feedback-library-controlled-timing.md` の決定 (戻り際は短い待ちの後に解除する) は変わらない。

## 未決の論点

- 直した版を出した後、ColorAnalyzer で版を上げ、実機でログイン → アカウントの画面 → その他へ戻る流れを確かめる (ColorAnalyzer 側の作業)
- ほかの利用側 (MAUI 版の iOS など) で同じクラッシュが出ているかは確かめていない

## UI 素材 (ui/references/ の一覧と注釈)

無し。

## 変更級の推奨: S (単一能力の中のバグ修正。公開 API の変更なし。触る実装は `KsSettingsViewController.swift` の 1 箇所で可逆)
