# Deviation: ios-transition-coordinator-use-after-free

- テストでの遷移の偽装 (決定事項の自律決定): 「テスト用の親画面が偽の遷移情報を返す形」→ 自律判断 (根拠: 優先順の 1 — 前倒しの判断の「できなければ本体に internal の差し替え口を足す」) により、`KsSettingsViewController` に internal の `resolveTransitionCoordinator` を足し、テストがそれを差し替える。理由: 親の `transitionCoordinator` の override は子の問い合わせに使われない。override した親に子を載せ、親が偽の値を返す状態で、子の `transitionCoordinator` は nil だった (iOS 27.0 で実測)。`-[UIViewController transitionCoordinator]` は内部の `_transitionCoordinator` を呼ぶだけで、公開の override を経ない (逆アセンブルで確認) (2026-11-30)
- iOS 17.5 の押下色の確認: 通常の戻る・エッジスワイプの完了・取り消しの 3 操作 → 通常の戻るだけを見た。理由: 使った操作ツールのドラッグが iOS 17.5 ではエッジスワイプとして認識されなかった (27.0・26.0 では認識された) (2026-11-30)
