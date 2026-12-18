# Suraksha backend (Sprint 3a)

Firebase: Firestore + Cloud Functions (TypeScript, Node 22, region `asia-south1` Mumbai).
Nothing here needs the Flutter app yet. It defines **who may see what**, and is tested on its own.

## Who can see what
| Data | Owner | Linked family member |
|---|---|---|
| Profile (name) | read/write name, language | read **only while link is active** |
| Location (latest + history) | read/write | read **only if owner switched "location" on** |
| SOS events | create / mark safe | read one SOS **only if owner switched "SOS alerts" on** |
| Sharing grant (the two switches) | switch on/off, delete | read own grant, cannot change |
| Links, alerts, invites, rate limits, premium | read own (links/alerts/premium) | functions write everything |

Linking never turns anything on. Both switches start **off**.

## Family linking flow (all in Cloud Functions, never trusted to the app)
1. Family member who wants to see safety info → `createInvite` → single-use code (QR), valid **15 min**. Only a SHA-256 hash is stored.
2. Parent scans → `previewInvite` shows who is asking (consumes nothing).
3. Parent taps Approve → `approveInvite` creates the link + a grant with both switches **off**.
4. Parent turns on "location" and/or "SOS alerts" in the app (the only writes a client may make to the grant).
5. Either person → `unlink` ends it at once. The parent can also delete the grant directly.

Protections: expired / used / own-code / malformed codes all return the **same** error; rate limits on every call; a link is one document per pair (no duplicates); retries of an SOS do not duplicate (stable id; identical retry is accepted) and each (SOS, viewer) pair is notified once.

## Deviations from PRD section 8 (on purpose)
- `locationConsent` lives in the per-viewer **grant**, not `deviceSettings`, so consent is per person and revocable per person.
- `links.childId` = the person who can *view*; `links.parentId` = the person who owns the data and approved. Roles typed by users are never used for access decisions.

## Run the tests (in your Codespace)
```bash
bash backend/scripts/test_functions.sh   # 6 logic tests, ~20 s
bash backend/scripts/test_rules.sh       # 32 security-rules tests in the Firestore emulator
```
The rules tests include attackers: forged links and grants, strangers, a linked viewer without consent, consent switched off, replays, out-of-range locations, self-granted premium.

## One-time Firebase setup (you do this in the console)
1. console.firebase.google.com → **Add project**.
2. **Upgrade to Blaze** (needed for phone sign-in SMS and Functions) and set a **budget alert** right away.
3. **Firestore Database → Create → production mode → location `asia-south1` (Mumbai)**. Cannot be changed later.
4. **Authentication → Sign-in method → Phone → Enable.** Add **test phone numbers** (free testing). Under *Settings → SMS region policy* **allow India only** (blocks SMS-pumping fraud).
5. **Project settings → Add Android app**, package name **`com.surakshaapp.suraksha`** (permanent). Download `google-services.json` and send it to me (it is not a password, but see the warning below).
6. Create `.firebaserc` in the repo root: `{"projects":{"default":"YOUR-PROJECT-ID"}}`
7. Deploy:
```bash
npm i -g firebase-tools
firebase login --no-localhost
firebase deploy --only firestore:rules,firestore:indexes
firebase deploy --only functions
```
Leave `ENFORCE_APP_CHECK=false` in `backend/functions/.env` until the app sends App Check tokens, then set it to `true`.

## Known gaps / next
- **Phone sign-in on Android needs a stable app signature.** GitHub Actions makes a new debug key on every build, so the SHA fingerprints you register in Firebase would not match. Fix before app sign-in: one fixed debug keystore stored as a GitHub secret.
- No account-deletion function yet (users cannot delete their own profile via rules, by design).
- SOS push text is English only; location is deliberately never put in the push.
- Premium history gating, news ingestion and purchase verification are later sprints.
