using System;
using System.Collections;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using System.Windows.Input;
using KsSettingsView.Internals;
using Microsoft.Maui.Controls;
using Microsoft.Maui.Graphics;

namespace KsSettingsView;

/// <summary>
/// Native の設定画面を MAUI のビューとして配置するコントロール。
/// </summary>
/// <remarks>
/// <see cref="Root"/> が content property であり、XAML では SettingsView の直下に Section を並べる。
/// <see cref="Root"/> / <see cref="Section.Cells"/> への操作と、Section / Cell のプロパティ変更は
/// UI スレッドから行う (呼び出し側契約であり、facade はスレッド marshal を行わない)。
/// 同じ Section / Cell インスタンスを複数箇所へ配置することはできない。
/// </remarks>
[ContentProperty(nameof(Root))]
public class SettingsView : View
{
    /// <summary><see cref="Root"/> のバッキングプロパティ。</summary>
    /// <remarks>
    /// 既定値は SettingsView ごとに新しい <see cref="SettingsRoot"/> を作る。BindableProperty の
    /// 既定値は型で共有されるため、可変コレクションは defaultValueCreator で用意する。
    /// </remarks>
    public static readonly BindableProperty RootProperty = BindableProperty.Create(
        nameof(Root),
        typeof(IList<Section>),
        typeof(SettingsView),
        defaultValueCreator: static _ => new SettingsRoot(),
        propertyChanged: static (bindable, _, newValue) =>
        {
            SettingsView view = (SettingsView)bindable;

            // 論理上の所有を先に確定させてから変換経路へ渡す。他所に所有された Section の
            // 差し込みは、表示を作り直す前にここで弾ける。
            view.SectionOwnership.OnTargetChanged();
            view.Controller.SetRootCollection(newValue as IList<Section>);
            view.SectionBinder.OnTargetChanged();
        });

    /// <summary><see cref="RootHeaderText"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty RootHeaderTextProperty = BindableProperty.Create(
        nameof(RootHeaderText),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).Controller
                .SetRootAccessoryText(KsAccessoryTarget.RootHeader, (string?)newValue));

    /// <summary><see cref="RootFooterText"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty RootFooterTextProperty = BindableProperty.Create(
        nameof(RootFooterText),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).Controller
                .SetRootAccessoryText(KsAccessoryTarget.RootFooter, (string?)newValue));

    /// <summary><see cref="RootHeaderView"/> のバッキングプロパティ。</summary>
    /// <remarks>
    /// 値を確定させる前に多重配置を検査する。値の確定はそれまで置かれていた View の置き場所を
    /// 先に動かしてしまい、後から見つけた多重配置を元へ戻せないため。検査を通った後の置き場所と
    /// 論理上の所有の確定は、変更通知を受けた変換経路が行う。
    /// 検査の失敗は validateValue の false 返却ではなく <see cref="InvalidOperationException"/> の
    /// 送出で表す。false を返すと BindableProperty 側が ArgumentException に変換してしまい、
    /// 多重配置が公開契約どおりの例外型で観測できなくなるため (maui/ADR-0022)。
    /// </remarks>
    public static readonly BindableProperty RootHeaderViewProperty = BindableProperty.Create(
        nameof(RootHeaderView),
        typeof(View),
        typeof(SettingsView),
        default(View),
        validateValue: static (bindable, value) =>
        {
            ((SettingsView)bindable).Controller
                .EnsureRootAccessoryViewCanBePlaced(KsAccessoryTarget.RootHeader, value as View);
            return true;
        },
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).Controller
                .SetRootAccessoryView(KsAccessoryTarget.RootHeader, newValue as View));

    /// <summary><see cref="RootFooterView"/> のバッキングプロパティ。</summary>
    /// <remarks>検査と置き場所の確定の扱いは <see cref="RootHeaderViewProperty"/> と同じ。</remarks>
    public static readonly BindableProperty RootFooterViewProperty = BindableProperty.Create(
        nameof(RootFooterView),
        typeof(View),
        typeof(SettingsView),
        default(View),
        validateValue: static (bindable, value) =>
        {
            ((SettingsView)bindable).Controller
                .EnsureRootAccessoryViewCanBePlaced(KsAccessoryTarget.RootFooter, value as View);
            return true;
        },
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).Controller
                .SetRootAccessoryView(KsAccessoryTarget.RootFooter, newValue as View));

    /// <summary><see cref="ItemsSource"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty ItemsSourceProperty = BindableProperty.Create(
        nameof(ItemsSource),
        typeof(IEnumerable),
        typeof(SettingsView),
        default(IEnumerable),
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).SectionBinder.SetItemsSource(newValue as IEnumerable));

    /// <summary><see cref="ItemTemplate"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty ItemTemplateProperty = BindableProperty.Create(
        nameof(ItemTemplate),
        typeof(DataTemplate),
        typeof(SettingsView),
        default(DataTemplate),
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).SectionBinder.SetItemTemplate(newValue as DataTemplate));

    /// <summary><see cref="TemplateStartIndex"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty TemplateStartIndexProperty = BindableProperty.Create(
        nameof(TemplateStartIndex),
        typeof(int),
        typeof(SettingsView),
        0,
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).SectionBinder.SetTemplateStartIndex((int)newValue));

    /// <summary><see cref="ListStyle"/> のバッキングプロパティ。</summary>
    /// <remarks>
    /// 既定スタイルとは別経路で運ぶため、変更は <see cref="ApplyTheme"/> ではなく変換経路の
    /// スタイル設定を呼ぶ (maui/ADR-0023)。
    /// </remarks>
    public static readonly BindableProperty ListStyleProperty = BindableProperty.Create(
        nameof(ListStyle),
        typeof(SettingsViewStyle),
        typeof(SettingsView),
        SettingsViewStyle.Classic,
        propertyChanged: static (bindable, _, newValue) =>
            ((SettingsView)bindable).Controller.SetStyle((SettingsViewStyle)newValue));

    /// <summary><see cref="SeparatorColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty SeparatorColorProperty = BindableProperty.Create(
        nameof(SeparatorColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="SelectedColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty SelectedColorProperty = BindableProperty.Create(
        nameof(SelectedColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellBackgroundColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellBackgroundColorProperty = BindableProperty.Create(
        nameof(CellBackgroundColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellAccentColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellAccentColorProperty = BindableProperty.Create(
        nameof(CellAccentColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="DisabledTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty DisabledTextColorProperty = BindableProperty.Create(
        nameof(DisabledTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="ScrollIndicatorVisible"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty ScrollIndicatorVisibleProperty = BindableProperty.Create(
        nameof(ScrollIndicatorVisible),
        typeof(bool?),
        typeof(SettingsView),
        default(bool?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="RowHeight"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty RowHeightProperty = BindableProperty.Create(
        nameof(RowHeight),
        typeof(int?),
        typeof(SettingsView),
        default(int?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HasUnevenRows"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HasUnevenRowsProperty = BindableProperty.Create(
        nameof(HasUnevenRows),
        typeof(bool?),
        typeof(SettingsView),
        default(bool?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderTextColorProperty = BindableProperty.Create(
        nameof(HeaderTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderBackgroundColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderBackgroundColorProperty = BindableProperty.Create(
        nameof(HeaderBackgroundColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderFontFamilyProperty = BindableProperty.Create(
        nameof(HeaderFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderFontSizeProperty = BindableProperty.Create(
        nameof(HeaderFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderFontAttributesProperty = BindableProperty.Create(
        nameof(HeaderFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="HeaderHeight"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty HeaderHeightProperty = BindableProperty.Create(
        nameof(HeaderHeight),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="FooterTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty FooterTextColorProperty = BindableProperty.Create(
        nameof(FooterTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="FooterBackgroundColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty FooterBackgroundColorProperty = BindableProperty.Create(
        nameof(FooterBackgroundColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="FooterFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty FooterFontFamilyProperty = BindableProperty.Create(
        nameof(FooterFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="FooterFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty FooterFontSizeProperty = BindableProperty.Create(
        nameof(FooterFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="FooterFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty FooterFontAttributesProperty = BindableProperty.Create(
        nameof(FooterFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellTitleColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellTitleColorProperty = BindableProperty.Create(
        nameof(CellTitleColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellTitleFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellTitleFontFamilyProperty = BindableProperty.Create(
        nameof(CellTitleFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellTitleFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellTitleFontSizeProperty = BindableProperty.Create(
        nameof(CellTitleFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellTitleFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellTitleFontAttributesProperty = BindableProperty.Create(
        nameof(CellTitleFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellValueTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellValueTextColorProperty = BindableProperty.Create(
        nameof(CellValueTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellValueTextFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellValueTextFontFamilyProperty = BindableProperty.Create(
        nameof(CellValueTextFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellValueTextFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellValueTextFontSizeProperty = BindableProperty.Create(
        nameof(CellValueTextFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellValueTextFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellValueTextFontAttributesProperty = BindableProperty.Create(
        nameof(CellValueTextFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellDescriptionColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellDescriptionColorProperty = BindableProperty.Create(
        nameof(CellDescriptionColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellDescriptionFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellDescriptionFontFamilyProperty = BindableProperty.Create(
        nameof(CellDescriptionFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellDescriptionFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellDescriptionFontSizeProperty = BindableProperty.Create(
        nameof(CellDescriptionFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellDescriptionFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellDescriptionFontAttributesProperty = BindableProperty.Create(
        nameof(CellDescriptionFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellHintTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellHintTextColorProperty = BindableProperty.Create(
        nameof(CellHintTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellHintFontFamily"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellHintFontFamilyProperty = BindableProperty.Create(
        nameof(CellHintFontFamily),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellHintFontSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellHintFontSizeProperty = BindableProperty.Create(
        nameof(CellHintFontSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellHintFontAttributes"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellHintFontAttributesProperty = BindableProperty.Create(
        nameof(CellHintFontAttributes),
        typeof(FontAttributes?),
        typeof(SettingsView),
        default(FontAttributes?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellPlaceholderColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellPlaceholderColorProperty = BindableProperty.Create(
        nameof(CellPlaceholderColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellIconSize"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellIconSizeProperty = BindableProperty.Create(
        nameof(CellIconSize),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellIconRadius"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty CellIconRadiusProperty = BindableProperty.Create(
        nameof(CellIconRadius),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="CellTitleWrapRatio"/> のバッキングプロパティ。</summary>
    /// <remarks>値の検証は行わない。範囲の外の値や NaN の扱いは Native の描画時に決まる。</remarks>
    public static readonly BindableProperty CellTitleWrapRatioProperty = BindableProperty.Create(
        nameof(CellTitleWrapRatio),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="SectionMargin"/> のバッキングプロパティ。</summary>
    /// <remarks>
    /// 値の検証は行わない。負の成分や過大な値の正規化は Native の描画時に行われる。
    /// </remarks>
    public static readonly BindableProperty SectionMarginProperty = BindableProperty.Create(
        nameof(SectionMargin),
        typeof(Thickness?),
        typeof(SettingsView),
        default(Thickness?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="SectionCornerRadius"/> のバッキングプロパティ。</summary>
    /// <remarks>値の検証は行わない。箱の寸法に対する clamp は Native の描画時に行われる。</remarks>
    public static readonly BindableProperty SectionCornerRadiusProperty = BindableProperty.Create(
        nameof(SectionCornerRadius),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="SectionBorderWidth"/> のバッキングプロパティ。</summary>
    /// <remarks>値の検証は行わない。負値の正規化は Native の描画時に行われる。</remarks>
    public static readonly BindableProperty SectionBorderWidthProperty = BindableProperty.Create(
        nameof(SectionBorderWidth),
        typeof(double?),
        typeof(SettingsView),
        default(double?),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="SectionBorderColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty SectionBorderColorProperty = BindableProperty.Create(
        nameof(SectionBorderColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="PickerAccentTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty PickerAccentTextColorProperty = BindableProperty.Create(
        nameof(PickerAccentTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="PickerConfirmButtonColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty PickerConfirmButtonColorProperty = BindableProperty.Create(
        nameof(PickerConfirmButtonColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="AndroidPickerConfirmButtonTextColor"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty AndroidPickerConfirmButtonTextColorProperty = BindableProperty.Create(
        nameof(AndroidPickerConfirmButtonTextColor),
        typeof(Color),
        typeof(SettingsView),
        default(Color),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="PickerCancelText"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty PickerCancelTextProperty = BindableProperty.Create(
        nameof(PickerCancelText),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="PickerConfirmText"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty PickerConfirmTextProperty = BindableProperty.Create(
        nameof(PickerConfirmText),
        typeof(string),
        typeof(SettingsView),
        default(string),
        propertyChanged: static (bindable, _, _) => ((SettingsView)bindable).ApplyTheme());

    /// <summary><see cref="ScrollController"/> のバッキングプロパティ。</summary>
    /// <remarks>
    /// 値は SettingsView ごとに 1 つ、自身が作った実体に固定する。既定の向きを OneWayToSource に
    /// して、Binding で ViewModel へ渡す。外から別の値を代入されても自身の実体へ戻す。
    /// </remarks>
    public static readonly BindableProperty ScrollControllerProperty = BindableProperty.Create(
        nameof(ScrollController),
        typeof(IScrollController),
        typeof(SettingsView),
        defaultBindingMode: BindingMode.OneWayToSource,
        // 実体を公開せず差し替えも受けない形は maui/ADR-0029。
        coerceValue: static (bindable, _) => ((SettingsView)bindable).OwnScrollController,
        defaultValueCreator: static bindable => ((SettingsView)bindable).OwnScrollController);

    /// <summary><see cref="ScrollControllerReadyCommand"/> のバッキングプロパティ。</summary>
    public static readonly BindableProperty ScrollControllerReadyCommandProperty = BindableProperty.Create(
        nameof(ScrollControllerReadyCommand),
        typeof(ICommand),
        typeof(SettingsView),
        default(ICommand));

    private KsSettingsController? _controller;
    private KsSettingsScrollController? _scrollController;
    private KsItemsSourceBinder<Section>? _sectionBinder;
    private KsLogicalChildOwnership<Section>? _sectionOwnership;

    /// <summary>空の SettingsView を作る。</summary>
    public SettingsView()
    {
        SectionOwnership.OnTargetChanged();
        Controller.SetRootCollection(Root);
    }

    /// <summary>設定画面を構成する Section 群。</summary>
    public IList<Section> Root
    {
        get => (IList<Section>)GetValue(RootProperty);
        set => SetValue(RootProperty, value);
    }

    /// <summary>設定画面全体の先頭に表示するヘッダテキスト。null でヘッダなし。</summary>
    public string? RootHeaderText
    {
        get => (string?)GetValue(RootHeaderTextProperty);
        set => SetValue(RootHeaderTextProperty, value);
    }

    /// <summary>設定画面全体の末尾に表示するフッタテキスト。null でフッタなし。</summary>
    public string? RootFooterText
    {
        get => (string?)GetValue(RootFooterTextProperty);
        set => SetValue(RootFooterTextProperty, value);
    }

    /// <summary>設定画面全体の先頭に表示するヘッダの View。null で View 指定なし。</summary>
    /// <remarks>
    /// 設定されている間は <see cref="RootHeaderText"/> より優先して表示される。null に戻すと
    /// <see cref="RootHeaderText"/> の表示へ戻る。この View は SettingsView の BindingContext を
    /// 継承する。
    /// </remarks>
    public View? RootHeaderView
    {
        get => (View?)GetValue(RootHeaderViewProperty);
        set => SetValue(RootHeaderViewProperty, value);
    }

    /// <summary>設定画面全体の末尾に表示するフッタの View。null で View 指定なし。</summary>
    /// <remarks>
    /// 設定されている間は <see cref="RootFooterText"/> より優先して表示される。null に戻すと
    /// <see cref="RootFooterText"/> の表示へ戻る。この View は SettingsView の BindingContext を
    /// 継承する。
    /// </remarks>
    public View? RootFooterView
    {
        get => (View?)GetValue(RootFooterViewProperty);
        set => SetValue(RootFooterViewProperty, value);
    }

    /// <summary>
    /// <see cref="ItemTemplate"/> から Section を生成する元になる items。
    /// </summary>
    /// <remarks>
    /// <see cref="ItemTemplate"/> が未設定の間は生成しない。実体が
    /// <see cref="System.Collections.Specialized.INotifyCollectionChanged"/> のときは
    /// items の増減が生成済みの Section へ反映される。null にすると生成分だけを取り除き、
    /// 手動で追加した Section は残す。
    /// </remarks>
    public IEnumerable? ItemsSource
    {
        get => (IEnumerable?)GetValue(ItemsSourceProperty);
        set => SetValue(ItemsSourceProperty, value);
    }

    /// <summary>items 1 件から Section を作るテンプレート。</summary>
    /// <remarks>生成された Section の BindingContext は対応する item になる。</remarks>
    public DataTemplate? ItemTemplate
    {
        get => (DataTemplate?)GetValue(ItemTemplateProperty);
        set => SetValue(ItemTemplateProperty, value);
    }

    /// <summary>生成した Section を <see cref="Root"/> のどこから並べ始めるか。</summary>
    public int TemplateStartIndex
    {
        get => (int)GetValue(TemplateStartIndexProperty);
        set => SetValue(TemplateStartIndexProperty, value);
    }

    /// <summary>設定画面の見た目スタイル。既定は <see cref="SettingsViewStyle.Classic"/>。</summary>
    /// <remarks>
    /// 切り替えると Section の装飾と区切り線の規則が変わる。設定内容と Cell の値、Section / Cell の
    /// identity は変化しない。箱の余白・角丸・ボーダーは <see cref="SectionMargin"/> をはじめとする
    /// Section 装飾のプロパティで調整する。
    /// </remarks>
    public SettingsViewStyle ListStyle
    {
        get => (SettingsViewStyle)GetValue(ListStyleProperty);
        set => SetValue(ListStyleProperty, value);
    }

    /// <summary>行の区切り線の色。null で Native 既定。</summary>
    public Color? SeparatorColor
    {
        get => (Color?)GetValue(SeparatorColorProperty);
        set => SetValue(SeparatorColorProperty, value);
    }

    /// <summary>行を選択したときの背景色。null で Native 既定。</summary>
    public Color? SelectedColor
    {
        get => (Color?)GetValue(SelectedColorProperty);
        set => SetValue(SelectedColorProperty, value);
    }

    /// <summary>Cell の既定背景色。null で Native 既定。</summary>
    public Color? CellBackgroundColor
    {
        get => (Color?)GetValue(CellBackgroundColorProperty);
        set => SetValue(CellBackgroundColorProperty, value);
    }

    /// <summary>スイッチ・チェック・選択印などの既定の強調色。null で Native 既定。</summary>
    public Color? CellAccentColor
    {
        get => (Color?)GetValue(CellAccentColorProperty);
        set => SetValue(CellAccentColorProperty, value);
    }

    /// <summary>無効な行のテキスト色。null で Native 既定。</summary>
    public Color? DisabledTextColor
    {
        get => (Color?)GetValue(DisabledTextColorProperty);
        set => SetValue(DisabledTextColorProperty, value);
    }

    /// <summary>スクロールインジケータを表示するかどうか。null で Native 既定。</summary>
    public bool? ScrollIndicatorVisible
    {
        get => (bool?)GetValue(ScrollIndicatorVisibleProperty);
        set => SetValue(ScrollIndicatorVisibleProperty, value);
    }

    /// <summary>行の高さの基準値。null で Native 既定。</summary>
    public int? RowHeight
    {
        get => (int?)GetValue(RowHeightProperty);
        set => SetValue(RowHeightProperty, value);
    }

    /// <summary>行ごとに高さを変えるかどうか。null で Native 既定。</summary>
    public bool? HasUnevenRows
    {
        get => (bool?)GetValue(HasUnevenRowsProperty);
        set => SetValue(HasUnevenRowsProperty, value);
    }

    /// <summary>Section ヘッダのテキスト色。null で Native 既定。</summary>
    public Color? HeaderTextColor
    {
        get => (Color?)GetValue(HeaderTextColorProperty);
        set => SetValue(HeaderTextColorProperty, value);
    }

    /// <summary>Section ヘッダの背景色。null で Native 既定。</summary>
    public Color? HeaderBackgroundColor
    {
        get => (Color?)GetValue(HeaderBackgroundColorProperty);
        set => SetValue(HeaderBackgroundColorProperty, value);
    }

    /// <summary>Section ヘッダのフォントファミリ。null で Native 既定。</summary>
    public string? HeaderFontFamily
    {
        get => (string?)GetValue(HeaderFontFamilyProperty);
        set => SetValue(HeaderFontFamilyProperty, value);
    }

    /// <summary>Section ヘッダのフォントサイズ。null で Native 既定。</summary>
    public double? HeaderFontSize
    {
        get => (double?)GetValue(HeaderFontSizeProperty);
        set => SetValue(HeaderFontSizeProperty, value);
    }

    /// <summary>Section ヘッダの太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? HeaderFontAttributes
    {
        get => (FontAttributes?)GetValue(HeaderFontAttributesProperty);
        set => SetValue(HeaderFontAttributesProperty, value);
    }

    /// <summary>Section ヘッダの既定高さ。null で Native 既定。</summary>
    public double? HeaderHeight
    {
        get => (double?)GetValue(HeaderHeightProperty);
        set => SetValue(HeaderHeightProperty, value);
    }

    /// <summary>Section フッタのテキスト色。null で Native 既定。</summary>
    public Color? FooterTextColor
    {
        get => (Color?)GetValue(FooterTextColorProperty);
        set => SetValue(FooterTextColorProperty, value);
    }

    /// <summary>Section フッタの背景色。null で Native 既定。</summary>
    public Color? FooterBackgroundColor
    {
        get => (Color?)GetValue(FooterBackgroundColorProperty);
        set => SetValue(FooterBackgroundColorProperty, value);
    }

    /// <summary>Section フッタのフォントファミリ。null で Native 既定。</summary>
    public string? FooterFontFamily
    {
        get => (string?)GetValue(FooterFontFamilyProperty);
        set => SetValue(FooterFontFamilyProperty, value);
    }

    /// <summary>Section フッタのフォントサイズ。null で Native 既定。</summary>
    public double? FooterFontSize
    {
        get => (double?)GetValue(FooterFontSizeProperty);
        set => SetValue(FooterFontSizeProperty, value);
    }

    /// <summary>Section フッタの太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? FooterFontAttributes
    {
        get => (FontAttributes?)GetValue(FooterFontAttributesProperty);
        set => SetValue(FooterFontAttributesProperty, value);
    }

    /// <summary>Cell タイトルの既定色。null で Native 既定。</summary>
    public Color? CellTitleColor
    {
        get => (Color?)GetValue(CellTitleColorProperty);
        set => SetValue(CellTitleColorProperty, value);
    }

    /// <summary>Cell タイトルの既定フォントファミリ。null で Native 既定。</summary>
    public string? CellTitleFontFamily
    {
        get => (string?)GetValue(CellTitleFontFamilyProperty);
        set => SetValue(CellTitleFontFamilyProperty, value);
    }

    /// <summary>Cell タイトルの既定フォントサイズ。null で Native 既定。</summary>
    public double? CellTitleFontSize
    {
        get => (double?)GetValue(CellTitleFontSizeProperty);
        set => SetValue(CellTitleFontSizeProperty, value);
    }

    /// <summary>Cell タイトルの既定の太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? CellTitleFontAttributes
    {
        get => (FontAttributes?)GetValue(CellTitleFontAttributesProperty);
        set => SetValue(CellTitleFontAttributesProperty, value);
    }

    /// <summary>値テキストの既定色。null で Cell タイトルの既定色を継承。</summary>
    public Color? CellValueTextColor
    {
        get => (Color?)GetValue(CellValueTextColorProperty);
        set => SetValue(CellValueTextColorProperty, value);
    }

    /// <summary>値テキストの既定フォントファミリ。null で Native 既定。</summary>
    public string? CellValueTextFontFamily
    {
        get => (string?)GetValue(CellValueTextFontFamilyProperty);
        set => SetValue(CellValueTextFontFamilyProperty, value);
    }

    /// <summary>値テキストの既定フォントサイズ。null で Native 既定。</summary>
    public double? CellValueTextFontSize
    {
        get => (double?)GetValue(CellValueTextFontSizeProperty);
        set => SetValue(CellValueTextFontSizeProperty, value);
    }

    /// <summary>値テキストの既定の太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? CellValueTextFontAttributes
    {
        get => (FontAttributes?)GetValue(CellValueTextFontAttributesProperty);
        set => SetValue(CellValueTextFontAttributesProperty, value);
    }

    /// <summary>説明文の既定色。null で Native 既定。</summary>
    public Color? CellDescriptionColor
    {
        get => (Color?)GetValue(CellDescriptionColorProperty);
        set => SetValue(CellDescriptionColorProperty, value);
    }

    /// <summary>説明文の既定フォントファミリ。null で Native 既定。</summary>
    public string? CellDescriptionFontFamily
    {
        get => (string?)GetValue(CellDescriptionFontFamilyProperty);
        set => SetValue(CellDescriptionFontFamilyProperty, value);
    }

    /// <summary>説明文の既定フォントサイズ。null で Native 既定。</summary>
    public double? CellDescriptionFontSize
    {
        get => (double?)GetValue(CellDescriptionFontSizeProperty);
        set => SetValue(CellDescriptionFontSizeProperty, value);
    }

    /// <summary>説明文の既定の太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? CellDescriptionFontAttributes
    {
        get => (FontAttributes?)GetValue(CellDescriptionFontAttributesProperty);
        set => SetValue(CellDescriptionFontAttributesProperty, value);
    }

    /// <summary>ヒントテキストの既定色。null で既定の強調色を継承。</summary>
    public Color? CellHintTextColor
    {
        get => (Color?)GetValue(CellHintTextColorProperty);
        set => SetValue(CellHintTextColorProperty, value);
    }

    /// <summary>ヒントテキストの既定フォントファミリ。null で Native 既定。</summary>
    public string? CellHintFontFamily
    {
        get => (string?)GetValue(CellHintFontFamilyProperty);
        set => SetValue(CellHintFontFamilyProperty, value);
    }

    /// <summary>ヒントテキストの既定フォントサイズ。null で Native 既定。</summary>
    public double? CellHintFontSize
    {
        get => (double?)GetValue(CellHintFontSizeProperty);
        set => SetValue(CellHintFontSizeProperty, value);
    }

    /// <summary>ヒントテキストの既定の太字・斜体の指定。null で Native 既定。</summary>
    public FontAttributes? CellHintFontAttributes
    {
        get => (FontAttributes?)GetValue(CellHintFontAttributesProperty);
        set => SetValue(CellHintFontAttributesProperty, value);
    }

    /// <summary>EntryCell のプレースホルダの既定文字色。null で Native 既定。</summary>
    public Color? CellPlaceholderColor
    {
        get => (Color?)GetValue(CellPlaceholderColorProperty);
        set => SetValue(CellPlaceholderColorProperty, value);
    }

    /// <summary>アイコンの既定表示サイズ。null で Native 既定。</summary>
    public double? CellIconSize
    {
        get => (double?)GetValue(CellIconSizeProperty);
        set => SetValue(CellIconSizeProperty, value);
    }

    /// <summary>アイコンの既定角丸半径。null で Native 既定。</summary>
    public double? CellIconRadius
    {
        get => (double?)GetValue(CellIconRadiusProperty);
        set => SetValue(CellIconRadiusProperty, value);
    }

    /// <summary>
    /// Title と ValueText が 1 行に並ばない行で、Title に割り当てる幅の比率 (0〜1)。null で指定なし。
    /// </summary>
    /// <remarks>
    /// <para>
    /// 指定すると、Title も ValueText も省略せずに折り返す。null のときは、どちらも 1 行で描き、
    /// 収まらない分は末尾を省略する。指定したときの幅の使い方は行によって変わる。
    /// </para>
    /// <list type="bullet">
    /// <item><description>
    /// Title と ValueText が 1 行に並ぶ行: 比率を使わず、null のときと同じに並べる。
    /// </description></item>
    /// <item><description>
    /// 並ばない行: アイコンと、スイッチや矢印などを除いた幅を、比率で Title と ValueText に分ける。
    /// 片方が使い切らない幅は、もう片方が使う。
    /// </description></item>
    /// <item><description>
    /// ValueText を持たない行 (空文字を含む): 比率の値に関わらず、スイッチや矢印などの手前まで
    /// 全部の幅を Title が使う。
    /// </description></item>
    /// <item><description>
    /// <see cref="EntryCell"/>: 比率は Title の幅の上限になり、残りの幅を入力欄が使う。入力欄は折り返さない。
    /// </description></item>
    /// </list>
    /// <para>
    /// 描画には 0.1〜0.9 に丸めた値を使う。0 や 1 を指定しても、Title と値のどちらも消えない。
    /// NaN と無限大は指定なしとして扱う。
    /// </para>
    /// <para>
    /// <see cref="HasUnevenRows"/> が true なら、行は折り返した文字が全部見える高さに伸びる。false の
    /// 固定の高さでは、折り返しても行は伸びないので、収まる高さを <see cref="RowHeight"/> に指定する。
    /// <see cref="CustomCell"/> には効かない。
    /// </para>
    /// </remarks>
    public double? CellTitleWrapRatio
    {
        get => (double?)GetValue(CellTitleWrapRatioProperty);
        set => SetValue(CellTitleWrapRatioProperty, value);
    }

    /// <summary>
    /// Section (ヘッダ・Cell の箱・フッタを一体とした表示単位) の外側余白。null で Native 既定。
    /// </summary>
    /// <remarks>
    /// <see cref="Thickness.Left"/> / <see cref="Thickness.Right"/> は物理的な左右ではなく論理方向
    /// (leading / trailing) として解釈する — 右から左へ書く言語環境では
    /// <see cref="Thickness.Left"/> の値が画面右側に現れる。左右の解決は Native の方向解決機構が
    /// 行い、SettingsView は <see cref="VisualElement.FlowDirection"/> を参照しない (maui/ADR-0024)。
    /// <see cref="SettingsViewStyle.Classic"/> では Section の境界を全幅に保つため上下成分だけが
    /// 適用され、左右成分は無視される。値そのものはスタイルによらず Native へ渡される。
    /// 隣り合う Section の間隔は、前の Section の下成分と次の Section の上成分の合計になる。
    /// 負の成分は Native の描画時に 0 として扱われる。
    /// 型が nullable な <see cref="Thickness"/> のため XAML の型変換は自動では解決されない。
    /// 属性記法 (<c>SectionMargin="16,22,16,0"</c>) を通すために型変換器を明示している。
    /// </remarks>
    [System.ComponentModel.TypeConverter(typeof(Microsoft.Maui.Converters.ThicknessTypeConverter))]
    public Thickness? SectionMargin
    {
        get => (Thickness?)GetValue(SectionMarginProperty);
        set => SetValue(SectionMarginProperty, value);
    }

    /// <summary>
    /// <see cref="SettingsViewStyle.Modern"/> の Section の箱の角丸半径。null で Native 既定。
    /// </summary>
    /// <remarks>箱の寸法に対して大きすぎる値は Native の描画時に幾何的に許される値へ抑えられる。</remarks>
    public double? SectionCornerRadius
    {
        get => (double?)GetValue(SectionCornerRadiusProperty);
        set => SetValue(SectionCornerRadiusProperty, value);
    }

    /// <summary>
    /// <see cref="SettingsViewStyle.Modern"/> の Section の箱のボーダー幅。null で Native 既定
    /// (ボーダーなし)。
    /// </summary>
    public double? SectionBorderWidth
    {
        get => (double?)GetValue(SectionBorderWidthProperty);
        set => SetValue(SectionBorderWidthProperty, value);
    }

    /// <summary>
    /// <see cref="SettingsViewStyle.Modern"/> の Section の箱のボーダー色。null で Native 既定
    /// (透明)。
    /// </summary>
    public Color? SectionBorderColor
    {
        get => (Color?)GetValue(SectionBorderColorProperty);
        set => SetValue(SectionBorderColorProperty, value);
    }

    /// <summary>
    /// PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面で、地に直接載る操作と
    /// 強調の文字色。null で指定なし。
    /// </summary>
    /// <remarks>
    /// 取消・「今日」・文字だけで描く確定 (iOS 25 以前の完了と iOS のカレンダー形式の完了と、Info.plist の
    /// <c>UIDesignRequiresCompatibility</c> を true にしたアプリの iOS 26 の完了を含む)・
    /// Android のホイールで選択中の行・カレンダーの「今年」などの文字に効き、Cell の AccentColor と
    /// <see cref="CellAccentColor"/> より優先する。Android のホイール形式の DatePickerCell の取消の文字では、
    /// <see cref="DatePickerCell.AndroidButtonColor"/> がこのプロパティより優先する。null のときは、
    /// 指定しないときの色 (多くの部位は強調色) で描く。選択の印・ホイールの帯・カレンダーの選択日の
    /// 塗りなど、文字以外の強調表示は強調色のまま変わらない。Android のカレンダーの年の一覧で、今年が
    /// 選択中の年でもあるときは、このプロパティを指定しても選択中の年の文字の色 (強調色の塗りの上の
    /// 黒か白) で描かれる。値を変えると、そのあとに開いた選択面から新しい色で描かれる。
    /// </remarks>
    public Color? PickerAccentTextColor
    {
        get => (Color?)GetValue(PickerAccentTextColorProperty);
        set => SetValue(PickerAccentTextColorProperty, value);
    }

    /// <summary>
    /// PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面で、塗りで描く確定ボタンの
    /// 塗りの色。null で指定なし。
    /// </summary>
    /// <remarks>
    /// Android のシート型の確定と、iOS 26 以降の PickerCell とホイールの完了 (塗りの丸) に効き、Cell の
    /// AccentColor と <see cref="CellAccentColor"/> より優先する。iOS 25 以前の完了と iOS のカレンダー形式の
    /// 完了は文字だけで描くため、このプロパティではなく <see cref="PickerAccentTextColor"/> が効く。
    /// Info.plist の <c>UIDesignRequiresCompatibility</c> を true にしたアプリの iOS 26 も、完了は文字だけで
    /// 描かれ <see cref="PickerAccentTextColor"/> が効く (iOS 27 以降はこの設定に関係なく塗りで描かれる)。
    /// Android のホイール形式の DatePickerCell では、<see cref="DatePickerCell.AndroidButtonColor"/> が
    /// このプロパティより優先する。null のときは、指定しないときの色 (多くの部位は強調色) で描く。
    /// 値を変えると、そのあとに開いた選択面から新しい色で描かれる。
    /// </remarks>
    public Color? PickerConfirmButtonColor
    {
        get => (Color?)GetValue(PickerConfirmButtonColorProperty);
        set => SetValue(PickerConfirmButtonColorProperty, value);
    }

    /// <summary>
    /// Android の選択面で、塗りで描く確定ボタンの上に載る文字色。null で指定なし。
    /// </summary>
    /// <remarks>
    /// Android 固有の指定であり、他の platform では表示・挙動に影響しない。Android のシート型の確定に
    /// 効く。null のときは、指定しないときの色で描く。値を変えると、そのあとに開いた選択面から新しい色で
    /// 描かれる。
    /// </remarks>
    public Color? AndroidPickerConfirmButtonTextColor
    {
        get => (Color?)GetValue(AndroidPickerConfirmButtonTextColorProperty);
        set => SetValue(AndroidPickerConfirmButtonTextColorProperty, value);
    }

    /// <summary>
    /// PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面を、確定せずに閉じる操作 (取消) の
    /// 文字。null と空文字で指定なし。
    /// </summary>
    /// <remarks>
    /// アプリの表示言語が端末の言語と違うときなどに、アプリの文字へ替えるために使う。渡した文字をそのまま
    /// 1 行で表示し、読み上げにも使うので、短い語を渡す。iOS 26 以降で、PickerCell の選択面とホイールの上の
    /// ツールバーの取消が記号 (✕) で描かれるときは、記号のまま変えず、渡した文字を読み上げにだけ使う
    /// (Info.plist の <c>UIDesignRequiresCompatibility</c> を true にしたアプリの iOS 26 では文字で
    /// 描かれるので、渡した文字を表示する)。
    /// 指定しないときは OS の文字で表示する。iOS のカレンダー形式の DatePickerCell だけは、アプリの翻訳にある
    /// <c>Cancel</c> の文字を使い、無ければ英語で表示する。
    /// 月・曜日・午前と午後の言語はこのプロパティでは変わらず、端末の言語と地域に従う。「今日」の操作の文字は
    /// <see cref="DatePickerCell.TodayText"/> で指定する。値を変えると、そのあとに開いた選択面から新しい
    /// 文字になる。
    /// </remarks>
    public string? PickerCancelText
    {
        get => (string?)GetValue(PickerCancelTextProperty);
        set => SetValue(PickerCancelTextProperty, value);
    }

    /// <summary>
    /// <see cref="PickerCancelText"/> と同じ選択面で、選んだ値を確定する操作の文字。null と空文字で指定なし。
    /// </summary>
    /// <remarks>
    /// iOS 26 以降で完了が記号 (✓) で描かれるときは、記号のまま変えず、渡した文字を読み上げにだけ使う。
    /// 指定しないときの iOS のカレンダー形式の DatePickerCell は、アプリの翻訳にある <c>Done</c> の文字を使い、
    /// 無ければ英語で表示する。確定の操作を持たない単一選択の PickerCell には効かない。ほかの扱いは
    /// <see cref="PickerCancelText"/> と同じ。
    /// </remarks>
    public string? PickerConfirmText
    {
        get => (string?)GetValue(PickerConfirmTextProperty);
        set => SetValue(PickerConfirmTextProperty, value);
    }

    /// <summary>
    /// この SettingsView へスクロール命令を送るハンドル。
    /// </summary>
    /// <remarks>
    /// 値は SettingsView ごとに 1 つ、SettingsView 自身が作ったもので、外から別の値を代入しても
    /// 変わらない。既定の Binding の向きは OneWayToSource であり、XAML で
    /// <c>ScrollController="{Binding Scroll}"</c> と書くと ViewModel の <c>Scroll</c> プロパティに
    /// ハンドルが渡る。命令が効くのは画面が表示されている間で、表示された時点は
    /// <see cref="ScrollControllerReadyCommand"/> で知らせる。
    /// </remarks>
    public IScrollController ScrollController
    {
        get => (IScrollController)GetValue(ScrollControllerProperty);
        set => SetValue(ScrollControllerProperty, value);
    }

    /// <summary>
    /// <see cref="ScrollController"/> の命令が効くようになったことを知らせるコマンド。
    /// </summary>
    /// <remarks>
    /// 画面の表示を受け持つ Native の一覧が作られて画面に取り付けられるたびに、
    /// <c>CanExecute(null)</c> が true なら <c>Execute(null)</c> を呼ぶ。ページへ戻ってきたときなど、
    /// 一覧が作り直された場合にも改めて呼ばれる。作り直しでは直前のスクロール位置が戻され、
    /// このコマンドの中で出したスクロール命令はその後に実行されるため、最終位置はこのコマンドの中の
    /// 命令が決める。
    /// </remarks>
    public ICommand? ScrollControllerReadyCommand
    {
        get => (ICommand?)GetValue(ScrollControllerReadyCommandProperty);
        set => SetValue(ScrollControllerReadyCommandProperty, value);
    }

    /// <summary>この SettingsView が作ったスクロール命令ハンドル。初めて必要になった時点で作る。</summary>
    /// <remarks>生成時期の扱いは <see cref="Controller"/> と同じ。</remarks>
    private KsSettingsScrollController OwnScrollController => _scrollController ??= new KsSettingsScrollController(this);

    /// <summary>変換経路。テストから内部状態を確かめるために公開する。</summary>
    /// <remarks>
    /// 初めて必要になった時点で作る。基底コンストラクタは暗黙 Style の Setter を適用するため、
    /// プロパティの変更通知は SettingsView 自身のコンストラクタ本体より先に届きうる。遅延生成に
    /// することで、その通知も他の変更と同じ経路で受け取れる (生成時期を待って取りこぼすと、
    /// Style で指定した値が表示へ届かない)。
    /// </remarks>
    internal KsSettingsController Controller => _controller ??= new KsSettingsController(this);

    /// <summary>items から Section を生成する器。生成時期の扱いは <see cref="Controller"/> と同じ。</summary>
    private KsItemsSourceBinder<Section> SectionBinder =>
        _sectionBinder ??= new KsItemsSourceBinder<Section>(this, () => Root);

    /// <summary>Section を論理子として所有する器。生成時期の扱いは <see cref="Controller"/> と同じ。</summary>
    private KsLogicalChildOwnership<Section> SectionOwnership =>
        _sectionOwnership ??= new KsLogicalChildOwnership<Section>(this, () => Root, "Section");

    /// <summary><see cref="Root"/> の今の内容と Section の論理上の所有を照合し直す。</summary>
    /// <remarks>
    /// 増減を通知しないコレクションを <see cref="Root"/> に置いた場合、設定した後の Section の
    /// 出入りは所有の器へ届かない。表示へ変換する直前に変換経路がこれを呼ぶことで、表示へ送る
    /// Section が論理子として繋がった状態に揃う。
    /// </remarks>
    internal void ReconcileSectionOwnership() => SectionOwnership.Reconcile();

    /// <summary>
    /// BindingContext の変更を <see cref="Root"/> の Section へ配る。
    /// </summary>
    /// <remarks>
    /// XAML で直接並べた Section と、その配下の Cell にもページの BindingContext を届けるため、
    /// 階層ごとに明示して配る。
    /// </remarks>
    protected override void OnBindingContextChanged()
    {
        base.OnBindingContextChanged();
        SectionOwnership.Apply();
    }

    /// <summary>
    /// 継承した背景色の変更を既定スタイルへ反映する。
    /// </summary>
    /// <remarks>
    /// 設定画面全体の背景は <see cref="VisualElement.BackgroundColor"/> がそのまま既定スタイルの
    /// 背景色になる。他の既定スタイルのプロパティは自分のバッキングプロパティから反映する。
    /// </remarks>
    /// <param name="propertyName">変更されたプロパティの名前</param>
    protected override void OnPropertyChanged([CallerMemberName] string? propertyName = null)
    {
        base.OnPropertyChanged(propertyName);

        if (propertyName == nameof(BackgroundColor))
        {
            ApplyTheme();
        }
    }

    /// <summary>
    /// gateway を接続し、この SettingsView が使う gateway を返す。
    /// </summary>
    /// <remarks>
    /// gateway は SettingsView と同じ寿命を持つ。初回だけ <paramref name="gatewayFactory"/> で
    /// 作って接続し、その時点の設定ツリー全体を表示へ反映させる。接続済みなら既存の gateway を
    /// そのまま返すため、Native Host の解放をまたいでも作り直されない。
    /// ユーザー操作の通知は Native Host のある間だけ起きるため、ここで毎回受け取り始める。
    /// 実体化の口は Native Host を作るより前に差し込み、置かれている View が最初の表示に
    /// 含まれるようにする — 初回は設定ツリーの構築が、接続済みなら明示の適用が実体化を担う。
    /// ただし gateway を作るより先には差し込まない。gateway を作る呼び出しは接続の外側にあり、
    /// そこで失敗しても接続の後始末は走らないため、先に差し込むと口だけが残ってしまう。
    /// </remarks>
    /// <typeparam name="T">gateway の実装型</typeparam>
    /// <param name="gatewayFactory">未接続のときに gateway を作る関数</param>
    /// <param name="dispatcher">内容更新の flush を予約する実行口</param>
    /// <param name="images">icon の画像を platform の表現へ解決する口</param>
    /// <param name="views">accessory と Cell の内容の View を platform view へ実体化する口</param>
    internal T ConnectGateway<T>(
        Func<T> gatewayFactory,
        IKsDispatcher dispatcher,
        IKsImageResolver images,
        IKsViewMaterializer views)
        where T : class, IKsSettingsGateway
    {
        ArgumentNullException.ThrowIfNull(gatewayFactory);

        IKsSettingsGateway connected;
        if (Controller.Gateway is { } existing)
        {
            connected = existing;
            Controller.AttachViews(views);
            Controller.ApplyStoreViews();
        }
        else
        {
            connected = gatewayFactory();
            Controller.AttachViews(views);
            Controller.Connect(connected, dispatcher);
        }

        Controller.AttachInteractions();
        Controller.AttachImages(images);
        return (T)connected;
    }

    /// <summary>
    /// root の header / footer を現在の所有値で適用する。
    /// </summary>
    /// <remarks>
    /// root の accessory は Native Host 単位のプロパティであり、Host を作り直すと失われる。
    /// Host を作った直後、view 階層へ取り付けるより前にここを通す。
    /// </remarks>
    internal void ApplyRootAccessories() => Controller.ApplyRootAccessories();

    /// <summary>Native Host だけを解放する。設定ツリーの状態と購読は維持される。</summary>
    internal void ReleaseHost() => Controller.ReleaseHost();

    /// <summary>
    /// Native Host が作られて取り付けが済んだことを <see cref="ScrollControllerReadyCommand"/> へ知らせる。
    /// </summary>
    /// <remarks>Handler が Host の世代ごとに 1 回呼ぶ。</remarks>
    internal void NotifyScrollControllerReady()
    {
        if (ScrollControllerReadyCommand is { } command && command.CanExecute(null))
        {
            command.Execute(null);
        }
    }

    /// <summary>
    /// <see cref="ItemsSource"/> の項目のうち <paramref name="item"/> と等しいものから生成した Section を、
    /// 項目の並び順に返す。
    /// </summary>
    /// <param name="item">探す項目</param>
    internal IEnumerable<Section> FindGeneratedSections(object item)
        => _sectionBinder?.FindGenerated(item) ?? [];

    /// <summary>現在の既定スタイルを写し取って表示へ反映する。</summary>
    /// <remarks>未接続の間は写しを持つだけで、接続時にまとめて適用される。</remarks>
    private void ApplyTheme() => Controller.SetTheme(CreateThemeSnapshot());

    /// <summary>
    /// 既定スタイルを interop 境界へ運ぶ形へ写し取る。
    /// </summary>
    /// <remarks>
    /// フォントは family / size / attributes の組を 1 つの記述子へ合成する。ヘッダ・フッタ・
    /// Cell タイトルのサイズは、記述子とは別に最終サイズを上書きする値としても運ぶ。
    /// </remarks>
    private KsThemeSnapshot CreateThemeSnapshot() => new()
    {
        SeparatorColor = KsWireValues.Color(SeparatorColor),
        BackgroundColor = KsWireValues.Color(BackgroundColor),
        CellBackgroundColor = KsWireValues.Color(CellBackgroundColor),
        SelectedColor = KsWireValues.Color(SelectedColor),
        CellAccentColor = KsWireValues.Color(CellAccentColor),
        DisabledTextColor = KsWireValues.Color(DisabledTextColor),
        ScrollIndicatorVisible = ScrollIndicatorVisible,
        RowHeight = RowHeight,
        HasUnevenRows = HasUnevenRows,
        HeaderTextColor = KsWireValues.Color(HeaderTextColor),
        HeaderBackgroundColor = KsWireValues.Color(HeaderBackgroundColor),
        HeaderFontSize = HeaderFontSize,
        HeaderFont = KsWireValues.Font(HeaderFontFamily, HeaderFontSize, HeaderFontAttributes),
        HeaderHeight = HeaderHeight,
        FooterTextColor = KsWireValues.Color(FooterTextColor),
        FooterBackgroundColor = KsWireValues.Color(FooterBackgroundColor),
        FooterFontSize = FooterFontSize,
        FooterFont = KsWireValues.Font(FooterFontFamily, FooterFontSize, FooterFontAttributes),
        CellTitleColor = KsWireValues.Color(CellTitleColor),
        CellTitleFontSize = CellTitleFontSize,
        CellTitleFont = KsWireValues.Font(
            CellTitleFontFamily,
            CellTitleFontSize,
            CellTitleFontAttributes),
        CellValueTextColor = KsWireValues.Color(CellValueTextColor),
        CellValueTextFont = KsWireValues.Font(
            CellValueTextFontFamily,
            CellValueTextFontSize,
            CellValueTextFontAttributes),
        CellDescriptionColor = KsWireValues.Color(CellDescriptionColor),
        CellDescriptionFont = KsWireValues.Font(
            CellDescriptionFontFamily,
            CellDescriptionFontSize,
            CellDescriptionFontAttributes),
        CellHintTextColor = KsWireValues.Color(CellHintTextColor),
        CellHintFont = KsWireValues.Font(
            CellHintFontFamily,
            CellHintFontSize,
            CellHintFontAttributes),
        CellPlaceholderColor = KsWireValues.Color(CellPlaceholderColor),
        CellIconSize = CellIconSize,
        CellIconRadius = CellIconRadius,
        CellTitleWrapRatio = CellTitleWrapRatio,
        SectionMarginTop = KsWireValues.MarginTop(SectionMargin),
        SectionMarginLeading = KsWireValues.MarginLeading(SectionMargin),
        SectionMarginBottom = KsWireValues.MarginBottom(SectionMargin),
        SectionMarginTrailing = KsWireValues.MarginTrailing(SectionMargin),
        SectionCornerRadius = SectionCornerRadius,
        SectionBorderWidth = SectionBorderWidth,
        SectionBorderColor = KsWireValues.Color(SectionBorderColor),
        PickerAccentTextColor = KsWireValues.Color(PickerAccentTextColor),
        PickerConfirmButtonColor = KsWireValues.Color(PickerConfirmButtonColor),
        AndroidPickerConfirmButtonTextColor = KsWireValues.Color(AndroidPickerConfirmButtonTextColor),
        PickerCancelText = PickerCancelText,
        PickerConfirmText = PickerConfirmText,
    };
}
