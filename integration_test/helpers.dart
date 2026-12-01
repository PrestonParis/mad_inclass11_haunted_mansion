import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:signup_app/screens/signup_screen.dart';
import 'package:signup_app/screens/success_screen.dart';
import 'package:signup_app/screens/welcome_screen.dart';

/// Real-time wait that keeps frames coming (the foyer animation loops
/// forever, so pumpAndSettle would never return).
Future<void> wait(WidgetTester tester, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await tester.pump();
  }
}

/// The navigation stack, bottom to top, read from the screens in the tree
/// (covered routes stay mounted, just offstage).
String stack(WidgetTester tester) {
  final parts = <String>[];
  if (find.byType(WelcomeScreen, skipOffstage: false).evaluate().isNotEmpty) {
    parts.add('Foyer');
  }
  final labs = find.byType(SignupScreen, skipOffstage: false).evaluate().length;
  for (var i = 0; i < labs; i++) {
    parts.add('Lab');
  }
  final balls =
      find.byType(SuccessScreen, skipOffstage: false).evaluate().length;
  for (var i = 0; i < balls; i++) {
    parts.add('Ballroom');
  }
  return '[${parts.join(', ')}]';
}

/// Prints a line the evidence doc quotes, prefixed so it is easy to grep.
void note(String s) => debugPrint('GHOST| $s');

Future<void> shot(IntegrationTestWidgetsFlutterBinding binding,
    WidgetTester tester, String name) async {
  await tester.pump();
  await binding.takeScreenshot(name);
}

Future<void> tapIt(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f, warnIfMissed: false);
  await tester.pump();
}

Future<void> fillValid(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(const Key('nameField')), name);
  await tester.enterText(find.byKey(const Key('emailField')), 'mort@crypt.io');
  await tester.enterText(find.byKey(const Key('passwordField')), 'boo123');
  await typeBirthDate(tester, '01/15/2008');
  await tester.tap(find.text('OK'));
  await wait(tester, 600);
  FocusManager.instance.primaryFocus?.unfocus();
  await wait(tester, 400);
}

/// Opens the picker, switches to typing mode and types [mmddyyyy].
/// Leaves the dialog open so the caller can screenshot / press OK.
Future<void> typeBirthDate(WidgetTester tester, String mmddyyyy) async {
  await tapIt(tester, find.byKey(const Key('birthDateField')));
  await wait(tester, 700);
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await wait(tester, 400);
  await tester.enterText(find.byType(TextField).last, mmddyyyy);
  await wait(tester, 300);
}
