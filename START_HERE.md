# Suraksha – starter kit (v0.1.0)

Flutter **3.50.3 stable** (Dart 3.14.3) · Android target/compile SDK **36** · min SDK **29** (Android 10+) · Java 17 · Provider · English / हिन्दी / বাংলা

## What is in this zip
| Path | Purpose |
|---|---|
| `.devcontainer/` | Makes GitHub Codespaces install Java 17, Flutter 3.50.3 and the Android SDK automatically |
| `scripts/` | `setup_codespace.sh`, `bootstrap_project.sh`, `build_apk.sh`, `patch_android.py`, CI template |
| `overlay/` | The app code: SOS, emergency contacts, Safe Walk, Call 112, siren, repeats, shake trigger, SOS history, settings, 3 languages, 60 unit tests |
| `docs/DEVELOPMENT_PLAN.md` | What is done, known limits, policy actions, next sprints |

`flutter create` generates the Android project **inside Codespaces** (so Gradle/AGP/Kotlin versions always match Flutter 3.50.3); our code is applied on top.

## Step by step

**1. Put the files in a private GitHub repo** (on your computer):
```bash
unzip suraksha-starter.zip && cd suraksha-starter
git init && git add . && git commit -m "Suraksha starter v0.1.0"
git branch -M main
git remote add origin https://github.com/<YOUR-USER>/suraksha.git   # create the empty private repo first
git push -u origin main
```
*(No git on your PC? Create the repo, open a Codespace on it, drag the zip into the file explorer, then run `unzip suraksha-starter.zip` and move the contents to the repo root.)*

**2. Open Codespaces:** repo → green **Code** button → **Codespaces** → **Create codespace on main** (choose 4-core). First start takes ~5–10 min; the log ends with *"Environment ready"*.

**3. In the Codespace terminal:**
```bash
source ~/.bashrc
bash scripts/bootstrap_project.sh      # generates project, applies code, analyzes, tests
bash scripts/build_apk.sh              # builds the debug APK
```

**4. Install on your phone:** Explorer → `build/app/outputs/flutter-apk/` → right-click `app-debug.apk` → **Download** → open on the phone (allow "install unknown apps" for your browser/files app).

**5. Save the generated project:**
```bash
git add -A && git commit -m "Bootstrap Flutter 3.50.3 project" && git push
```
From now on every push builds an APK in GitHub → Actions → *Android CI* → artifact `suraksha-debug-apk`.

**6. After the first green build,** pin versions: `flutter pub upgrade --tighten`, commit `pubspec.yaml` + `pubspec.lock`.

## If the first run shows errors
This code was **not compiled against Flutter** before packaging (see the plan doc). Send me the output of `flutter analyze` and I will fix it. Likely suspects:
- *Kotlin / plugin error during build:* add `android.builtInKotlin=false` to `android/gradle.properties` and rebuild (some third-party plugins may not support AGP 9 built-in Kotlin yet).
- *`app_localizations.dart` not found:* run `flutter gen-l10n`.
- *Android licences:* `yes | flutter doctor --android-licenses`.

## Phone test checklist (do all of these)
1. Quick tap on SOS → only a hint appears. Press-and-hold → countdown screen.
2. Cancel inside 5 s → nothing is sent; history shows "cancelled".
3. No contacts → SOS says so and offers Call 112.
4. With a contact: Messaging app opens with the full text (check multi-line, `+` signs, map link). With 2–3 contacts check all numbers appear.
5. Airplane mode and location off → SOS still completes and says location unavailable.
6. Deny location → home shows the setup item; SOS still works without location.
7. "I am safe" opens a separate follow-up message; the siren stops if it was playing.
8. Safe Walk: start 15 min, press "Add 15 minutes", finish safely. Then let one expire with the app open (use a short test build or wait).
9. Siren: Settings → SOS options → Siren on; trigger SOS; the alarm tone loops and the phone vibrates; mark safe → it stops. Try with alarm volume at zero (you should still get vibration).
10. Repeat: Settings → SOS options → Every 5 min; trigger SOS (composer opens), then wait 5 min with the app open → a reminder message opens again with fresh location/battery. Mark safe → no further messages.
11. Shake: Settings → turn on "Shake 3 times to start SOS"; go home and shake the phone 3 times → countdown screen appears (cancel it). Put the app in the background and shake → nothing happens. On a phone without an accelerometer the switch is disabled with a note.
12. Home → SOS history shows the events above with honest wording; Settings → SOS history too.
13. Switch language to हिन्दी and বাংলা; set system font size to maximum; check no clipped text.
14. Settings → Erase data wipes name, contacts, SOS history and SOS options (siren/repeat/shake go back to defaults).

## Before the first Google Play upload
- `applicationId` is `com.surakshaapp.suraksha`. **It can never change after the first upload.** Decide now (see `docs/DEVELOPMENT_PLAN.md`).
- Create an upload keystore and keep it out of git (already in `.gitignore`).
- Complete the policy items in `docs/DEVELOPMENT_PLAN.md` first.
