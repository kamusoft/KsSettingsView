# core 目次

全 platform が共有する契約。カテゴリ定義と配置基準は [../rules.md](../rules.md) を参照。

## architecture/

- [architecture/native-host-boundary.md](architecture/native-host-boundary.md) — Core の設定状態を各 platform の Native list へ接続し、宣言 UI から再利用する共通境界
- [architecture/store-and-update-streams.md](architecture/store-and-update-streams.md) — 復元可能な現在状態と一過性の更新通知を分離する SettingsRootStore の共通契約
- [architecture/display-state-synchronization.md](architecture/display-state-synchronization.md) — 構造・同一 ID の内容・可視性・Theme を異なる更新経路へ分ける共通原則
- [architecture/cell-renderer-registry.md](architecture/cell-renderer-registry.md) — Cell model 型と Native 描画型を分離し、利用者定義 Cell を追加する拡張境界
- [architecture/declarative-ui-bridge.md](architecture/declarative-ui-bridge.md) — SwiftUI・Compose の宣言状態を Store と Native Host の共通更新経路へ接続する境界 (宣言の差分が出す追加・削除・最小移動を含む)
- [architecture/declarative-tree-identity.md](architecture/declarative-tree-identity.md) — 宣言 UI の再評価をまたいで Section と Cell を継続追跡する識別契約
- [architecture/scroll-control.md](architecture/scroll-control.md) — Store を経由せず Host につなぐスクロール命令ハンドルの共通契約 (命令と位置・実行する時点・位置を控える／戻す窓口・Host の作り直しをまたぐ保持)

## core-model/

- [core-model/settings-tree.md](core-model/settings-tree.md) — SettingsRoot・Section・Cell の設定ツリーと Accessory 境界
- [core-model/structural-changes.md](core-model/structural-changes.md) — SettingsRootDiff による設定ツリーの構造変更契約

## cells/

- [cells/basic-cells.md](cells/basic-cells.md) — 表示・操作・二値・単一選択を担う基本7種の Cell
- [cells/input-cells.md](cells/input-cells.md) — 文字列・候補・数値・時刻・日付を編集する入力5種の Cell と日付・時刻の表示 Locale
- [cells/picker-selection-surface.md](cells/picker-selection-surface.md) — PickerCell の選択面の共通契約と意図的なプラットフォーム差
- [cells/number-picker-selection-surface.md](cells/number-picker-selection-surface.md) — NumberPickerCell の選択面の共通契約 (候補生成・unit 適用・確定と破棄) と意図的なプラットフォーム差
- [cells/time-picker-selection-surface.md](cells/time-picker-selection-surface.md) — TimePickerCell の選択面の契約 (表示 Locale・12/24h・確定と破棄) と iOS / Android の器
- [cells/date-picker-selection-surface.md](cells/date-picker-selection-surface.md) — DatePickerCell の選択面の共通契約 (表示 Locale・確定と破棄・min/max・todayText) と uiStyle ごとの器
- [cells/ks-image.md](cells/ks-image.md) — Cell の icon を表す KsImage と platform fallback
- [cells/custom-cell.md](cells/custom-cell.md) — 事前登録なしで任意の宣言 UI を1行にする CustomCell の公開契約とカスタムセル3層の使い分け

## styling/

- [styling/style-resolution.md](styling/style-resolution.md) — UI 層が Theme と CellStyle を所有し、platform の描画値へ段階的に解決する共通規則。ライブラリ所有の light / dark 既定色と未指定色の外観解決 (core/ADR-0030)、Android で効く書体の範囲、明示した CellStyle 色 / Cell 固有色の外観契約と platform 別の切替手段 (core/ADR-0031)、ライブラリ既定色を中立に保つ方針、iOS のモーダル提示物が提示元の外観を引き継ぐ契約、Theme だけで指定する title の折り返しの比率 (core/ADR-0039)・選択面の字と確定ボタンの色 (core/ADR-0038)・選択面の取消と確定の文字 (core/ADR-0040) を含む
- [styling/cell-row-layout.md](styling/cell-row-layout.md) — Cell 種別をまたいで共有する視覚文法・主行の幅配分 (title の折り返しの比率を指定した画面を含む — core/ADR-0039) と platform 別の行寸法
- [styling/cell-visual-states.md](styling/cell-visual-states.md) — 通常・押下または選択・無効状態を実効 style へ重ねる描画契約
- [styling/list-appearance.md](styling/list-appearance.md) — Classic・Modern style と Section 装飾4属性・Section・Root Header / Footer の配置原則
