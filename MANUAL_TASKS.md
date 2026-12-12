# Loan Tracker — manual tasks before submission

Every item marked VERIFY needs your own answer. None of these answers was guessed.

## Blocking

- [ ] Push and merge to main, then GitHub repo → Settings → Pages → Deploy from branch `main`, folder `/docs`. After that, check that the 3 URLs open.
- [ ] Optional: a support email. Until then, support is via GitHub Issues (the repo must stay public).

- [ ] **VERIFY: Privacy policy URL.** Host the page; the in-app text in `lib/screens/privacy_policy_screen.dart` can be the source. Send me the URL.
- [ ] **VERIFY: Terms URL.** Optional for a free app with no accounts. Apple's standard EULA is enough if you don't want your own.
- [ ] **VERIFY: Support URL and support email.** Use one monitored address.
- [ ] Put the same URLs in App Store Connect: Privacy Policy URL and Support URL.

## App Store Connect (later, with the developer account)

- [ ] Bundle ID. The project currently has `com.loancalculator.app`.
- [ ] `APP_STORE_APP_ID` in codemagic.yaml.
- [ ] The publishing email in codemagic.yaml.
- [ ] **VERIFY: App Privacy.** The code shows "Data Not Collected": no network, analytics, tracking or accounts. Confirm this.
- [ ] **VERIFY: Age rating questionnaire.** No objectionable content. Answer the questions yourself.
- [ ] Category: Finance.
- [ ] **VERIFY: Export compliance.** `ITSAppUsesNonExemptEncryption=false`; the only crypto is PBKDF2 PIN hashing. The legal answer is yours.
- [ ] **VERIFY: Name availability.** "Loan Tracker" is generic and may be taken.
- [ ] **VERIFY: Trademark.** Check the name.
- [ ] Mac and Vision Pro availability: turn off if you don't want it.
- [ ] Accessibility Nutrition Labels: claim only what you tested on a device.
- [ ] Review notes. Draft below.

## Device checks (TestFlight)

- [ ] The app launches with no crash. This includes the UIScene risk, item 1 in COMPLIANCE_REPORT.md.
- [ ] Face ID lock: turn it on, then off.
- [ ] Add a loan.
- [ ] Log a payment.
- [ ] PDF and CSV export.
- [ ] Backup import.
- [ ] Test on iPhone SE size and Pro Max size.
- [ ] Test on iPad in compatibility mode.
- [ ] VoiceOver walk through Home, Add loan and Statistics.
- [ ] Larger Text at maximum.
- [ ] Check the build email for an ITMS-90683 purpose-string warning (file_picker).

## Your answers needed

- [ ] **VERIFY:** will you keep the app updated and answer support email?
- [ ] **VERIFY:** are all assets yours or licensed? This covers the icon. Inter uses the SIL Open Font License.
- [ ] **VERIFY:** will another similar finance app (for example Borrow) go out from the same account? That raises 4.3 risk.

## Draft review notes

Loan Tracker is an offline personal loan tracker. No account or login is needed.
- Tap + on Home to add a loan, then open it to log payments and see the amortization schedule.
- The Statistics tab summarizes all loans. The Calculator tab estimates a new loan.
- Settings has an optional Face ID / PIN lock, currency and appearance, plus backup and PDF/CSV export.

All data stays on the device; the app makes no network requests. It does not provide loans, credit or financial advice.
