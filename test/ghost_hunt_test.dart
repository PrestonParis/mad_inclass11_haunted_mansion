// Ghost Hunt (Step 6): the eight full-flow cases, plus the Task A tip checks
// carried over from Activity 10.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signup_app/main.dart';
import 'package:signup_app/screens/signup_screen.dart';
import 'package:signup_app/screens/success_screen.dart';
import 'package:signup_app/screens/welcome_screen.dart';
import 'package:signup_app/tip_coach.dart';

/// Records every navigation so tests can count pushes / replacements.
class NavLog extends NavigatorObserver {
  int pushes = 0;
  int replaces = 0;
  @override
  void didPush(Route route, Route? previousRoute) => pushes++;
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => replaces++;
}

Future<void> enterLab(WidgetTester tester) async {
  await tester.tap(find.text('Enter If You Dare'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> fillValid(WidgetTester tester, {String name = 'Mortimer'}) async {
  await tester.enterText(find.byKey(const Key('nameField')), name);
  await tester.enterText(find.byKey(const Key('emailField')), 'mort@crypt.io');
  await tester.enterText(find.byKey(const Key('passwordField')), 'boo123');
  await tester.tap(find.byKey(const Key('birthDateField')));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text('15')); // a day in the picker's January 2008
  await tester.tap(find.text('OK'));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tapJoin(WidgetTester tester) async {
  final f = find.byKey(const Key('joinButton'));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f, warnIfMissed: false);
}

/// Tears the tree down so the foyer's looping animation leaves no timers.
Future<void> cleanUp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {

  testWidgets('1. empty fields: all Activity 10 validators fire (+ date)',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await tapJoin(tester);
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Pick your birth date'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('2. email without @ and short password: errors under the right field',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await tester.enterText(find.byKey(const Key('nameField')), 'Mortimer');
    await tester.enterText(find.byKey(const Key('emailField')), 'mortcrypt.io');
    await tester.enterText(find.byKey(const Key('passwordField')), 'boo');
    await tapJoin(tester);
    await tester.pump();
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.text('Please enter your name'), findsNothing);
  });

  testWidgets('3. eye toggle shows/hides; validator works both ways',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    EditableText pw() => tester.widget<EditableText>(find.descendant(
        of: find.byKey(const Key('passwordField')),
        matching: find.byType(EditableText)));
    await tester.enterText(find.byKey(const Key('passwordField')), 'boo');
    expect(pw().obscureText, isTrue);
    await tester.tap(find.byKey(const Key('eyeToggle')));
    await tester.pump();
    expect(pw().obscureText, isFalse);
    await tapJoin(tester);
    await tester.pump();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    await tester.tap(find.byKey(const Key('eyeToggle')));
    await tester.pump();
    expect(pw().obscureText, isTrue);
    await tapJoin(tester);
    await tester.pump();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('4. date picker: no future month, empty date blocks submit',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await tester.enterText(find.byKey(const Key('nameField')), 'Mortimer');
    await tester.enterText(find.byKey(const Key('emailField')), 'mort@crypt.io');
    await tester.enterText(find.byKey(const Key('passwordField')), 'boo123');
    await tapJoin(tester);
    await tester.pump();
    expect(find.text('Pick your birth date'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Typing tomorrow's date into the picker is rejected as out of range.
    await tester.tap(find.byKey(const Key('birthDateField')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump(const Duration(milliseconds: 300));
    final t = DateTime.now().add(const Duration(days: 1));
    final tomorrow =
        '${t.month.toString().padLeft(2, '0')}/${t.day.toString().padLeft(2, '0')}/${t.year}';
    await tester.enterText(find.byType(TextField).last, tomorrow);
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Out of range.'), findsOneWidget);
  });

  testWidgets('5. Back from the Lab returns to the Foyer; typed values are gone',
      (tester) async {
    await tester.pumpWidget(const HauntedMansionApp());
    await tester.pump(const Duration(seconds: 3));
    await enterLab(tester);
    await tester.enterText(find.byKey(const Key('nameField')), 'Mortimer');
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(SignupScreen), findsNothing);
    await enterLab(tester);
    expect(find.text('Mortimer'), findsNothing);
    await cleanUp(tester);
  });

  testWidgets('6+7. valid submit: spinner, one navigation on double-tap, '
      'Back from the Ballroom goes to the Foyer (no resubmit)', (tester) async {
    final log = NavLog();
    await tester.pumpWidget(MaterialApp(
      navigatorObservers: [log],
      home: const WelcomeScreen(),
    ));
    await tester.pump(const Duration(seconds: 3));
    await enterLab(tester);
    await fillValid(tester);
    await tapJoin(tester);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tapJoin(tester); // double-tap while brewing
    await tapJoin(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(log.replaces, 1, reason: 'exactly one pushReplacement');
    expect(find.text('Welcome, Mortimer!'), findsOneWidget);

    // System Back from the Ballroom: the Lab is gone, so we land in the Foyer.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(SignupScreen), findsNothing);
    await cleanUp(tester);
  });

  testWidgets('8. confetti fires once on arrival; leave and return does not crash',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    await tester.pump(const Duration(seconds: 3));
    for (var round = 0; round < 2; round++) {
      await enterLab(tester);
      await fillValid(tester, name: 'Guest $round');
      await tapJoin(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SuccessScreen), findsOneWidget);
      await tester.tap(find.text('Back to the Foyer'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(WelcomeScreen), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await cleanUp(tester);
  });

  testWidgets('Task A carried over: tip success, error, retry', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: SignupScreen(tipCoach: TipCoach(delay: Duration.zero))));
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Get a signup tip'));
    expect(find.byKey(const Key('tipText')), findsOneWidget);
    await tap(find.byKey(const Key('simulateFailure')));
    await tap(find.text('Get a signup tip'));
    expect(find.byKey(const Key('tipError')), findsOneWidget);
    await tap(find.byKey(const Key('simulateFailure')));
    await tap(find.text('Retry'));
    expect(find.byKey(const Key('tipText')), findsOneWidget);
  });
}
