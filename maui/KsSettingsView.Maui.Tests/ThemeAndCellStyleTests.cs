using System.Collections.Generic;
using System.Linq;
using KsSettingsView.Internals;
using KsSettingsView.Tests.Fakes;
using Microsoft.Maui.Controls;
using Microsoft.Maui.Graphics;
using NUnit.Framework;

namespace KsSettingsView.Tests;

/// <summary>
/// 画面全体の既定スタイルが setTheme の経路で届き、Cell 個別のスタイルが輸送内容へ載ることを
/// 確認する。
/// </summary>
[TestFixture]
public class ThemeAndCellStyleTests
{
    /// <summary>接続前に設定した既定スタイルは、接続時にまとめて適用される。</summary>
    [Test]
    public void ThemeSetBeforeConnectIsAppliedOnConnect()
    {
        SettingsView view = new()
        {
            CellAccentColor = Colors.Red,
            SeparatorColor = Colors.Blue,
        };

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.CellAccentColor, Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(theme.SeparatorColor, Is.EqualTo(unchecked((int)0xFF0000FF)));
    }

    /// <summary>表示中の既定スタイルの変更は、そのつど適用される。</summary>
    [Test]
    public void ThemeChangeWhileConnectedIsApplied()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.CellAccentColor = Colors.Green;

        KsThemeSnapshot theme = scope.Single<GatewayCall.SetTheme>().Theme;
        Assert.That(theme.CellAccentColor, Is.EqualTo(unchecked((int)0xFF008000)));
        Assert.That(scope.Gateway.Theme, Is.SameAs(theme));
    }

    /// <summary>設定画面全体の背景色は、継承した背景色のプロパティから運ばれる。</summary>
    [Test]
    public void BackgroundColorIsCarriedAsThemeBackground()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.BackgroundColor = Colors.Black;

        Assert.That(
            scope.Single<GatewayCall.SetTheme>().Theme.BackgroundColor,
            Is.EqualTo(unchecked((int)0xFF000000)));
    }

    /// <summary>フォントは family / size / attributes の組から 1 つの記述子へ合成される。</summary>
    [Test]
    public void ThemeFontIsComposedFromSplitProperties()
    {
        SettingsView view = new()
        {
            CellTitleFontFamily = "Noto",
            CellTitleFontSize = 17,
            CellTitleFontAttributes = FontAttributes.Bold | FontAttributes.Italic,
        };

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.CellTitleFont, Is.EqualTo(new KsFontSnapshot
        {
            FamilyName = "Noto",
            PointSize = 17,
            IsBold = true,
            IsItalic = true,
        }));

        // サイズは最終サイズの上書きとしても運ばれる。
        Assert.That(theme.CellTitleFontSize, Is.EqualTo(17));
    }

    /// <summary>
    /// スクロールバーの表示と Header / Footer の背景色は、未指定なら未指定のまま運ばれる。
    /// facade が自前の既定値で埋めると、native の既定 (透明) に追随できなくなる。
    /// </summary>
    [Test]
    public void UnsetScrollIndicatorAndHeaderFooterBackgroundsCarryNothing()
    {
        SettingsView view = new();

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.ScrollIndicatorVisible, Is.Null);
        Assert.That(theme.HeaderBackgroundColor, Is.Null);
        Assert.That(theme.FooterBackgroundColor, Is.Null);
    }

    /// <summary>指定した値は、そのまま native の既定スタイルへ運ばれる。</summary>
    [Test]
    public void SetScrollIndicatorAndHeaderFooterBackgroundsCarryTheirValues()
    {
        SettingsView view = new()
        {
            ScrollIndicatorVisible = false,
            HeaderBackgroundColor = Colors.Red,
            FooterBackgroundColor = Colors.Blue,
        };

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.ScrollIndicatorVisible, Is.False);
        Assert.That(theme.HeaderBackgroundColor, Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(theme.FooterBackgroundColor, Is.EqualTo(unchecked((int)0xFF0000FF)));
    }

    /// <summary>表示中のスクロールバー表示の変更は、そのつど native へ届く。</summary>
    [Test]
    public void ScrollIndicatorVisibleChangeWhileConnectedIsApplied()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.ScrollIndicatorVisible = false;

        Assert.That(
            scope.Single<GatewayCall.SetTheme>().Theme.ScrollIndicatorVisible,
            Is.False);
    }

    /// <summary>表示中の Header / Footer 背景色の変更も、そのつど native へ届く。</summary>
    [Test]
    public void HeaderFooterBackgroundColorChangeWhileConnectedIsApplied()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.HeaderBackgroundColor = Colors.Red;

        Assert.That(
            scope.Single<GatewayCall.SetTheme>().Theme.HeaderBackgroundColor,
            Is.EqualTo(unchecked((int)0xFFFF0000)));

        scope.Reset();
        view.FooterBackgroundColor = Colors.Blue;

        Assert.That(
            scope.Single<GatewayCall.SetTheme>().Theme.FooterBackgroundColor,
            Is.EqualTo(unchecked((int)0xFF0000FF)));
    }

    /// <summary>何も指定しなければ既定スタイルは全項目が未指定になる。</summary>
    [Test]
    public void UnsetThemeCarriesNothing()
    {
        SettingsView view = new();

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(scope.Single<GatewayCall.SetTheme>().Theme, Is.EqualTo(new KsThemeSnapshot()));
    }

    /// <summary>スタイルを何も指定していない Cell は、継承だけを意味する写しになる。</summary>
    [Test]
    public void CellWithoutStyleCarriesNoStyle()
    {
        LabelCell cell = new();

        Assert.That(cell.CreateSnapshot().Style, Is.Null);
    }

    /// <summary>Cell 個別のスタイルは写しへ載り、未指定の項目は継承のままになる。</summary>
    [Test]
    public void CellStyleIsCarriedInSnapshot()
    {
        LabelCell cell = new()
        {
            TitleColor = Colors.Red,
            IconSize = 32,
            IconRadius = 16,
            Height = 60,
            BackgroundColor = Colors.White,
        };

        KsCellStyleSnapshot style = cell.CreateSnapshot().Style!;

        Assert.That(style.TitleColor, Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(style.IconSize, Is.EqualTo(32));
        Assert.That(style.IconRadius, Is.EqualTo(16));
        Assert.That(style.CellHeight, Is.EqualTo(60));
        Assert.That(style.BackgroundColor, Is.EqualTo(unchecked((int)0xFFFFFFFF)));
        Assert.That(style.DescriptionColor, Is.Null);
        Assert.That(style.ValueTextFont, Is.Null);
    }

    /// <summary>Cell のフォントも family / size / attributes の組から合成される。</summary>
    [Test]
    public void CellFontIsComposedFromSplitProperties()
    {
        LabelCell cell = new() { ValueTextFontSize = 12, ValueTextFontAttributes = FontAttributes.Bold };

        Assert.That(cell.CreateSnapshot().Style!.ValueTextFont, Is.EqualTo(new KsFontSnapshot
        {
            FamilyName = null,
            PointSize = 12,
            IsBold = true,
            IsItalic = false,
        }));
    }

    /// <summary>スタイルの変更は内容更新として配信される。</summary>
    [Test]
    public void CellStyleChangeIsPublished()
    {
        LabelCell cell = new();
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        cell.TitleColor = Colors.Red;
        scope.Flush();

        Assert.That(scope.Single<GatewayCall.ReplaceCell>().NewCell, Is.SameAs(cell));
    }

    /// <summary>対話・選択系の Cell は強調色を自分の写しへ載せる。</summary>
    [Test]
    public void AccentColorIsCarriedByInteractiveCells()
    {
        SwitchCell switchCell = new() { AccentColor = Colors.Red };
        CheckboxCell checkbox = new() { AccentColor = Colors.Red };
        SimpleCheckCell simpleCheck = new() { AccentColor = Colors.Red };
        RadioCell radio = new() { AccentColor = Colors.Red };
        EntryCell entry = new() { AccentColor = Colors.Red };
        PickerCell picker = new() { AccentColor = Colors.Red };
        NumberPickerCell numberPicker = new() { AccentColor = Colors.Red };
        TimePickerCell timePicker = new() { AccentColor = Colors.Red };
        DatePickerCell datePicker = new() { AccentColor = Colors.Red };

        int red = unchecked((int)0xFFFF0000);
        Assert.That(((KsSwitchCellSnapshot)switchCell.CreateSnapshot()).AccentColor, Is.EqualTo(red));
        Assert.That(((KsCheckboxCellSnapshot)checkbox.CreateSnapshot()).AccentColor, Is.EqualTo(red));
        Assert.That(
            ((KsSimpleCheckCellSnapshot)simpleCheck.CreateSnapshot()).AccentColor,
            Is.EqualTo(red));
        Assert.That(((KsRadioCellSnapshot)radio.CreateSnapshot()).AccentColor, Is.EqualTo(red));
        Assert.That(((KsEntryCellSnapshot)entry.CreateSnapshot()).AccentColor, Is.EqualTo(red));
        Assert.That(((KsPickerCellSnapshot)picker.CreateSnapshot()).AccentColor, Is.EqualTo(red));
        Assert.That(
            ((KsNumberPickerCellSnapshot)numberPicker.CreateSnapshot()).AccentColor,
            Is.EqualTo(red));
        Assert.That(
            ((KsTimePickerCellSnapshot)timePicker.CreateSnapshot()).AccentColor,
            Is.EqualTo(red));
        Assert.That(
            ((KsDatePickerCellSnapshot)datePicker.CreateSnapshot()).AccentColor,
            Is.EqualTo(red));
    }

    /// <summary>強調色の変更も内容更新として配信される。</summary>
    [Test]
    public void AccentColorChangeIsPublished()
    {
        SwitchCell cell = new();
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        cell.AccentColor = Colors.Red;
        scope.Flush();

        Assert.That(scope.Single<GatewayCall.ReplaceCell>().NewCell, Is.SameAs(cell));
    }

    /// <summary>入力欄のプレースホルダ色は写しへ載り、未指定なら継承の意思のまま運ばれる。</summary>
    [Test]
    public void PlaceholderColorIsCarriedByEntryCell()
    {
        EntryCell specified = new() { PlaceholderColor = Colors.Red };
        EntryCell unspecified = new();

        Assert.That(
            ((KsEntryCellSnapshot)specified.CreateSnapshot()).PlaceholderColor,
            Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(((KsEntryCellSnapshot)unspecified.CreateSnapshot()).PlaceholderColor, Is.Null);
    }

    /// <summary>プレースホルダ色の変更も内容更新として配信される。</summary>
    [Test]
    public void PlaceholderColorChangeIsPublished()
    {
        EntryCell cell = new();
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        cell.PlaceholderColor = Colors.Red;
        scope.Flush();

        Assert.That(scope.Single<GatewayCall.ReplaceCell>().NewCell, Is.SameAs(cell));
    }

    /// <summary>既定のプレースホルダ色は Theme として運ばれ、Cell 個別の指定と混ざらない。</summary>
    [Test]
    public void CellPlaceholderColorIsCarriedByTheme()
    {
        EntryCell cell = new() { PlaceholderColor = Colors.Blue };
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { CellPlaceholderColor = Colors.Red, Root = { section } };

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.CellPlaceholderColor, Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(
            ((KsEntryCellSnapshot)cell.CreateSnapshot()).PlaceholderColor,
            Is.EqualTo(unchecked((int)0xFF0000FF)));
    }

    /// <summary>未指定の既定プレースホルダ色は Theme でも未指定のまま運ばれる。</summary>
    [Test]
    public void UnspecifiedCellPlaceholderColorIsCarriedAsUnspecified()
    {
        SettingsView view = new();

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Last().Theme.CellPlaceholderColor,
            Is.Null);
    }

    /// <summary>表示中の既定プレースホルダ色の変更は Theme 更新として届く。</summary>
    [Test]
    public void CellPlaceholderColorChangeWhileConnectedIsApplied()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.CellPlaceholderColor = Colors.Green;

        Assert.That(
            scope.Single<GatewayCall.SetTheme>().Theme.CellPlaceholderColor,
            Is.EqualTo(unchecked((int)0xFF008000)));
    }

    // ---- 選択面の字と確定ボタンの色 ----

    /// <summary>
    /// 接続前に指定した選択面の 3 つの色は、接続したときに Theme の写しのそれぞれの項目として届く。
    /// </summary>
    [Test]
    public void PickerColorsAreCarriedByTheme()
    {
        SettingsView view = new()
        {
            PickerAccentTextColor = Colors.Red,
            PickerConfirmButtonColor = Colors.Blue,
            AndroidPickerConfirmButtonTextColor = Colors.Green,
        };

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.PickerAccentTextColor, Is.EqualTo(unchecked((int)0xFFFF0000)));
        Assert.That(theme.PickerConfirmButtonColor, Is.EqualTo(unchecked((int)0xFF0000FF)));
        Assert.That(theme.AndroidPickerConfirmButtonTextColor, Is.EqualTo(unchecked((int)0xFF008000)));
    }

    /// <summary>選択面の色の透明度も ARGB のまま運ばれる。</summary>
    [Test]
    public void PickerColorsKeepAlpha()
    {
        SettingsView view = new() { PickerAccentTextColor = Color.FromRgba(0x12, 0x34, 0x56, 0x78) };

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Last().Theme.PickerAccentTextColor,
            Is.EqualTo(0x78123456));
    }

    /// <summary>指定しない選択面の色は Theme でも未指定のまま運ばれる。</summary>
    [Test]
    public void UnspecifiedPickerColorsAreCarriedAsUnspecified()
    {
        SettingsView view = new();

        GatewayScope scope = GatewayScope.Connect(view);

        KsThemeSnapshot theme = scope.All<GatewayCall.SetTheme>().Last().Theme;
        Assert.That(theme.PickerAccentTextColor, Is.Null);
        Assert.That(theme.PickerConfirmButtonColor, Is.Null);
        Assert.That(theme.AndroidPickerConfirmButtonTextColor, Is.Null);
    }

    /// <summary>
    /// 表示中に選択面の色を 1 つだけ変えると、変えた値だけが違う写しが Theme の適用に渡る。
    /// </summary>
    [TestCase(nameof(SettingsView.PickerAccentTextColor))]
    [TestCase(nameof(SettingsView.PickerConfirmButtonColor))]
    [TestCase(nameof(SettingsView.AndroidPickerConfirmButtonTextColor))]
    public void SinglePickerColorChangeWhileConnectedIsApplied(string propertyName)
    {
        SettingsView view = new()
        {
            CellAccentColor = Colors.Black,
            PickerAccentTextColor = Colors.Red,
            PickerConfirmButtonColor = Colors.Blue,
            AndroidPickerConfirmButtonTextColor = Colors.Green,
        };
        GatewayScope scope = GatewayScope.Connect(view);
        KsThemeSnapshot before = scope.All<GatewayCall.SetTheme>().Last().Theme;
        scope.Reset();

        typeof(SettingsView).GetProperty(propertyName)!.SetValue(view, Colors.Yellow);

        KsThemeSnapshot after = scope.Single<GatewayCall.SetTheme>().Theme;
        int yellow = unchecked((int)0xFFFFFF00);
        KsThemeSnapshot expected = propertyName switch
        {
            nameof(SettingsView.PickerAccentTextColor) => before with { PickerAccentTextColor = yellow },
            nameof(SettingsView.PickerConfirmButtonColor) => before with { PickerConfirmButtonColor = yellow },
            _ => before with { AndroidPickerConfirmButtonTextColor = yellow },
        };
        Assert.That(after, Is.EqualTo(expected));
        Assert.That(after, Is.Not.EqualTo(before));
    }

    /// <summary>指定した選択面の色を null に戻すと、未指定の写しが Theme の適用に渡る。</summary>
    [Test]
    public void PickerColorResetToNullIsAppliedAsUnspecified()
    {
        SettingsView view = new() { PickerAccentTextColor = Colors.Red };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.PickerAccentTextColor = null;

        Assert.That(scope.Single<GatewayCall.SetTheme>().Theme.PickerAccentTextColor, Is.Null);
        // 何も指定しない SettingsView と同じ写しに戻っていること。
        Assert.That(scope.Gateway.Theme, Is.EqualTo(new KsThemeSnapshot()));
    }

    // ---- 選択面の取消と確定の文字 ----

    /// <summary>接続前に指定した文字は、空文字も含めて変えずに、接続時の Theme の写しとして届く。</summary>
    [TestCase("やめる", "決める")]
    [TestCase("", "")]
    [TestCase("やめる", null)]
    [TestCase(null, null)]
    public void PickerActionTextsAreCarriedByThemeAsIs(string? cancel, string? confirm)
    {
        SettingsView view = new() { PickerCancelText = cancel, PickerConfirmText = confirm };

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Last().Theme,
            Is.EqualTo(new KsThemeSnapshot { PickerCancelText = cancel, PickerConfirmText = confirm }));
    }

    /// <summary>
    /// 表示中に文字を 1 つだけ変えると、変えた値だけが違う写しが届き、null に戻すと未指定の写しが届く。
    /// </summary>
    [Test]
    public void PickerActionTextChangesWhileConnectedAreApplied()
    {
        SettingsView view = new() { PickerCancelText = "やめる", PickerConfirmText = "決める" };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.PickerCancelText = "Dismiss";
        view.PickerConfirmText = "Apply";
        view.PickerCancelText = null;
        view.PickerConfirmText = null;

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Select(static call => call.Theme),
            Is.EqualTo(new[]
            {
                new KsThemeSnapshot { PickerCancelText = "Dismiss", PickerConfirmText = "決める" },
                new KsThemeSnapshot { PickerCancelText = "Dismiss", PickerConfirmText = "Apply" },
                new KsThemeSnapshot { PickerConfirmText = "Apply" },
                new KsThemeSnapshot(),
            }));
    }

    // ---- Title と ValueText の折り返しの比率 ----

    /// <summary>
    /// 接続前に指定した折り返しの比率は、範囲の外の値と非有限値も含めて、変えずに接続時の Theme の写しとして届く。
    /// </summary>
    [TestCase(0.7)]
    [TestCase(0.0)]
    [TestCase(1.0)]
    [TestCase(-0.5)]
    [TestCase(1.5)]
    [TestCase(double.NaN)]
    [TestCase(double.PositiveInfinity)]
    public void CellTitleWrapRatioIsCarriedByThemeAsIs(double ratio)
    {
        SettingsView view = new() { CellTitleWrapRatio = ratio };

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Last().Theme,
            Is.EqualTo(new KsThemeSnapshot { CellTitleWrapRatio = ratio }));
    }

    /// <summary>指定しない折り返しの比率は Theme でも未指定のまま運ばれる。</summary>
    [Test]
    public void UnspecifiedCellTitleWrapRatioIsCarriedAsUnspecified()
    {
        SettingsView view = new();

        GatewayScope scope = GatewayScope.Connect(view);

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Last().Theme.CellTitleWrapRatio,
            Is.Null);
    }

    /// <summary>
    /// 表示中に折り返しの比率を指定し、別の値に変え、null に戻すと、そのつど変えた値の写しが Theme の適用に渡る。
    /// </summary>
    [Test]
    public void CellTitleWrapRatioChangesWhileConnectedAreApplied()
    {
        SettingsView view = new();
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        view.CellTitleWrapRatio = 0.7;
        view.CellTitleWrapRatio = 0.4;
        view.CellTitleWrapRatio = null;

        Assert.That(
            scope.All<GatewayCall.SetTheme>().Select(static call => call.Theme),
            Is.EqualTo(new[]
            {
                new KsThemeSnapshot { CellTitleWrapRatio = 0.7 },
                new KsThemeSnapshot { CellTitleWrapRatio = 0.4 },
                new KsThemeSnapshot(),
            }));
    }

    // ---- 表示中の色プロパティの変更 ----

    /// <summary>表示中に設定したタイトル色は、その Cell だけの置き換えとして色ごと届く。</summary>
    [Test]
    public void TitleColorChangeWhileConnectedIsDeliveredAsCellReplacement()
    {
        LabelCell cell = new() { Title = "label" };
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();
        string cellId = view.Controller.FindCellId(cell)!;

        cell.TitleColor = Colors.Red;
        scope.Flush();

        GatewayCall.ReplaceCell call = scope.Single<GatewayCall.ReplaceCell>();
        Assert.That(call.CellId, Is.EqualTo(cellId));
        Assert.That(call.Snapshot.Style!.TitleColor, Is.EqualTo(KsWireValues.Color(Colors.Red)));
        Assert.That(scope.All<GatewayCall.ReplaceCells>(), Is.Empty);
    }

    /// <summary>タイトル色を未指定へ戻すと、継承だけを意味する内容として届く。</summary>
    [Test]
    public void ClearedTitleColorIsDeliveredAsUnspecified()
    {
        LabelCell cell = new() { Title = "label", TitleColor = Colors.Red };
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        cell.TitleColor = null;
        scope.Flush();

        // 他に指定が無いので、写しの style そのものが作られない (= 全項目が未指定)。
        Assert.That(scope.Single<GatewayCall.ReplaceCell>().Snapshot.Style, Is.Null);
    }

    /// <summary>表示中に設定した Cell 固有色も、それぞれの Cell の置き換えとして色ごと届く。</summary>
    [Test]
    public void CellSpecificColorChangeWhileConnectedIsDeliveredAsCellReplacement()
    {
        SwitchCell switchCell = new();
        EntryCell entry = new();
        DatePickerCell datePicker = new();
        Section section = new() { Cells = { switchCell, entry, datePicker } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view).Reset();

        switchCell.AccentColor = Colors.Red;
        entry.PlaceholderColor = Colors.Blue;
        datePicker.AndroidButtonColor = Colors.Green;
        scope.Flush();

        IReadOnlyList<GatewayCall.CellUpdate> updates = scope.Single<GatewayCall.ReplaceCells>().Updates;
        Assert.That(
            updates.Select(update => update.CellId),
            Is.EqualTo(new[]
            {
                view.Controller.FindCellId(switchCell)!,
                view.Controller.FindCellId(entry)!,
                view.Controller.FindCellId(datePicker)!,
            }));
        Assert.That(
            ((KsSwitchCellSnapshot)updates[0].Snapshot).AccentColor,
            Is.EqualTo(KsWireValues.Color(Colors.Red)));
        Assert.That(
            ((KsEntryCellSnapshot)updates[1].Snapshot).PlaceholderColor,
            Is.EqualTo(KsWireValues.Color(Colors.Blue)));
        Assert.That(
            ((KsDatePickerCellSnapshot)updates[2].Snapshot).AndroidButtonColor,
            Is.EqualTo(KsWireValues.Color(Colors.Green)));
    }

    /// <summary>CustomCell のテキスト系の色は配信を起こさず、行の背景色だけが届く。</summary>
    [Test]
    public void CustomCellTextStyleChangeIsNotDeliveredButRowStyleIs()
    {
        CustomCell cell = new() { Content = new Label() };
        Section section = new() { Cells = { cell } };
        SettingsView view = new() { Root = { section } };
        GatewayScope scope = GatewayScope.Connect(view);
        scope.Reset();

        cell.TitleColor = Colors.Red;
        scope.Flush();

        Assert.That(scope.Calls, Is.Empty);

        cell.BackgroundColor = Colors.Blue;
        scope.Flush();

        Assert.That(
            scope.Single<GatewayCall.ReplaceCell>().Snapshot.Style!.BackgroundColor,
            Is.EqualTo(KsWireValues.Color(Colors.Blue)));
    }
}
