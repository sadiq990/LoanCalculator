# Loan Tracker — App Store compliance report (2026-12-12)

Tool: app-store-preflight 1.2.0, App Review Guidelines of 2026-10-16. 1,774 checks: static code and config audit only.
Full report: `.preflight/20261212-1056/PREFLIGHT_REPORT.md` (gitignored).
**This lowers rejection risk. It guarantees nothing: App Review decides.**

## Verdict: NOT READY to submit today — blocker fixed in code, pages not live yet

**Update (same day):**
- Privacy, terms and support pages were added in `docs/` for GitHub Pages.
- The app links now point to https://sadiq990.github.io/LoanCalculator/.
- Support contact is GitHub Issues; there is no email yet.
- Covered by `test/app_links_test.dart`.
- The pages go live only after these branches are pushed and merged to main and GitHub Pages is turned on (main, /docs).

| ❌ FAIL | ⚠️ WARN | 🌐 ASC | ✋ MANUAL | ✅ PASS | ➖ NA |
|---|---|---|---|---|---|
| 10 | 35 | 530 | 88 | 216 | 895 |

How the counts were reached:
- The 10 FAILs share one cause, below.
- 11 WARNs were fixed in this pass. Their verdict files still say WARN; the table below lists them.
- Each failure was checked by one auditor; there was no separate skeptic pass.

### Blocker (guidelines 1.5, 2.1, 5.1.1, 5.1.2)

`lib/core/constants/app_links.dart:5-15` holds placeholder values:
- privacy, terms and support URLs on `loantracker.example.com`
- a placeholder support email

Settings opens these links externally, so the reviewer lands on a dead page. Also, the Privacy and Terms screens show `support@loantracker.app`, which is a different address.

**Fix:**
1. Host a privacy policy and a support page. GitHub Pages or Notion is enough.
2. Give me the URLs and a real email. I will replace the constants and make the emails consistent. You enter the same values in App Store Connect.

## Simplicity / 4.2 minimum functionality / 4.3 spam

- **4.2: PASS.** This is a real, useful tool, not a thin wrapper. It has loan tracking, payment logging, amortization, statistics, Face ID/PIN lock, and JSON/PDF/CSV export and backup.
- **4.3: MANUAL, moderate risk.** Loan calculators are a saturated category.
  - Position the app as a **private, offline loan tracker**, as the screenshot plan already does, not as a "loan calculator".
  - Don't submit a second, similar finance app from the same account. Note that `apps/Borrow` exists.
- **3.2.2(ix) personal loans: NA.** The app shows "does not offer, broker, or originate loans" (`app_disclaimers.dart:7`).

## Fixed in this pass (branch `app-store-preflight/fixes-20261212`)

| Finding | Fix | Check |
|---|---|---|
| Inter downloaded from Google at runtime: contradicts "no third parties" and "Data Not Collected", and the app showed faux-bold text | Inter 400-900 bundled in `assets/fonts`, `google_fonts` removed | analyze + 279 tests; web build loads Inter from local assets |
| PDF export downloaded Noto Sans from Google | PDF uses the bundled Inter (`pdf_service.dart`) | existing ₼ PDF test passes |
| Status bar hidden in the whole app (`UIStatusBarHidden=true`) | Native splash `fullscreen: false`, regenerated | Info.plist |
| Loan database visible in the Files app, bypassing the Face ID lock | Removed `UIFileSharingEnabled` and `LSSupportsOpeningDocumentsInPlace`. Exports use the share sheet, so nothing is lost | Info.plist |
| Passive Face ID purpose string | "Loan Tracker uses Face ID to unlock your private loan and payment records." | Info.plist |
| Every Codemagic upload was build number 1 | `--build-number=$BUILD_NUMBER` | codemagic.yaml |
| iOS deployment target 13.0 | 15.0 | project.pbxproj |
| Home "+" button had no VoiceOver label | `Semantics(label: 'Add loan')` | test/accessibility_test.dart (fails without the fix) |
| Unlabeled back/edit icon buttons; PIN keypad had no button semantics; tabs read as "Home tab" | tooltips, Semantics, label = "Home" | analyze + tests |
| No open-source licenses screen (5.2) | Settings → "Open-Source Licenses" | test/accessibility_test.dart |
| "FaceID/Fingerprint" wording | "Face ID or Touch ID" | — |

## Remaining warnings (not fixed: need a decision or a Mac)

1. **UIScene lifecycle (2.5.1).** Info.plist has no scene manifest. Apple (TN3187) makes UIScene required with SDKs after iOS 26, and Codemagic uses `xcode: latest`. Migrating means following Flutter's "Migrate to UIScene" guide, and the result must be checked on a device. **Highest technical risk.**
2. **file_picker purpose strings.** file_picker compiles photo and music pickers by default, which can trigger an ITMS-90683 warning at upload. Check the Codemagic or App Store Connect email. If it appears, add a Podfile with `PICKER_MEDIA/PICKER_AUDIO = false`.
3. **Contrast.** Amber `#F59E0B` text on white is 2.15:1 and green `#22C55E` is 2.28:1; text needs 4.5:1. Use `#B45309` and `#15803D` for text. This is a design token change.
4. **HIG.**
   - The app has its own Light/Dark switch, while the HIG says to follow the system setting. Keeping "System" as the default is acceptable.
   - The 1.8 s intro plays on every cold start.
5. **Dead code.** `dashboard_screen.dart` and `payoff_simulator_screen.dart` can't be reached. They are no risk, but deleting them is cleaner. Deleting needs your approval.
6. **Hive is not encrypted.** The Files app route is now closed. Encryption is optional.
7. **The Statistics bar chart has no VoiceOver summary.**
8. **Placeholders still in `codemagic.yaml`:** `APP_STORE_APP_ID` and `dev@example.com`.
9. **iPad.** The app is iPhone-only, but it will still run on iPad in compatibility mode. Test once on iPad. Apple silicon Mac and Vision Pro availability can be turned off in App Store Connect.

## Design: is a design pass needed?

Short answer: **not for approval, yes for quality.**
- Nothing in the design should cause a rejection by itself.
- The tab bar, dark mode, safe areas and haptics are fine.
- The font now loads at its true weights.

Recommended before launch (the 4.3 risk makes polish matter):
- Fix contrast (item 3).
- Fix the clipped calculator chips.
- Fix the black divider in the result card.
- Material icons could become SF-style icons.

## Could NOT be checked on Windows

- **No Xcode build or Simulator run, and no `.ipa` binary scan.** The build counts only when Codemagic says so.
- **Not run on a real device.** This covers crashes, Face ID, VoiceOver, Dynamic Type at the largest sizes, iPhone SE layout and the launch screen.
- **Not seen in Apple's tools:** the privacy manifest aggregation in Xcode's privacy report, and signing of Flutter.xcframework.
- **No App Store Connect pass** (skipped): metadata, privacy labels, age rating and category.
- **All screenshots are Chrome renders**, not iPhone captures.

## Update 2 (2026-12-12): release polish (branch `feat/release-polish`)

**App name.** App Store name "Private Offline Tracker". The home-screen name is "Offline Tracker", because iOS truncates names longer than about 12–13 characters.

Remaining warnings, resolved:

| Item | Status |
|---|---|
| 1. UIScene lifecycle | SceneDelegate, scene manifest and FlutterImplicitEngineDelegate added, copied from the Flutter 3.50.2 iOS template. **Needs a Codemagic build and TestFlight launch to confirm.** |
| 2. file_picker purpose strings | Removed. Backup import now uses `file_selector`, which only opens the document picker. Under Swift Package Manager (Flutter's default) file_picker always compiled photo and music APIs. |
| 3. Contrast | New `successText` / `warningText` tokens (#15803D / #B45309, 4.8–5.0:1) on all text. Icons are unchanged. |
| 4. HIG: theme switch and intro | Kept on purpose: the in-app theme defaults to System, and the intro is the requested animated logo, skipped with Reduce Motion. |
| 5. Dead screens | Deleted. |
| 6. Hive not encrypted | Now AES-256. The key is in the Keychain. Old unencrypted data is migrated, and a missing key keeps the data as `.bak`. Tests: `test/encrypted_box_test.dart`. |
| 7. Chart VoiceOver | Text summary added. Test in `test/accessibility_test.dart`. |
| 8. Codemagic | The placeholder email and App ID were removed. Flutter is pinned to 3.50.2. `flutter analyze` no longer fails the build on info lints: before this fix, every CI build would have stopped at that step. |
| Onboarding | Now shows on first launch everywhere. It was skipped on web, which is why it never appeared in Chrome. |
| Result-card divider | Was black. Now uses the theme divider colour. |

**Still open:**
- Primary blue `#3B82F6` on white is 3.68:1. That is fine for bold or large text, but slightly low for 13 px link text.
- Real-device checks.
- App Store Connect entries.
