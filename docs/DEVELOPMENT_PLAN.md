# Suraksha – development plan (after PRD v1.0.0 review)

## 1. Honest status of this starter
**Verified in a sandbox (Dart 3.14.3, the same Dart that ships in Flutter 3.50.3):**
- `dart analyze` on all logic code: no issues. 32 unit tests pass: phone validation, contact rules, SMS text, SOS engine order/failure handling, Safe Walk timer, storage corruption.
- Every Dart file parses (syntax). Android manifest patcher tested on two manifest layouts. 92 localisation keys are consistent in en/hi/bn.

**NOT verified (needs your first Codespaces run):**
- That the Flutter UI and plugin code compiles (`flutter analyze`). Plugin APIs were written from knowledge; package versions are resolved at first `pub get`.
- The Android build with AGP 9.x and the chosen plugins; behaviour on real phones.
- Hindi/Bengali wording needs a native-speaker review.

## 2. What the app does today
Long-press SOS with 5 s cancel window · SOS saved locally **before** location/SMS · live or clearly-labelled last-known location · battery with timestamp · prefilled SMS composer (user presses Send; app never claims "sent") · "I am safe" follow-up · one-tap Call 112 · up to 3 emergency contacts (encrypted on device) · Safe Walk 15/30/60 min with extend/finish · language switch · erase local data · no accounts, no network calls.

## 3. Known limitations (shown to the user where relevant)
- **Safe Walk only fires while the app is open.** Android can kill it. Fix = Sprint 2 foreground service.
- SOS repeat every 10 min, siren and shake trigger are not built yet.
- Contacts are typed in, not picked (picker plugin API to be verified).
- Nothing syncs to Firebase yet; SOS history is local only.

## 4. Policy / legal actions to start now (lead time)
| # | Action | Why |
|---|---|---|
| 1 | Apply for Google Play SMS exception for emergency alerts (keep composer fallback) | Approval is case-by-case and temporary |
| 2 | Ask Play support whether adult-child→adult-parent location sharing is an acceptable monitoring app; plan `IsMonitoringTool` flag + persistent notification | Gates family linking and Phone Finder |
| 3 | DPDP counsel: age gate, consent notice, parental consent under 18, SOS disclaimers | Obligations fully apply from 13 May 2027 |
| 4 | Decide `applicationId` before first upload | Permanent |
| 5 | Replace Google News RSS plan (licensed API / publishers / government advisories) | RSS terms are personal, non-commercial |
| 6 | Use Web Risk (not Safe Browsing) for the URL checker | Safe Browsing API is non-commercial |

## 5. Next sprints
**Sprint 2 – make it reliable:** foreground service for Safe Walk timeout; "protection health" screen (battery optimisation / OEM autostart guidance); SOS repeat (configurable, rate-limited); local siren; contact picker; widget tests; real-device matrix incl. Xiaomi, Samsung, Vivo, Oppo, Realme.
**Sprint 3 – family:** Firebase Auth (phone OTP with App Check), Firestore rules + emulator tests, family link (expiring single-use token + explicit consent), SOS sync with idempotent IDs.
**Sprint 4 – Elder Guard & news:** education content, Web Risk checker, links to 1930 / cybercrime.gov.in / Sanchar Saathi, news from an approved source.

## 6. Decisions needed from you
1. Final `applicationId` / brand domain.
2. Free-tier contact cap (PRD: 1; starter allows 3 until billing exists).
3. Who reviews Hindi/Bengali strings.
4. News source choice.
