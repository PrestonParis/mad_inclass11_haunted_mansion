// Evidence for the two Pumpkin Patch prompts.
//
// VARIANT tags the screenshots so the same test can be run against
// temporarily modified code:
//   flutter drive ... --dart-define=VARIANT=current
//   (swap pushReplacement -> push)     --dart-define=VARIANT=push
//   (lastDate: DateTime(1990))         --dart-define=VARIANT=lastdate1990
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:signup_app/main.dart';

import 'helpers.dart';

const variant = String.fromEnvironment('VARIANT', defaultValue: 'current');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Reversed Trapdoor: three submissions, Back each time',
      (tester) async {
    await tester.pumpWidget(const HauntedMansionApp());
    await binding.convertFlutterSurfaceToImage();
    await wait(tester, 3000);

    for (var round = 1; round <= 3; round++) {
      final inLab = find.byKey(const Key('joinButton')).evaluate().isNotEmpty;
      if (!inLab) {
        await tapIt(tester, find.text('Enter If You Dare'));
        await wait(tester, 800);
        await fillValid(tester, 'Mortimer');
        note('[$variant] round $round: entered Lab and typed the form');
      } else {
        note('[$variant] round $round: already in Lab, form still says '
            '"Mortimer" = ${find.text('Mortimer').evaluate().isNotEmpty}; '
            'submitting again without retyping');
      }
      await tapIt(tester, find.byKey(const Key('joinButton')));
      await wait(tester, 2600);
      note('[$variant] round $round: after submit, stack = ${stack(tester)}');

      await tester.binding.handlePopRoute(); // system Back at the Ballroom
      await wait(tester, 900);
      note('[$variant] round $round: after system Back, stack = '
          '${stack(tester)}');
      await shot(binding, tester, 'trapdoor_${variant}_round${round}_after_back');
    }
  });

  testWidgets('Clairvoyant Ghost: five-row date picker boundary table',
      (tester) async {
    await tester.pumpWidget(const HauntedMansionApp());
    await binding.convertFlutterSurfaceToImage();
    await wait(tester, 3000);
    await tapIt(tester, find.text('Enter If You Dare'));
    await wait(tester, 800);

    String mdY(DateTime d) =>
        '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
    final now = DateTime.now();
    final rows = <String>[
      '06/15/1995',
      mdY(now),
      mdY(now.add(const Duration(days: 1))),
      '01/01/1920',
      '12/31/1919',
    ];

    for (var r = 0; r < rows.length; r++) {
      final input = rows[r];
      try {
        await tapIt(tester, find.byKey(const Key('birthDateField')));
        await wait(tester, 700);
      } catch (e) {
        note('[$variant] row ${r + 1} $input: opening picker threw: $e');
      }
      final err = tester.takeException();
      if (err != null) {
        note('[$variant] row ${r + 1} $input: picker crashed on open: '
            '${err.toString().split('\n').first}');
        await shot(binding, tester, 'picker_${variant}_row${r + 1}');
        // Clear any half-open route so the next row starts clean.
        await wait(tester, 300);
        continue;
      }
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await wait(tester, 400);
      await tester.enterText(find.byType(TextField).last, input);
      await wait(tester, 300);
      await tester.tap(find.text('OK'));
      await wait(tester, 600);
      final rejected = find.text('Out of range.').evaluate().isNotEmpty;
      final fieldText = tester
          .widget<TextFormField>(find.byKey(const Key('birthDateField')))
          .controller!
          .text;
      await shot(binding, tester, 'picker_${variant}_row${r + 1}');
      note('[$variant] row ${r + 1} $input: '
          '${rejected ? 'REJECTED ("Out of range.")' : 'ACCEPTED, field shows "$fieldText"'}');
      if (rejected) {
        await tester.tap(find.text('Cancel'));
        await wait(tester, 500);
      }
    }
  });
}
