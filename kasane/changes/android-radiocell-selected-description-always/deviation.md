# Deviation: android-radiocell-selected-description-always

- 行の役割 (決定事項の 2 行目): exploration.md では「行に役割 (className) は付けない」 → 自律判断 (根拠: 優先順 1 の「印を読み上げの対象から外す」を、今ある読み上げを失わずに満たす・優先順 4) により、`CheckboxCell` の行だけチェックボックスの役割を持つ。`RadioCell` と `SimpleCheckCell` は決定どおり付けない。理由: 変更前の TalkBack の発話を撮ると、`CheckboxCell` は印の役割「Check box」が読まれていて、印を対象から外すだけだと失われる (`evidence/talkback-before-checkbox.png`)。ほかの 2 種はもともと役割が読まれていない (2026-12-28)
