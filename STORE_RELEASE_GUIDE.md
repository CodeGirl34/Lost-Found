# Publishing Lost & Found Campus

What's already done in the code:

* **Delete account**: Profile → Delete account (password check, then deletes posts, categories, profile and login).
* **Report a post / block a person**: the ⋯ button on someone else's post.
  Reports go to the `reports` collection, and reported posts and blocked people are hidden for that user.
* **Community rules**: people must tick "I agree to the community rules" to sign up.
* **Android release signing**: reads `android/key.properties` (git-ignored).
* **App icons**: Android (including the adaptive icon) and iOS. Store graphics are in `store_assets/`.
* **Privacy policy + account-deletion page**: `store_pages/`, ready for Firebase Hosting.
* `ITSAppUsesNonExemptEncryption = false` in iOS Info.plist (no encryption question on every upload).

Costs: **Google Play** costs US$25 once. The **Apple Developer Program** costs US$99 a year.

---

## Step 0: Do these first (for both stores)

1. **Put your email in the web pages.** In `store_pages/privacy.html` and
   `store_pages/delete-account.html`, replace every `YOUR_CONTACT_EMAIL`.
2. **Publish the new database rules and the pages** (the new code needs the new rules):
   ```bash
   firebase deploy --only firestore:rules,hosting
   ```
   Your links will be:
   * Privacy policy: `https://lost-and-found-campus-284f4.web.app/privacy.html`
   * Account deletion: `https://lost-and-found-campus-284f4.web.app/delete-account.html`
   * Support / marketing: `https://lost-and-found-campus-284f4.web.app/`
3. **Test on a real phone:**
   ```bash
   flutter clean && flutter pub get
   flutter run --release
   ```
   Check: sign up (rules checkbox), post with photo, report and block from a second account,
   delete account.
4. **Make a reviewer account.** Sign up with a real email you control, verify it, and add
   2–3 posts. Both stores ask for a login they can use.
5. **Take screenshots** (at least 3–4: Lost board, post details, Post form, Profile).
   * Play: any phone, 2–8 screenshots.
   * Apple: use the largest iPhone simulator (e.g. iPhone 16 Pro Max), and press **⌘S** in Simulator.
     App Store Connect shows which sizes it needs. The app currently supports iPad too
     (`TARGETED_DEVICE_FAMILY = "1,2"`), so Apple will also ask for iPad screenshots. Set Xcode →
     Runner → General → Supported Destinations to iPhone only if you'd rather skip them.

**Moderation (your job after launch):** Firebase console → Firestore → `reports`. Check new
reports at least daily (the rules promise review within 24 hours). Delete posts that break the
rules, and disable repeat offenders under Authentication → Users → ⋮ → Disable account.

**Every new upload** needs a higher build number in `pubspec.yaml`:
`version: 1.0.0+1` → `1.0.0+2` → `1.0.1+3` …

---

## A. Google Play

### A1. Account
Sign up at <https://play.google.com/console/signup> (personal account, $25, ID check).
New personal accounts must run a **closed test with at least 12 testers for 14 days in a row**
before they can publish to everyone. Line up 12+ friends with Android phones now.

### A2. Create your upload key (once, keep it forever)
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```
If `keytool` isn't found, use Android Studio's:
`"/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"`.

Create `android/key.properties` (it's git-ignored):
```
storePassword=THE_PASSWORD_YOU_CHOSE
keyPassword=THE_PASSWORD_YOU_CHOSE
keyAlias=upload
storeFile=/Users/janaadham/upload-keystore.jks
```
**Back up `upload-keystore.jks` and the password** somewhere safe (not in git).

### A3. Build
```bash
flutter build appbundle --release
```
The file to upload is `build/app/outputs/bundle/release/app-release.aab`.

### A4. Play Console
1. **Create app**: name "Lost & Found Campus", App, Free.
2. **App content** (left menu → Policy → App content). Fill in every section:
   * Privacy policy → the privacy.html link
   * App access → "All or some functionality is restricted" → give the reviewer email + password
   * Ads → No
   * Content rating → questionnaire (say **yes** to "users can interact / share content")
   * Target audience → 18+ (or 13+; do **not** pick children)
   * Data safety → see the table below
   * Government app / Financial features / Health → No
3. **Store listing**:
   * Short description (≤80 chars): `Pin what you lost or found on campus and get it back.`
   * Full description: a few paragraphs about Lost/Found boards, photos, folders, karma
   * App icon: `store_assets/play_store_icon_512.png`
   * Feature graphic: `store_assets/play_feature_graphic_1024x500.png`
   * Phone screenshots
4. **Testing → Closed testing → Create track** → upload the `.aab` → add testers
   (email list) → copy the opt-in link and send it to them. They must tap "Become a tester"
   and install from Play.
5. After **14 days with 12+ testers**: Dashboard → **Apply for production** → answer the
   questions → once approved, create a Production release (promote the same build).

**Data safety answers**

| Data type | Collected | Shared with 3rd parties | Optional? | Purpose |
|---|---|---|---|---|
| Personal info → Email address | Yes | No | Required | App functionality, Account management |
| Personal info → Name | Yes | No | Required | App functionality |
| Personal info → User IDs | Yes | No | Required | App functionality, Account management |
| Photos and videos → Photos | Yes | No | Optional | App functionality |
| App activity → Other user-generated content (posts) | Yes | No | Required | App functionality |

Data is encrypted in transit: **Yes**. Users can request deletion: **Yes**, delete-account link.
No location, no ads, no analytics.

---

## B. Apple App Store (needs this Mac + Xcode)

### B1. Account
Enroll at <https://developer.apple.com/programs/enroll/> ($99/year, Apple ID with
two-factor). Approval can take a day or two.

### B2. Signing in Xcode
```bash
open ios/Runner.xcworkspace
```
Runner target → **Signing & Capabilities** → tick *Automatically manage signing* → Team: your
account. The Bundle Identifier stays `com.jana.lostAndFoundCampus` (it matches Firebase).

### B3. Create the app record
<https://appstoreconnect.apple.com> → Apps → **+ New App** → iOS, name "Lost & Found Campus"
(if taken, try "Lost & Found Campus Board"), language, Bundle ID `com.jana.lostAndFoundCampus`,
SKU `lostfoundcampus1`.

### B4. Build and upload
```bash
flutter build ipa --release
```
Then upload `build/ios/ipa/*.ipa` with Apple's free **Transporter** app (Mac App Store),
or open `build/ios/archive/Runner.xcarchive` in Xcode → Distribute App → App Store Connect.
The build shows up in App Store Connect after about 10–30 minutes.

### B5. Fill in the listing
* **App Information**: category Utilities (or Lifestyle). Age rating questionnaire: say yes to
  user-generated content. Privacy Policy URL = privacy.html link.
* **App Privacy** (nutrition label). Data collected, all *linked to the user*, *not used for
  tracking*, purpose *App Functionality*:
  Contact Info → Email Address, Name · User Content → Photos, Other User Content ·
  Identifiers → User ID.
* **Version page**: screenshots, description, keywords
  (`lost,found,campus,university,student,lost and found`), support URL = the site link,
  pick the uploaded build.
* **App Review Information**: sign-in required → reviewer email + password. Notes, for example:
  > Students post items they lost or found on campus. To report a post or block a user,
  > open any post by another user and tap the ⋯ button. Reports are stored in our database and
  > reviewed within 24 hours. Users must accept the community rules at sign-up.
  > Account deletion: Profile tab → Delete account.
* **Submit for Review**. Review usually takes 1–3 days. If it's rejected, read the message,
  fix the issue, bump the build number, upload again and reply in Resolution Center.

Tip: use **TestFlight** (same upload) to try the real build on your iPhone before you submit.
