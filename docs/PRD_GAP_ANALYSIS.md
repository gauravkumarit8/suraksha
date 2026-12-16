# Suraksha — PRD v1.0.0 vs. current repository (audit)

Audit date: 16 Dec 2026 · Branch `arena/f92397b5-suraksha` (based on `f334dc4`) · Input: `Suraksha_Complete_Product_Requirements_Document_v1.0.pdf` (16 pages, v1.0.0, 15 Dec 2026).

This is a read-only audit of what exists in `lib/`, `android/`, `test/`, `docs/` and `scripts/` against the PRD. No application code was changed in this pass.

---

## 1. One-paragraph verdict

The repository is a **pre-alpha, offline-only SOS + Safe Walk starter** (v0.1.0). It implements the P0 SOS path and Safe Walk honestly and in line with the PRD's safety language, and it deliberately excludes policy-gated capabilities. It has **no accounts, no OTP, no role selection, no family linking, no Firebase anywhere, no Phone Finder, no Elder Guard, no News, no notifications, no background/foreground service, no siren/repeat/shake, no billing, no history UI, and no widget tests**. Of the PRD's 4 pillars, only part of one (offline SOS) exists. Building that to match the PRD is a backend + Android-native + multi-sprint effort, not a code cleanup.

---

## 2. What the repo actually contains

| Area | Evidence |
|---|---|
| Framework | Flutter 3.50.3 / Dart 3.14.3, minSdk 29, target/compile via Flutter defaults, `applicationId com.surakshaapp.suraksha` ([android/app/build.gradle.kts](android/app/build.gradle.kts)) |
| Dependencies | `provider`, `geolocator`, `battery_plus`, `url_launcher`, `flutter_secure_storage`, `intl` ([pubspec.yaml](pubspec.yaml)). **No firebase_*, no notifications, no maps, no billing, no sensors, no workmanager.** |
| Logic (`lib/core/`, no Flutter deps) | SOS engine (`sos_engine.dart`), Safe Walk engine + persisted snapshot (`safe_walk_engine.dart`, `safe_walk_store.dart`), SMS text composer (`message_composer.dart`), phone normalisation, contact rules (cap = 3), repositories over `KeyValueStore` (contacts, SOS events, name, locale), ports for location/battery/SMS launcher |
| State (Provider) | `SosController`, `SafeWalkController`, `ContactsController`, `SettingsController`; wired in `lib/app/dependencies.dart` |
| UI | 6 screens: `home_screen.dart`, `sos_screen.dart`, `safe_walk_screen.dart`, `contacts_screen.dart`, `settings_screen.dart`, `sos_history_screen.dart` + `SosButton` (long-press) + 16px `SurakshaCard` |
| Platform adapters | `geolocator` current → last-known → unavailable/permission-denied/service-disabled; `battery_plus`; `url_launcher` `sms:` / `tel:`; `flutter_secure_storage` |
| Localisation | 121 keys × en/hi/bn, generated `app_localizations*.dart`, `l10n.yaml`; no hard-coded English found in `lib/ui` |
| Android manifest | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `VIBRATE`; explicitly excludes SMS/contacts/background-location/camera/etc. |
| Kotlin channels | `MainActivity.kt` registers `SirenChannel` (looping alarm tone + vibration, method channel) and `SensorMethodChannel` (foreground accelerometer stream, event channel) |
| Tests | 60 `test(...)` cases in 8 files — pure Dart logic (incl. siren/repeat/shake/history storage). **Zero Flutter widget tests.** |
| Docs/scripts | `START_HERE.md` (starter kit guide), `docs/DEVELOPMENT_PLAN.md` (self-declared status & sprints), Codespaces scripts (`scripts/setup_codespace.sh`, `bootstrap_project.sh`, `build_apk.sh`, `patch_android.py`, `migrate_material_ui.sh`), CI template `.github/workflows/android.yml` (analyze, test, debug APK) |

Note: `docs/DEVELOPMENT_PLAN.md` and `START_HERE.md` say "32 unit tests"; the suite now has **38**. It also says "verified: dart analyze clean" — that was against a sandbox Dart 3.14.3; this repo has no Flutter/Dart installed in this workspace, so nothing was compiled/run in this audit.

---

## 3. PRD status matrix

Legend: ✅ implemented · 🟡 partial / placeholder · ❌ not built. "PRD §" refers to the PRD PDF.

### 3.1 P0 — SOS & emergency contacts (PRD §5.5)

| Requirement | Status | Notes / where |
|---|---|---|
| Long-press in-app SOS primary trigger | ✅ | `SosButton` in `lib/ui/widgets/sos_button.dart` (uses platform long-press ≈ 500 ms; hint text says 1 s) |
| 5 s false-alarm cancel window | ✅ | `cancelWindow = 5 s` in `SosEngine.trigger`, `SosScreen` countdown + Cancel button |
| Persist SOS locally **before** network/location | ✅ | Enforced by test `persists the SOS before touching location` (`test/sos_engine_test.dart`) |
| Live location, fall back to last-known **labelled** with time/accuracy | ✅ | `lib/platform/geo_location_source.dart`, message composer adds `LAST KNOWN, may be old … as of …` |
| Location unavailable / permission denied / service off handled honestly | ✅ | `LocationKind` enum surfaced as dedicated strings |
| Battery % with observation time | ✅ | `BatteryPlusSource`, composer line `Battery: 37% (as of HH:mm)` |
| Message content (SOS, name, map link, location time+accuracy, battery, event time, call-me, 112) | ✅ | `composeSosMessage`, ASCII-only for GSM-7 |
| SMS route only after Play policy approval; else **prefilled composer** | ✅ (fallback) | No `SEND_SMS`; `url_launcher` `sms:` with multiple recipients; UI never claims "sent" |
| Step-by-step visible progress (saved / location / battery / message / composer) | ✅ | `_Progress` + `_StepRow` in `sos_screen.dart`, icon + text |
| Up to 3 contacts, encrypted at rest | ✅ | `flutter_secure_storage`; cap = 3 in `contact_rules.dart` (see §5 decisions: PRD free tier says 1) |
| **"I am Safe"** follow-up message | ✅ | `markSafe()` composes separate update (SMS cannot be recalled) |
| One-tap **Call 112** | ✅ | `tel:112` via `url_launcher`, no CALL_PHONE permission |
| **SOS repeat every ~10 min while active** | ✅ | `SosEngine._armRepeat`/`_repeatOnce`: repeats every 5/10/15 min (default 10), fresh location+battery, max 6, stops on mark-safe or failure; UI shows next repeat time |
| **Local audible siren** (where permitted) | ✅ | `SirenChannel.kt` loops the phone's default alarm tone + vibration; `Siren` port in the engine; on/off in Settings; stops on "I am safe"/dismiss |
| **Shake-3× trigger** (P1, app-active only) | ✅ | `ShakeDetector` (pure) + `ShakeController` (foreground-only via lifecycle + setting) + `SensorMethodChannel.kt`; off by default; still goes through the 5 s cancel screen |
| **Synchronize SOS event to Firebase when online** | ❌ | No Firebase; SOS history stored only on device |
| **SOS history UI** | ✅ | `sos_history_screen.dart` (reachable from home + Settings) shows stored events with trigger, honest status wording, location line, contacts and repeat count |
| **Notification/shortcut SOS** (PRD: "explore") | ❌ | Not built |
| **Recording** | ✅ excluded | Correctly absent |

### 3.2 P0 — Safe Walk (PRD §5.6)

| Requirement | Status | Notes / where |
|---|---|---|
| 15 / 30 / 60 min durations | ✅ | `safe_walk_screen.dart`; debug builds add 1 min |
| Destination + selected emergency contact | ✅ | Setup screen |
| Visible countdown + extend (+15 min) + "I'm safe" | ✅ | Active view, 64 px timer |
| Timeout escalates into SOS | ✅ | `AppDependencies.create` `onTimeout` → `AppNavigator.showSos()` + `sos.trigger(safeWalkTimeout)` |
| Survives app restart / killed process | 🟡 | Persisted snapshot restored on `onAppResumed`; **no background execution**, so if the app is closed at timeout the alert fires only when the app is next opened (clearly labelled in UI: `safeWalkKeepOpen`) |
| Foreground service for real-time timeout | ❌ | PRD §5.6 / §7.4 `SosForegroundService.kt`, `LocationForegroundService.kt` not present; `MainActivity.kt` is the stock `FlutterActivity` |
| Background location during Safe Walk | ❌ | No `ACCESS_BACKGROUND_LOCATION`, no service |
| Current **sharing state** shown | ❌ | No sharing exists; UI says "Keep app open", no live-share state |

### 3.3 P1 — Phone Finder & location sharing (PRD §5.7)

All ❌. Nothing in the repo: no last-known location dashboard, no timestamps/accuracy/battery view, no "Request Update", no "Share Location", no history list, no ring-phone, no periodic update, no offline location queue, no low-battery thresholds (20 % / 5 % / 2 %). The `LocationSource` port and `LocationSnapshot` model are reusable foundations only.

### 3.4 P1 — Elder Guard (PRD §5.4)

All ❌. No fraud-education content, no suspicious-URL checker (and Web Risk integration is listed as an open policy item in `docs/DEVELOPMENT_PLAN.md`), no fraud reporting flow, no trusted-apps list, no app inventory, no accessibility/install-change hooks (correctly excluded per PRD). There is no `elder_guard_screen.dart` or related model/provider.

### 3.5 P1 — Daily Safety News (PRD §5.8)

All ❌. No RSS ingestion Cloud Function, no `safetyNews` model, no news feed UI, no topic/frequency controls, no 8:00 AM notification, no share actions ("Share With Papa / Protect Papa"). `docs/DEVELOPMENT_PLAN.md` notes the RSS terms issue — PRD §17 lists "News curation ownership" as an **open decision**; nothing implemented either way.

### 3.6 Authentication, onboarding, family linking (PRD §5.1–5.2) — P0

All ❌:
- No phone OTP, no Firebase Auth, no `google-services.json`, no `App Check`.
- No onboarding flow, no role selection (Son/Daughter, Parent, Just Me), no logout, no account deletion (only local "Erase data", which is not the PRD's account deletion).
- No family linking: no QR/token generation, no concept of `childId`/`parentId`/`links/{linkId}`, no consent review/approval flow, no unlink/revoke, no token expiry/replay defence.
- No backend of any kind: no Cloud Functions (`family.ts`, `sos.ts`, `location.ts`, `notifications.ts`, `news.ts`, `subscriptions.ts`, `security.ts`), no Firestore rules, no emulator tests.

### 3.7 Home dashboard (PRD §5.3)

🟡 Partial. `home_screen.dart` shows: finish-setup items (contact, name, location permission with rationale), the SOS button, Call 112, Safe Walk, Contacts, an active-Safe-Walk banner, Settings. It does **not** show Phone Finder, Elder Guard, News entries, family/parent status cards, or any "protection health" state. It does not fabricate data (good).

### 3.8 Settings & account controls (PRD §5.9)

🟡 Partial: name, language (system/en/hi/bn), SOS options (siren on/off, repeat 5/10/15/off, shake on/off with sensor-unavailable note), SOS history link, erase local data, version + "Made in Kolkata". Missing: notification preferences, location-sharing/family-consent controls, privacy controls, logout, account deletion. Version label is **0.2.0** (`lib/config/app_info.dart`, `pubspec.yaml`), PRD proposes **1.0.0** (bump deliberately when the PRD feature set ships).

### 3.9 UX / accessibility (PRD §6)

🟡 Mostly aligned: PRD colours + Material 3 + 16 px cards + large buttons + icon+text status (never colour-only). Missing: any UI verification at large font scales, no widget/golden tests, no screenshots. `SosButton` semantics label concatenates button label + hint. Locale coverage is 92 keys — a small fraction of what the full PRD surface needs.

### 3.10 Technical architecture & data model (PRD §7–8)

| PRD component | Status |
|---|---|
| Flutter 3.50 / Dart, Provider, Material 3 | ✅ |
| Kotlin native: `MainActivity` only (stock) | 🟡 No `SosForegroundService`, `LocationForegroundService`, `SirenService`, `BootReceiver`, `BatteryReceiver`, `SmsMethodChannel`, `SensorMethodChannel` |
| Firebase Auth / Firestore / FCM / Cloud Functions / App Check | ❌ (zero references in the repo) |
| Data model `users, links, alerts, sos, emergencyContacts, locations/history, safetyNews, subscriptions, deviceCommands, deviceSettings` | ❌ None exist as Firestore/collections. Local equivalents: `EmergencyContact`, `SosEvent`, `LocationSnapshot`, `SafeWalkSnapshot` in `lib/core/models.dart` / `safe_walk_store.dart` |
| Project structure | Diverges from PRD §7.3 (`lib/core`, `lib/state`, `lib/platform`, `lib/ui/...` instead of `lib/services`, `lib/providers`, `lib/models`, `lib/screens`) — functionally fine, but any PRD-literal code review will note it |

### 3.11 Offline, reliability, failure handling (PRD §11)

✅ Good: persist-first ordering is enforced by test; no-GPS / denied / service-off / no-contacts / composer-fail all have explicit, honest states; corrupt storage never crashes the flow (tested); UI never says "sent". ❌ Missing because features are missing: Firebase outage/retry, idempotent sync, duplicate-notification prevention, offline location queue, conflict resolution, low-battery events.

### 3.12 Testing & QA (PRD §13)

| Requirement | Status |
|---|---|
| Unit tests for logic | ✅ 60 cases across 8 files (phone, contact rules, SMS text, SOS engine order/failure, siren, repeat, shake detector/controller, Safe Walk engine & persistence) |
| Widget tests | ❌ |
| Security test scenarios (unauthorized reads, token replay, forged consent/entitlements, emulator rules tests) | ❌ (no backend/rules to test yet) |
| Resilience scenarios half-possible today | 🟡 offline/no-GPS/no-contacts covered at engine level; OTP, family, news, deletion, subscription flows not buildable yet |
| Device matrix (Pixel, Samsung, OnePlus, Xiaomi, Motorola; Android 10→current) | ❌ No evidence of device testing; `docs/DEVELOPMENT_PLAN.md` lists it as pending |
| CI | ✅ `.github/workflows/android.yml` runs `flutter analyze`, `flutter test`, debug APK |

### 3.13 Monetization, roadmap (PRD §14–15)

❌ Not built: no Google Play Billing, no entitlement model, no free-tier gating (contact cap is 3 for everyone; PRD free tier proposes 1 contact / 1 linked parent), no weekly PDF report, no ads. Roadmap Phase 1 ("internal prototype") is roughly where the repo sits, except even Phase 1 asks for "onboarding, authentication foundation" which do not exist.

---

## 4. Policy & permission posture (PRD §9.3, §10)

This is where the repo is **in the best shape** relative to the PRD:

- Manifest asks only for `INTERNET`, fine+coarse location, and `VIBRATE` (siren feedback) — matches PRD's "conditional/feature-based" stance.
- `SEND_SMS` is **not** requested → uses composer fallback, which is exactly PRD's pre-approval requirement. `READ_SMS`/`RECEIVE_SMS` absent, as required.
- `ACCESS_BACKGROUND_LOCATION`, `READ_CONTACTS`, `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE`, `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED`, `CAMERA`, `RECORD_AUDIO`, `SYSTEM_ALERT_WINDOW`, `BIND_DEVICE_ADMIN`, `BIND_ACCESSIBILITY_SERVICE` are all absent — consistent with the PRD's exclusions for the current scope.
- Note for §5.5 step 6: the siren is implemented in-app only (looping alarm tone via `Ringtone` + `VibrationEffect`), not a foreground service — so it stops if Android kills the app; the UI says "needs the app to stay open".
- `allowBackup="false"`, encrypted storage, no accounts/no network calls (so no data collection today).
- When OTP/notifications/foreground services are added, the permission set will need to grow per PRD §10 — and the Play exception applications in `docs/DEVELOPMENT_PLAN.md` §4 remain prerequisites, not code tasks.

---

## 5. Discrepancies between PRD, `docs/DEVELOPMENT_PLAN.md`, and repo reality

1. **Test count**: docs say 32 tests / "92 localisation keys"; actual is **38 tests**, 92 keys (matches). Docs are stale.
2. **Version**: PRD proposes 1.0.0; repo is `0.1.0+1` (fine for pre-alpha — just note it's a deliberate gap).
3. **Contact cap**: PRD free tier = 1 contact, premium = 3; repo allows 3 unconditionally ("temporary cap" comment in `contact_rules.dart`). Needs a decision once entitlements exist.
4. **Structure**: PRD §7.3 proposes `lib/services`, `lib/providers`, `lib/models`, `lib/screens`; repo uses `lib/core`, `lib/state`, `lib/platform`, `lib/ui`. Neither is "wrong", but pick one before the codebase grows; a PRD-literal tree split would be churn.
5. **`AppDependencies.sosRepository`** is constructed and stored but never read by the UI — SOS history exists in storage and tests only.
6. **Safe Walk honesty** is already documented in-app and in the plan, in line with PRD §5.6's "report which steps succeeded or could not be completed".
7. **PRD §9.1** requires server-side validation; today there is no server, so none of the rules/App Check/rate-limit requirements can be assessed or met.

---

## 6. Gap summary by size (rough)

| Bucket | Items | Rough effort |
|---|---|---|
| **Small, fits current offline scope** | ~~SOS history screen~~ ✅, ~~SOS siren~~ ✅, ~~configurable repeat~~ ✅, ~~shake trigger (foreground)~~ ✅ — still open: widget tests, large-font verification, stale docs fixes | days |
| **Android-native + policy gates** | Foreground services for Safe Walk/location/ongoing siren (`SosForegroundService.kt`, `LocationForegroundService.kt`, `SirenService.kt`, `BootReceiver.kt`), notifications (`POST_NOTIFICATIONS`), background location rationale & Play declarations, SMS exception application | 1–2 sprints + external review lead time |
| **Backend shelf** | Firebase project, Auth phone OTP + App Check, Firestore schema + security rules + emulator tests, Cloud Functions (family, sos, location, notifications, news, subscriptions, security), FCM, Play Billing verification, account deletion workflow | multiple sprints |
| **New product surfaces** | Onboarding + role selection, family linking (QR/token, consent, revoke), Phone Finder screen + history, Elder Guard (education, link checker with Web Risk, reporting, trusted apps), News feed + curation pipeline, premium/reports, ads (News only), web dashboard (later phase) | the bulk of PRD §5.1–5.9 |

---

## 7. PRD items still open (PRD §17) — not solvable in code

SEND_SMS exception · background-location approval & disclosure UX · map provider/cost · local persistence tech & encryption choice (repo has chosen `flutter_secure_storage`, PRD leaves it open) · final premium pricing · retention periods · news curation ownership · emergency/legal review · analytics & consent · web dashboard scope. Also `applicationId` is still `com.surakshaapp.suraksha` with a TODO in Gradle — permanent after first Play upload.

---

## 8. Suggested order if you want to keep building against this PRD

1. **Fix the small things that are already in scope** — done: history screen, siren, repeat, shake, SOS settings, docs, tests. Remaining: widget tests, large-font check, docs/version hygiene.
2. **Foreground service + notifications** for Safe Walk/Phone Finder — unlocks PRD §5.6/5.7 without a backend.
3. **Firebase foundation** (Auth OTP + App Check + Firestore rules + emulator tests) and **family linking with consent/revocation** — PRD §5.1–5.2, highest-risk consent surface.
4. **Phone Finder**, then **Elder Guard**, then **News** (needs backend + policy decisions first).
5. **Billing / premium** only after the above (PRD §18 priority order).

Each step should come with the security scenarios in PRD §13.3 once a backend exists.
