import 'package:flutter/material.dart';
import 'language.dart';

const pageInk = Color(0xfff4efe3);
const panelInk = Color(0xfffffaf0);
const panelLift = Color(0xffe2eadb);
const seafoam = Color(0xff3f624d);
const sky = Color(0xff4b6278);
const softInk = Color(0xff566154);
const sand = Color(0xff895b36);
const moneyAccent = Color(0xff614779);
const moneyMist = Color(0xffeee5f5);
const alert = Color(0xffa0483d);
const energyAccent = Color(0xff805410);
const energyMint = energyAccent;
const gameInk = Color(0xff27372e);
const cardLine = Color(0xffd3cbb8);
const eventPaper = Color(0xfff3eee2);
const eventSage = Color(0xff8aa899);
const eventClay = Color(0xffc97b63);
const eventGold = Color(0xffe3c578);
const eventInk = Color(0xff3e3a35);

// Dimension colors keep gameplay cards readable without falling back to the
// same cream panel for every choice.
const academicMist = Color(0xffe4efe5);
const professionalMist = Color(0xffe4eff7);
const socialClayMist = Color(0xfff6e3de);
const moneySandMist = Color(0xfff4ead2);
const energyMist = Color(0xfff8e9c3);
const energyMintMist = energyMist;
Color campusStatInk(String stat) => switch (stat) {
  'academic' => seafoam,
  'tech' => sky,
  'social' || 'affinity' => alert,
  'money' => moneyAccent,
  'energy' => energyAccent,
  _ => softInk,
};

Color campusStatFill(String stat) => switch (stat) {
  'academic' => academicMist,
  'tech' => professionalMist,
  'social' || 'affinity' => socialClayMist,
  'money' => moneyMist,
  'energy' => energyMist,
  _ => panelLift,
};

const achievementGoldInk = Color(0xff82601f);
const achievementGoldFill = Color(0xfffff1d7);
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
  textTheme: const TextTheme(
    titleLarge: campusHeading,
    titleMedium: campusHeading,
    headlineSmall: campusHeading,
    headlineMedium: campusHeading,
    bodyLarge: TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.45),
    bodyMedium: TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.45),
    bodySmall: TextStyle(letterSpacing: 0, wordSpacing: 0, height: 1.4),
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
                color: Color(0x15a29273), offset: Offset(0, 3), blurRadius: 0)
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
