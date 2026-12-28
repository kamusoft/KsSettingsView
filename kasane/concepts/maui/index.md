# maui 目次

.NET MAUI 系統 (maui/ ビルドルート、および両 OS の Bridge 層) 固有の知識。カテゴリ定義と配置基準は [../rules.md](../rules.md) を参照。

## api/

- [api/maui-facade.md](api/maui-facade.md) — XAML / C# から SettingsView を利用する facade 層の入口 (導入と前提・Root / Section / Cell 階層と header / footer・ItemsSource / ItemTemplate・スクロール命令・論理子と binding の解決・禁止事項と現時点の範囲)
- [api/maui-cells.md](api/maui-cells.md) — core の Cell 意味論を MAUI の型でどう表すか (公開プロパティの型・PickerCell の候補と選択・ユーザー操作の書き戻し (TwoWay)・CustomCell)
- [api/maui-styling.md](api/maui-styling.md) — native の Theme / CellStyle / style 切替の MAUI 表現 (個別プロパティへの展開・Android で効く書体名・未設定の色と外観・両外観の色を AppThemeBinding で決める手段とマルチウィンドウでの制約・Style が当たる範囲・ListStyle・Section 装飾 4 属性・選択面の字と確定ボタンの色・選択面の取消と確定の文字・プロパティ一覧)
- [api/maui-rendering-lifecycle.md](api/maui-rendering-lifecycle.md) — facade への変更がいつどう表示へ届き、Host の解放と再生成をまたいで何が保たれるか (更新の意味論・論理子と多重配置・lifecycle の保証・Android の measure 契約)
- [api/native-bridge.md](api/native-bridge.md) — C# から Native SettingsView を操作する Bridge 層の interop 境界 (内部所有 Store・更新 API と DTO の輸送規約・スクロール命令・ID 採番・lifecycle と Host の作り直しをまたぐスクロール位置・操作通知)

## architecture/

- [architecture/binding-build-integration.md](architecture/binding-build-integration.md) — MAUI binding が iOS xcframework と Android aar を生成・取り込みする構成 (既知の制約・SDK 更新時の再検証箇所・NuGet 3 パッケージの pack 構成)
- [architecture/view-materialization.md](architecture/view-materialization.md) — MauiView を platform view へ実体化する facade 内の共有基盤 (seam 契約・自己計測 wrapper・論理所有と lease の寿命分離・Host 生成前の実体化と配信の順序・初回から幅付きで高さを問う計測・退役順序・native への埋め込みの継ぎ目)

MAUI 系統の規約・手順 (検証ホストの実行・描画性能の計測構成) は [handbook: maui](../../handbook/maui/index.md) にある。
