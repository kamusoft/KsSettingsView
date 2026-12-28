# Delta: maui-core (picker-action-text-override)

## ADDED Requirements

### Requirement: SettingsView の選択面の取消と確定の文字 (Theme 段)

MAUI の `SettingsView` は、native の `Theme` の項目に対応する 2 つのプロパティ (BindableProperty、`string?`、既定 `null`) を持つ (SHALL)。

| プロパティ | 写す先 |
|---|---|
| `PickerCancelText` | 両 OS の `Theme.pickerCancelText` |
| `PickerConfirmText` | 両 OS の `Theme.pickerConfirmText` |

両 OS に効く項目なので、名前に platform の接頭辞を付けない (SHALL — maui/ADR-0004)。プロパティの変更は、接続済みならその場で、未接続なら接続したときに、Theme として届ける (SHALL — 既存の Theme のプロパティと同じ経路)。`null` に戻すと未指定に戻る (SHALL)。Cell と Cell 個別のスタイルには、対応するプロパティを置かない (SHALL NOT)。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由。接続済みのときはその場で、未接続なら接続時): 更新

#### Scenario: 接続前に指定した文字は接続したときに届く
- **GIVEN** native に接続する前に 2 つのプロパティを指定した `SettingsView`
- **WHEN** native に接続する
- **THEN** 指定した文字を持つ Theme の snapshot が届く

#### Scenario: 指定しないと未指定として届く
- **GIVEN** 2 つのプロパティを指定しない `SettingsView`
- **WHEN** native に接続する
- **THEN** Theme の snapshot の 2 項目は未指定である

#### Scenario: 表示中の変更が次に開く選択面に効く
- **GIVEN** 2 つのプロパティを指定して表示している `SettingsView`
- **WHEN** 2 つのプロパティを別の文字に変えてから、選択面を開く
- **THEN** 取消と確定は新しい文字になる (iOS の記号の操作では読み上げの名前)

#### Scenario: null に戻すと未指定に戻る
- **GIVEN** `PickerCancelText` を指定して表示している `SettingsView`
- **WHEN** `PickerCancelText` を `null` にする
- **THEN** 未指定の Theme の snapshot が届き、次に開いた選択面の取消は、指定しないときと同じ文字になる
