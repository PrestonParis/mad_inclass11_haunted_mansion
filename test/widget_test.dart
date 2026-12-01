import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signup_app/main.dart';
import 'package:signup_app/tip_coach.dart';

Widget app() => MaterialApp(
    home: SignupPage(tipCoach: TipCoach(delay: Duration.zero)));

void main() {
  testWidgets('empty submit shows all three errors, no SnackBar',
      (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('bad email and short password show the right errors',
      (tester) async {
    await tester.pumpWidget(app());
    await tester.enterText(find.byKey(const Key('nameField')), 'Ava');
    await tester.enterText(find.byKey(const Key('emailField')), 'hello');
    await tester.enterText(find.byKey(const Key('passwordField')), '123');
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('valid input shows the success SnackBar', (tester) async {
    await tester.pumpWidget(app());
    await tester.enterText(find.byKey(const Key('nameField')), 'Ava Ranger');
    await tester.enterText(find.byKey(const Key('emailField')), 'ava@pets.io');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(find.textContaining('passed validation'), findsOneWidget);
  });

  testWidgets('tip: success, then simulated error, then retry recovers',
      (tester) async {
    await tester.pumpWidget(app());
    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
    }

    await tapVisible(find.text('Get a signup tip'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tipText')), findsOneWidget);

    await tapVisible(find.byKey(const Key('simulateFailure')));
    await tester.pump();
    await tapVisible(find.text('Get a signup tip'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tipError')), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tapVisible(find.byKey(const Key('simulateFailure')));
    await tester.pump();
    await tapVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tipText')), findsOneWidget);
  });

  test('tips rotate in a fixed order, stay under 240 chars, missing data errors',
      () async {
    final coach = TipCoach(delay: Duration.zero);
    final first = await coach.getTip(kTipCategory);
    final second = await coach.getTip(kTipCategory);
    expect(first, kPresetTips[kTipCategory]![0]);
    expect(second, kPresetTips[kTipCategory]![1]);
    for (final t in kPresetTips.values.expand((l) => l)) {
      expect(t.length, lessThanOrEqualTo(240));
    }
    final empty = TipCoach(tips: const {}, delay: Duration.zero);
    expect(empty.getTip(kTipCategory), throwsA(isA<TipUnavailableException>()));
  });
}
