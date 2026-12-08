import 'package:flutter/material.dart';
import 'language.dart';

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
const newDotAccent = Color(0xff23b5d3);
const alert = Color(0xffc9464d);
const energyAccent = Color(0xffb86b00);
const energyMint = energyAccent;
const gameInk = Color(0xff23332a);
const cardLine = borderDefault;
const eventPaper = Color(0xfffff4e6);
const eventSage = Color(0xff6da38b);
const eventClay = Color(0xffd66b5c);
const eventGold = Color(0xfff0c453);
const eventInk = Color(0xff34302c);

// Save-slot, card-state, and IF-route semantic tokens
const slotEmptyFill = Color(0xfff8f5ec);
const slotSelectedFill = Color(0xffe2edda);
const slotBorder = Color(0xffc7caba);
const slotShadow = Color(0x28667255);
const ifRouteAccent = actionWorkAccent;
const ifRouteInk = Color(0xff6b4494);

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
const actionMealInk = Color(0xff805410);
const actionLifeAccent = Color(0xffd4832a);
const actionLifeInk = Color(0xff9c5a18);
const actionWorkAccent = Color(0xff825aab);
const actionWorkInk = Color(0xff614779);
const actionHighlightAccent = Color(0xffd49a2a);

Color campusActionAccent(String action, {bool highlight = false}) => highlight
    ? actionHighlightAccent
    : switch (action) {
        'research' || 'research-academic' => actionResearchAccent,
        'social' || 'social-friends' => actionSocialAccent,
        'club' || 'clubs' => actionClubAccent,
        'meal' || 'rest' => actionMealAccent,
        'life' || 'weekly-campus-outings' || 'around-campus' =>
          actionLifeAccent,
        'work' => actionWorkAccent,
        _ => actionStudyAccent,
      };

Color campusActionInk(String action, {bool highlight = false}) => highlight
    ? actionMealInk
    : switch (action) {
        'research' || 'research-academic' => actionResearchInk,
        'social' || 'social-friends' => actionSocialInk,
        'club' || 'clubs' => actionClubInk,
        'meal' || 'rest' => actionMealInk,
        'life' || 'weekly-campus-outings' || 'around-campus' => actionLifeInk,
        'work' => actionWorkInk,
        _ => actionStudyInk,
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
  'affinity' => const Color(0xffd94f70),
  'money' => moneyAccent,
  'energy' => energyAccent,
  'spark' => sparkAccent,
  _ => softInk,
};

Color campusStatFill(String stat) => switch (stat) {
  'academic' => academicMist,
  'tech' => professionalMist,
  'social' || 'affinity' => socialClayMist,
  'money' => moneyMist,
  'energy' => energyMist,
  'spark' => sparkMist,
  _ => panelLift,
};

const achievementGoldInk = Color(0xff9c5d00);
const achievementGoldFill = Color(0xfffff0c2);
const achievementMutedFill = Color(0xfffcf9f2);
const selectedCourseFill = Color(0xffe3eddf);

const campusHeading = TextStyle(
  fontFamily: 'CampusTitle',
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
);

TextStyle sectionStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleLarge!;

class CampusChipLabel extends StatelessWidget {
  const CampusChipLabel(this.text, {super.key, required this.selected});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            child: Opacity(
              opacity: selected ? 1 : 0,
              child: const Text(
                '✓',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
        ],
      );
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

class TextBlock extends StatelessWidget {
  const TextBlock(this.title, this.description, {super.key});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameText(title, style: sectionStyle(context)),
          const SizedBox(height: 7),
          GameText(description,
              style: const TextStyle(color: softInk, height: 1.32)),
        ],
      );
}

class StatTile extends StatelessWidget {
  const StatTile(this.label, this.value, {super.key, this.color = seafoam});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameText(label, style: const TextStyle(color: softInk, fontSize: 12)),
          GameText(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.w700)),
        ],
      );
}
