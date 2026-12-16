import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../domain/engine/campus_fallback_policy.dart';

// Global warm-paper surface & border palette.
// All screens and cards should reuse these tokens for consistent visual hierarchy:
// surfaceCanvas (page) < surfacePanel (section group) < surfaceCard (interactive card).
const surfaceCanvas = Color(0xfffff5ea);
const surfacePanel = Color(0xfffffaf2);
const surfaceCard = Color(0xfffffdf9);
const surfaceCardMuted = Color(0xfffcf0e2);
const borderSubtle = Color(0xffeddcc8);
const borderDefault = Color(0xffe0ccb4);

const pageInk = surfaceCanvas;
const panelInk = surfacePanel;
const panelLift = Color(0xffd7e1ce);
const seafoam = Color(0xff1e6b47);
const sky = Color(0xff2568a8);
const softInk = Color(0xff4f5a4d);
const sand = Color(0xff9c622c);
const moneyAccent = Color(0xff7246a8);
const moneyMist = Color(0xfff0e6fc);
const sparkAccent = Color(0xff1b66d4);
const affinityAccent = Color(0xffd94f70);
const riskAccent = Color(0xff625077);
const sparkMist = Color(0xffdfeeff);
const flameComboAccent = Color(0xffd93829);
const flameComboInk = Color(0xffc62828);
const lowEnergyWarnBorder = Color(0xffb96126);
const weeklyClassOutline = Color(0xffa5cbed);
const newDotAccent = Color(0xff23b5d3);
const alert = Color(0xffc9464d);
const energyAccent = Color(0xffb86b00);
const energyMint = energyAccent;
const recoveryOrangeAccent = Color(0xffd96b18);
const recoveryOrangeInk = Color(0xffb54d0c);
const gameInk = Color(0xff23332a);
const cardLine = borderDefault;
const eventPaper = Color(0xfffff4e6);
const eventSage = Color(0xff6da38b);
const eventClay = Color(0xffd66b5c);
const eventGold = Color(0xfff0c453);
const eventInk = Color(0xff34302c);

// Save-slot, card-state, and IF-route semantic tokens
const slotEmptyFill = Color(0xfffbf7ef);
const slotSelectedFill = Color(0xffedf6ef);
const slotBorder = borderDefault;
const slotShadow = Color(0x14667255);
const ifRouteAccent = actionWorkAccent;
const ifRouteInk = Color(0xff6b4494);
const drainEnergyInk = Color(0xffd94b2b);
const galleryMutedFill = Color(0xfff5f1e8);
const lockedCardFill = Color(0xffebeae6);
const lockedCardBorder = Color(0xffcfcfca);
const lockedStripe = Color(0xffa6a7a2);
const lockedInk = Color(0xff5f6360);
const lockedMetaInk = Color(0xff727572);
const lockedPillFill = Color(0xffdfe0dc);
const lockedPillBorder = Color(0xffc2c4bf);
const recoveryStripeHighlight = Color(0xffffe28a);
const campusAvatarPastels = <Color>[
  Color(0xffe0efe6),
  Color(0xffe2ecf7),
  Color(0xfff7e6ea),
  Color(0xffeee6f6),
  Color(0xfff5ecda),
];

Color campusSelectedCardFill() => Color.lerp(panelInk, Colors.white, .45)!;
Color campusEpicCardFill() => Color.lerp(panelInk, moneyAccent, .07)!;

TextStyle get campusSectionTitle => campusHeading.copyWith(fontSize: 22);
TextStyle get campusCardTitle => campusHeading.copyWith(fontSize: 17);
TextStyle get campusSubTitle => campusHeading.copyWith(fontSize: 15);

// Unified action category colors reused across dashboard, task board, and HUD.
const actionStudyAccent = Color(0xff39845c);
const actionStudyInk = Color(0xff2d5e43);
const actionResearchAccent = Color(0xff3879ad);
const actionResearchInk = Color(0xff345775);
const actionSocialAccent = Color(0xffc05e65);
const actionSocialInk = Color(0xff943d42);
const actionClubAccent = Color(0xff168a78);
const actionClubInk = Color(0xff0f6b5c);
const actionMealAccent = Color(0xffc38627);
const actionMealInk = Color(0xff805410); const actionRestAccent = Color(0xff2d8a82); const actionRestInk = Color(0xff1e635d);
const actionLifeAccent = Color(0xffd4832a);
const actionLifeInk = Color(0xff9c5a18);
const actionWorkAccent = Color(0xff825aab);
const actionWorkInk = Color(0xff614779);
const actionHighlightAccent = Color(0xffd49a2a);

Color campusActionAccent(String action, {bool highlight = false}) => highlight
    ? actionHighlightAccent
    : switch (action) {
        'research' => actionResearchAccent,
        'study' || 'class' || 'research-academic' => actionStudyAccent,
        'social' || 'friends' || 'social-friends' => actionSocialAccent,
        'club' || 'clubs' => actionClubAccent,
        'meal' || 'food' => actionMealAccent, 'rest' => actionRestAccent,
        'life' || 'weekly-campus-outings' || 'around-campus' || 'outings' =>
          actionLifeAccent,
        'work' => actionWorkAccent,
        'special' => const Color(0xff6e5d8c),
        'academic' => actionStudyAccent,
        'romance' => actionSocialAccent,
        _ => CampusFallbackPolicy.failMissingConfig(
          'theme',
          'Unknown action accent "$action".',
        ),
      };

Color campusActionInk(String action, {bool highlight = false}) => highlight
    ? actionMealInk
    : switch (action) {
        'research' => actionResearchInk,
        'study' || 'class' || 'research-academic' => actionStudyInk,
        'social' || 'friends' || 'social-friends' => actionSocialInk,
        'club' || 'clubs' => actionClubInk,
        'meal' || 'food' => actionMealInk, 'rest' => actionRestInk,
        'life' || 'weekly-campus-outings' || 'around-campus' || 'outings' =>
          actionLifeInk,
        'work' => actionWorkInk,
        'special' => const Color(0xff52436c),
        'academic' => actionStudyInk,
        'romance' => actionSocialInk,
        _ => CampusFallbackPolicy.failMissingConfig(
          'theme',
          'Unknown action ink "$action".',
        ),
      };

Color campusActionTint(String action, {double strength = 0.14}) =>
    Color.lerp(surfaceCard, campusActionAccent(action), strength)!;

// Dimension colors keep gameplay cards readable and bright without falling
// back to the same cream panel for every choice.
const academicMist = Color(0xffdff5ea);
const professionalMist = Color(0xffdfeefc);
const socialClayMist = Color(0xfffde6e7);
const moneySandMist = Color(0xfff6ebd0);
const energyMist = Color(0xfffff0cc);
const energyMintMist = energyMist;
Color campusStatInk(String stat) => switch (stat) {
  'academic' => seafoam,
  'tech' => sky,
  'social' => alert,
  'affinity' => affinityAccent,
  'money' => moneyAccent,
  'energy' => energyAccent,
  'spark' => sparkAccent,
  _ => CampusFallbackPolicy.failMissingConfig(
    'theme',
    'Unknown stat ink "$stat".',
  ),
};

Color campusStatFill(String stat) => switch (stat) {
  'academic' => academicMist,
  'tech' => professionalMist,
  'social' || 'affinity' => socialClayMist,
  'money' => moneyMist,
  'energy' => energyMist,
  'spark' => sparkMist,
  _ => CampusFallbackPolicy.failMissingConfig(
    'theme',
    'Unknown stat fill "$stat".',
  ),
};

// Shared semantic tag/pill style tokens reused across settlement tags,
// HUD buffs, weekly recap pills, choice badges, and status chips.
const campusTagRadius = 10.0;
const campusTagFillAlpha = 0.85;
const campusTagOutlineAlpha = 0.38;
const campusTagPadding = EdgeInsets.symmetric(horizontal: 9, vertical: 4.5);

class CampusTagStyle {
  const CampusTagStyle({
    required this.ink,
    required this.fill,
    required this.outline,
  });

  factory CampusTagStyle.fromColors({
    required Color ink,
    required Color mist,
    double fillAlpha = campusTagFillAlpha,
    double outlineAlpha = campusTagOutlineAlpha,
  }) =>
      CampusTagStyle(
        ink: ink,
        fill: mist.withValues(alpha: mist.a * fillAlpha),
        outline: ink.withValues(alpha: outlineAlpha),
      );

  factory CampusTagStyle.stat(String stat) => CampusTagStyle.fromColors(
        ink: campusStatInk(stat),
        mist: campusStatFill(stat),
      );

  final Color ink;
  final Color fill;
  final Color outline;

  BoxDecoration decoration({double radius = campusTagRadius}) => BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: outline),
      );
}

class CampusTag extends StatelessWidget {
  const CampusTag({
    super.key,
    required this.style,
    required this.child,
    this.padding = campusTagPadding,
    this.margin,
    this.radius = campusTagRadius,
  });

  CampusTag.stat({
    super.key,
    required String stat,
    required this.child,
    this.padding = campusTagPadding,
    this.margin,
    this.radius = campusTagRadius,
  }) : style = CampusTagStyle.stat(stat);

  final CampusTagStyle style;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: style.decoration(radius: radius),
        child: child,
      );
}

class CampusChoiceChip extends StatelessWidget {
  const CampusChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.accent = seafoam,
    this.selectedFill = academicMist,
    this.fontSize = 11.5,
    this.fontWeight,
    this.selectedFontWeight,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Color accent;
  final Color selectedFill;
  final double fontSize;
  final FontWeight? fontWeight;
  final FontWeight? selectedFontWeight;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        backgroundColor: panelInk,
        selectedColor: selectedFill,
        side: BorderSide(
          color: selected ? accent : cardLine,
          width: selected ? 1.3 : 1,
        ),
        labelStyle: TextStyle(
          fontSize: fontSize,
          color: selected ? accent : gameInk,
          fontWeight: selected
              ? (selectedFontWeight ?? FontWeight.w800)
              : (fontWeight ?? FontWeight.w600),
        ),
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
      );
}

// Explicit button styles bypass the Material text theme. Give CanvasKit
// the bundled CJK family there too, avoiding fallback downloads on each tap.
const campusFontFallback = kIsWeb ? ['Roboto'] : null;
const campusTitleFallback = kIsWeb ? ['CampusTitleStart', 'Roboto'] : null;

ButtonStyle campusSegmentedButtonStyle({
  Color accent = seafoam,
  Color selectedFill = academicMist,
}) =>
    ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? selectedFill : panelInk,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : gameInk,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : softInk,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected) ? accent : cardLine,
          width: states.contains(WidgetState.selected) ? 1.3 : 1,
        ),
      ),
      textStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamilyFallback: campusFontFallback,
          fontSize: 13,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
        ),
      ),
    );

const achievementGoldInk = Color(0xff9c5d00);
const achievementGoldFill = Color(0xfffff0c2);
const achievementMutedFill = Color(0xfffcf9f2);
const selectedCourseFill = Color(0xffe3eddf);

const campusHeading = TextStyle(
  fontFamily: 'CampusTitle',
  fontFamilyFallback: campusTitleFallback,
  fontWeight: FontWeight.w900,
  letterSpacing: 0,
  height: 1.32,
);

const campusAction = TextStyle(
  fontWeight: FontWeight.w500,
  fontSize: 17,
  height: 1.35,
  color: gameInk,
);

final appTheme = ThemeData(
  fontFamilyFallback: campusFontFallback,
  brightness: Brightness.light,
  textTheme: TextTheme(
    titleLarge: campusHeading.copyWith(fontSize: 22),
    titleMedium: campusHeading.copyWith(fontSize: 17.5),
    headlineSmall: campusHeading.copyWith(fontSize: 24),
    headlineMedium: campusHeading.copyWith(fontSize: 28),
    bodyLarge: const TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.45),
    bodyMedium: const TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.45),
    bodySmall: const TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.4),
  ),
  colorScheme: const ColorScheme.light(
    primary: seafoam,
    onPrimary: panelInk,
    surface: panelInk,
    onSurface: gameInk,
    onSurfaceVariant: softInk,
    surfaceContainerHighest: Color(0xffede6d7),
    secondaryContainer: Color(0xffd8e5d2),
    onSecondaryContainer: gameInk,
    secondary: sky,
    error: alert,
    outline: Color(0xff8f927d),
  ),
  scaffoldBackgroundColor: pageInk,
  useMaterial3: true,
  navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: panelInk, indicatorColor: Color(0xffd8e5d2)),
  appBarTheme: const AppBarTheme(
    backgroundColor: pageInk,
    foregroundColor: gameInk,
    surfaceTintColor: Colors.transparent,
  ),
  filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
  )),
  outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
  )),
  inputDecorationTheme:
      const InputDecorationTheme(border: OutlineInputBorder()),
  dialogTheme: const DialogThemeData(
    backgroundColor: panelInk,
    surfaceTintColor: Colors.transparent,
    shape: campusDialogShape,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: panelInk,
    surfaceTintColor: Colors.transparent,
    shape: campusSheetShape,
  ),
);

const campusDialogRadius = 18.0;
const campusSheetRadius = 18.0;
const campusDialogShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(campusDialogRadius)),
);
const campusSheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(
    top: Radius.circular(campusSheetRadius),
  ),
);

TextStyle sectionStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleLarge!;

class CampusAccentCard extends StatelessWidget {
  const CampusAccentCard({
    super.key,
    required this.accent,
    required this.child,
    this.fill = panelInk,
    this.borderColor = cardLine,
    this.borderWidth = 1.0,
    this.radius = 12.0,
    this.stripeWidth = 3.5,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 12, 10),
    this.margin,
    this.onTap,
    this.inkWellKey,
  });

  final Color accent;
  final Widget child;
  final Color fill;
  final Color borderColor;
  final double borderWidth;
  final double radius;
  final double stripeWidth;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Key? inkWellKey;

  @override
  Widget build(BuildContext context) {
    final inner = Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: accent, width: stripeWidth),
        ),
      ),
      padding: padding,
      child: child,
    );
    final card = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null || inkWellKey != null
          ? InkWell(
              key: inkWellKey,
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap,
              child: inner,
            )
          : inner,
    );
    if (margin == null) return card;
    return Padding(padding: margin!, child: card);
  }
}

class CampusBottomActionBar extends StatelessWidget {
  const CampusBottomActionBar({
    super.key,
    required this.child,
    this.color = panelInk,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 12),
    this.showTopBorder = false,
    this.topBorderColor = cardLine,
    this.elevated = false,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final bool showTopBorder;
  final Color topBorderColor;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final bar = SafeArea(
      top: false,
      child: Material(
        color: color,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
    if (!showTopBorder && !elevated) return bar;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: showTopBorder
            ? Border(top: BorderSide(color: topBorderColor))
            : null,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: const Color(0xff8a5a2b).withValues(alpha: .08),
                  blurRadius: 18,
                  spreadRadius: 1,
                  offset: const Offset(0, -6),
                ),
              ]
            : null,
      ),
      child: bar,
    );
  }
}

ButtonStyle campusPaperToolStyle({bool selected = false}) => IconButton.styleFrom(
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      foregroundColor: gameInk,
      backgroundColor: selected
          ? Color.lerp(surfaceCard, seafoam, .17)
          : surfaceCard,
      side: BorderSide(color: selected ? seafoam.withValues(alpha: .5) : borderDefault,
          width: .85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    );

Future<bool> showCampusConfirmDialog(
  BuildContext context, {
  Key? dialogKey,
  required String title,
  required String message,
  String cancelLabel = 'Cancel',
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: dialogKey,
      backgroundColor: panelInk,
      shape: campusDialogShape,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: alert,
                  foregroundColor: Colors.white,
                )
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

class Panel extends StatelessWidget {
  const Panel(
      {super.key,
      required this.child,
      this.color = panelInk,
      this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardLine),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0aa29273), offset: Offset(0, 1.5), blurRadius: 0)
          ],
        ),
        child: child,
      );
}

