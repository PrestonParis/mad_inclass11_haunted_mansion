# The Haunted Signup Mansion: In-Class Activity 11

**Student:** Preston Paris (submitting solo and late; my group submitted the original on time)
**Track:** Undergraduate (shared build only, no extension)
**Built from:** my Activity 10 project (`signup_app`). The git history starts with the Activity 10 commits.

## AI-use disclosure

This activity doesn't allow generative coding assistants. I'm submitting it late, and I used one (Claude) to help write the code, tests, this README, and the Ghost Hunt document. I'm saying so up front, and I understand it may not earn credit. I'm turning it in to show I worked through the activity. The test results and screenshots come from actual runs on an Android emulator.

## The tour

```
lib/
|- main.dart               HauntedMansionApp: theme + home: WelcomeScreen
|- tip_coach.dart          Activity 10 Task A (preset local tips)
`- screens/
   |- welcome_screen.dart  Foyer: typewriter title, flickering subtitle, push() to the Lab
   |- signup_screen.dart   Lab: Activity 10 validators + eye toggle, birth date, loading
   `- success_screen.dart  Ballroom: "Welcome, [Name]!", confetti, popUntil(isFirst)
```

Foyer → (push) → Lab → (pushReplacement) → Ballroom. Back from the Lab returns to the Foyer. Back from the Ballroom also goes to the Foyer, because the Lab was replaced.

## Concepts, tied to this code

**The navigation stack.** `Navigator` keeps a stack of routes. In `welcome_screen.dart`, *Enter If You Dare* calls `Navigator.push`, which puts the Lab on top of the Foyer (`[Foyer, Lab]`). Back pops it off. In `signup_screen.dart`, `_submit()` calls `Navigator.pushReplacement`, which swaps the Lab out for the Ballroom (`[Foyer, Ballroom]`). There's no Lab underneath to go back to, so the form can't be resubmitted. The Ghost Hunt test logged exactly these stacks.

**Where state lives and when it dies.** The name, email, password, and birth date controllers, plus `_obscurePassword`, `_birthDate`, and `_submitting`, are all fields of `_SignupScreenState`. They exist only while the Lab is on the stack. When Back pops the Lab, or `pushReplacement` removes it, that State object is thrown away, and re-entering starts with an empty form (screenshot `08_lab_reentered_empty`). The only value that leaves the Lab is the trimmed name. It's passed into `SuccessScreen(userName: ...)` through the constructor and lives as long as the Ballroom does.

**dispose().** `_SignupScreenState.dispose()` disposes all four `TextEditingController`s, and `_SuccessScreenState.dispose()` disposes the `ConfettiController`. Controllers hold listeners and, for text fields, a connection to the platform keyboard. If the screen died without releasing them, they'd leak each time the guest went through the tour. The `if (!mounted) return;` after the 2-second wait in `_submit()` is the related guard: if the guest leaves the Lab during the wait, the code doesn't try to navigate from a screen that no longer exists.

## Creative touches

- **Foyer:** the typewriter title, plus a subtitle that fades between three lines ("Room 13 is still available.", etc.) using `FadeAnimatedText` on repeat.
- **Theme:** one shared dark theme seeded from deep orange, with a purple foyer gradient and AppBar, so the three screens look like one app.
- **Ballroom:** confetti uses a Halloween palette (orange, purple, slime green, white) and fires in all directions instead of the default rainbow.
- **Activity 10 carry-over:** the Activity 10 "Signup Coach" tip card is still in the Lab.

## Ghost Hunt results

- Automated widget tests (`flutter test`): 9/9 pass. They cover all eight Ghost Hunt cases plus the tip card.
- On-device run (`integration_test/ghost_hunt_screens_test.dart` on an Android 16 emulator) walks the whole tour and saves screenshots to `screenshots/`. The full table is in the Word document.

## Bugs found along the way

| Symptom | Cause | Fix / note |
|---|---|---|
| The automated test's screenshots of the Ballroom showed no confetti. | The test harness's screenshot doesn't capture the confetti particles. The app itself draws them fine. | Re-captured shots 11, 13, and 14 from the real app (driven with `adb input`, captured with `adb screencap`). |
| With `push` instead of `pushReplacement`, Back from the Ballroom showed the Lab still filled in, with the button stuck on a spinner. | `_submitting` stays `true` because the Lab is never disposed, so the button stays disabled. | Keep `pushReplacement`. See *The Reversed Trapdoor* in the Word document. |
| With `lastDate: DateTime(1990)`, tapping Birth Date did nothing. | `initialDate` (2008) is after `lastDate`, so `showDatePicker` throws an assertion error. | Keep `lastDate: DateTime.now()`. See *The Clairvoyant Ghost* in the Word document. |

## Run / test / build

```
flutter run
flutter test
flutter drive --driver test_driver/integration_test.dart \
  --target integration_test/ghost_hunt_screens_test.dart -d <device>
flutter build apk --release
```
