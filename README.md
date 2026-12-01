# Pet Pals Signup: In-Class Activity 10 (Flutter Signup Form Quest)

**Student:** Preston Paris (solo, late submission)
**Track:** Undergraduate
**Task:** Core signup form + Task A (Local AI Signup Coach simulation)

## AI-use disclosure

This activity's instructions say not to use a generative coding assistant. I'm submitting it late and I used one (Claude) to help write the Task A code, tests, and this README. I'm telling you up front, and I understand it may not earn credit. I'm turning it in to show that I worked on the activity. Before submitting, I read through the code and ran the app and the test cases myself.

## What the app does

- A signup form for a pretend pet-adoption club, with Name, Email, and Password fields. The validators are the ones from the starter code: name is required, email is required and must contain `@`, password is required and must be at least 6 characters.
- **Sign Up** runs `_formKey.currentState!.validate()`. A green SnackBar appears only when every field passes.
- **Theme choice:** teal Material 3 color scheme, a paw icon, and a pet-club title (the starter used purple). The body scrolls so the keyboard doesn't cause an overflow. `dispose()` releases all three controllers.

## Task A: local signup-tip design

- **Fixed category:** `password_help` (`kTipCategory` in `lib/tip_coach.dart`).
- **Preset tips:** four plain-text tips stored in `kPresetTips`, each 240 characters or fewer. `TipCoach.getTip(category)` waits about 0.9 seconds to simulate loading, then returns the next tip in a fixed rotating order (tip 1, 2, 3, 4, 1, …). The same taps always give the same tips.
- **States:** idle → loading (spinner, "Finding a tip…", button disabled) → success (tip text) or error (red message, and the button changes to **Retry**).
- **Error case:** the "Demo: simulate tip data failure" switch makes `getTip` throw the same `TipUnavailableException` that missing or empty tip data would. Turn the switch off and tap **Retry** to recover.
- **Labeling:** the card says the tips are "Preset demo tips stored in this app — not AI output" and that tips never check or approve signup.
- **Privacy choice:** `getTip` accepts only a category string. It never receives the name, email, or password controllers, so the tip feature can't read form data.
- No network requests, server, credentials, or live AI service are used.

## Tests run

Automated (`flutter test`, all 5 pass):

| Case | Expected | Result |
|---|---|---|
| Empty submit | Errors under all three fields, no SnackBar | Pass |
| Email `hello`, password `123` | "Please enter a valid email" and "Password must be at least 6 characters" | Pass |
| Valid name, email, and 6+ character password | Green "passed validation" SnackBar | Pass |
| Get a tip → turn on failure → get a tip → turn off → Retry | Tip shown → error and Retry shown → tip shown again | Pass |
| Tip order, length, missing data | Tips come in a fixed order, all are 240 characters or fewer, and an empty tip set throws an error | Pass |

Manual (emulator, Android 17):

- [ ] Empty submit: three red errors
- [ ] Bad email / short password: correct field errors
- [ ] Valid input: green SnackBar
- [ ] Get a signup tip: spinner, then tip
- [ ] Simulated failure: red error + Retry; Retry after turning the switch off shows a tip

## Concept answers (undergraduate, two of four)

**1. Trace the local tip feature from button tap to displayed text.**
Tapping "Get a signup tip" calls `_getTip()`. It sets `_tipStatus` to `loading`, so the card shows a spinner and the button is disabled. It then awaits `TipCoach.getTip('password_help')`, which waits about 0.9 seconds and returns the next preset tip. `_getTip()` saves the result in `_tipText` and sets the status to `success`. If the lookup throws, the status becomes `error`, the red message appears, and the button changes to Retry. Tapping Retry runs the same `_getTip()` path again.

**3. Which fixed local category selects the tip, and what form information does the feature ignore? Why?**
The category is always `password_help`. The feature ignores the name, email, and password the user typed, because `getTip` only takes the category string. That keeps personal data, especially the password, out of a feature that doesn't need it. It also means a tip can never influence whether signup passes; only the validators decide that.

## Contribution

Solo. Preston Paris: theme choice, testing on the emulator, review of the code and README. The Task A code, tests, and README were written with AI help (see the disclosure above).

## Run / build

```
flutter run
flutter test
flutter build apk --release
```
