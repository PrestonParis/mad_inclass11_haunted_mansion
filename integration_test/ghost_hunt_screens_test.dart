// Walks the whole Ghost Hunt checklist on a real emulator and saves a
// screenshot for each case. Run with:
//   flutter drive --driver test_driver/integration_test.dart \
//     --target integration_test/ghost_hunt_screens_test.dart -d <device>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:signup_app/main.dart';

import 'helpers.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Ghost Hunt: full tour', (tester) async {
    await tester.pumpWidget(const HauntedMansionApp());
    await binding.convertFlutterSurfaceToImage();
    await wait(tester, 3500); // let the typewriter finish
    await shot(binding, tester, '01_foyer');
    note('start stack ${stack(tester)}');

    // Foyer -> Lab (push)
    await tapIt(tester, find.text('Enter If You Dare'));
    await wait(tester, 800);
    note('after Enter: ${stack(tester)}');

    // Case 1: empty submit
    await tapIt(tester, find.byKey(const Key('joinButton')));
    await wait(tester, 300);
    await tester.ensureVisible(find.text('Sign the Guest Book'));
    await wait(tester, 300);
    await shot(binding, tester, '02_empty_errors');

    // Case 2: bad email + short password
    await tester.enterText(find.byKey(const Key('nameField')), 'Mortimer');
    await tester.enterText(find.byKey(const Key('emailField')), 'mortcrypt.io');
    await tester.enterText(find.byKey(const Key('passwordField')), 'boo');
    await tapIt(tester, find.byKey(const Key('joinButton')));
    FocusManager.instance.primaryFocus?.unfocus();
    await wait(tester, 500);
    await tester.ensureVisible(find.text('Sign the Guest Book'));
    await wait(tester, 300);
    await shot(binding, tester, '03_bad_email_short_password');

    // Case 3: eye toggle
    await tapIt(tester, find.byKey(const Key('eyeToggle')));
    await wait(tester, 300);
    await shot(binding, tester, '04_eye_toggle_letters');
    await tapIt(tester, find.byKey(const Key('eyeToggle')));
    await wait(tester, 300);
    await shot(binding, tester, '05_eye_toggle_dots');

    // Case 4: date picker — calendar view, then tomorrow typed in
    await tapIt(tester, find.byKey(const Key('birthDateField')));
    await wait(tester, 800);
    await shot(binding, tester, '06_date_picker_calendar');
    await tester.tap(find.text('Cancel'));
    await wait(tester, 500);
    final t = DateTime.now().add(const Duration(days: 1));
    String mdY(DateTime d) =>
        '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
    await typeBirthDate(tester, mdY(t));
    await tester.tap(find.text('OK'));
    await wait(tester, 400);
    note('typed tomorrow ${mdY(t)}: out of range shown = '
        '${find.text('Out of range.').evaluate().isNotEmpty}');
    await shot(binding, tester, '07_date_tomorrow_out_of_range');
    await tester.tap(find.text('Cancel'));
    await wait(tester, 400);

    // Case 5: Back from the Lab -> Foyer, values gone
    await tester.pageBack();
    await wait(tester, 800);
    note('after Back from Lab: ${stack(tester)}');
    await tapIt(tester, find.text('Enter If You Dare'));
    await wait(tester, 800);
    note('re-entered Lab, name field empty = '
        '${find.text('Mortimer').evaluate().isEmpty}');
    await shot(binding, tester, '08_lab_reentered_empty');

    // Case 7: valid submit, spinner, double-tap during loading
    await fillValid(tester, 'Mortimer');
    await shot(binding, tester, '09_lab_filled_valid');
    await tapIt(tester, find.byKey(const Key('joinButton')));
    await wait(tester, 300);
    await shot(binding, tester, '10_loading_spinner');
    await tapIt(tester, find.byKey(const Key('joinButton')));
    await tapIt(tester, find.byKey(const Key('joinButton')));
    await wait(tester, 2200);

    // Case 8: confetti on arrival
    await wait(tester, 400);
    await shot(binding, tester, '11_ballroom_confetti');
    note('after valid submit + 2 extra taps: ${stack(tester)}');

    // Case 6: system Back from the Ballroom
    await tester.binding.handlePopRoute();
    await wait(tester, 800);
    note('after system Back from Ballroom: ${stack(tester)}');
    await shot(binding, tester, '12_back_from_ballroom_foyer');

    // Case 8 again: leave and return, confetti again, no crash
    await tapIt(tester, find.text('Enter If You Dare'));
    await wait(tester, 800);
    await fillValid(tester, 'Griselda');
    await tapIt(tester, find.byKey(const Key('joinButton')));
    await wait(tester, 2600);
    await shot(binding, tester, '13_ballroom_second_visit');
    await tapIt(tester, find.text('Back to the Foyer'));
    await wait(tester, 800);
    note('after Back to the Foyer button: ${stack(tester)}; '
        'exception = ${tester.takeException()}');
  });
}
