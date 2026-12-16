# My Grocery by Nestiy: Google Play guide (new version, new name)

> **December 2026: Android is a NEW Play app, `com.nestiy.mygrocery`** (owner's decision, 16 Dec 2026).
> The old "Nestiy" listing (`com.nestiy.app`) stays as it is (unpublish it once the new app is live).
> For the new app:
> 1. Play Console → **Create app**: name **My Grocery by Nestiy**, default language English, App, Free,
>    tick the declarations.
> 2. **Test and release → Production** (or Internal testing first) → **Create new release** → upload the
>    `my-grocery-<version>-<code>.aab` from GitHub (Actions → Android App Bundle → the run → Artifacts).
>    On the first upload choose **Use Google-generated key** (Play App Signing). Google takes our upload
>    key (SHA-1 `03:E0:2B:69…`) as this app's upload key, so later uploads just work.
> 3. Fill in the store listing, App content and Data safety with the answers below (Steps 4–5); they
>    are the same for the new app. Images: `store/appstore/android/`, `android-tablet/`, `store/play/`.
> 4. After the first upload: **App integrity → App signing** → copy the **App signing key certificate**
>    SHA-1 → Firebase console → project **nestiy-6a9d7** → Project settings → Android app
>    **com.nestiy.mygrocery** → **Add fingerprint**. That turns on Google sign-in on Android (no new build).
> 5. Send for review. Steps 1–3 below (upload key reset etc.) were for the old listing and no longer apply.


The app on Google Play keeps its package name **`com.nestiy.app`**, so this is an **update** of the
existing app (the one called "Nestiy"): everyone who has it just gets the update, and its ratings and
reviews stay. Version **2.0.0** renames it **My Grocery by Nestiy**, moves Finance to the separate
My Wallet app, and adds families, receipt scanning, run-out reminders and the Nestiy helper.

| What | iPhone | Android |
| --- | --- | --- |
| Build | `ios-testflight.yml` (uploads to TestFlight) | `android-aab.yml` ("Android App Bundle"): builds a signed `.aab` you download and upload yourself |
| Signing | Apple certificate | Upload key (`my-grocery-upload.jks`); Google signs the app for users |
| Store answers | `store/APP_STORE_LISTING.md` | this file (plus the App Store texts it points to) |
| Images | `store/appstore/iphone*/`, `ipad/` | `store/appstore/android/` (phone, 1080 × 2160), `android-tablet/` (10", 1600 × 2560), `store/play/` (icon, feature graphic) |

The app sells nothing and has no buy links (the free companion of nestiy.com), so Google Play
Billing isn't needed. Keep it that way, as on the App Store.

---

## Step 1. The upload key (once)

Google only accepts an `.aab` signed with the app's **upload key**.

1. Play Console → **Nestiy** (the existing app) → **Test and release → App integrity → App signing**.
   Note the **Upload key certificate** SHA-1.
2. Open the GitHub build run (Actions → Android App Bundle → the run → job **aab** → step
   "Install the upload key"). It prints the SHA-1 of the key it signed with.
3. **Same SHA-1:** nothing to do.
   **Different SHA-1** (the app was uploaded before with another key): either
   - put the **old** upload key in the GitHub secrets instead (if you still have it), or
   - on the same App signing page choose **Request upload key reset**, reason "I lost my upload key"
     or "I want to use a new key", and attach **`upload_certificate.pem`** (sent to you with
     `my-grocery-upload.jks`). Google usually approves in 1–2 days; then upload.
4. The four GitHub secrets (Settings → Secrets and variables → Actions) are in
   `MY_GROCERY_PLAY_SECRETS.txt`: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
   `ANDROID_KEY_ALIAS` (`upload`), `ANDROID_KEY_PASSWORD`. Without them the build is named
   `…-NOT-FOR-PLAY` and Google will refuse it.

## Step 2. Get the build

GitHub → `nestiysg/nestiymainapp` → **Actions → Android App Bundle → Run workflow** (branch
`claude/eloquent-keller-t5mqko`), or tell me "Build Android". After about 10 minutes open the run,
download the artifact under **Artifacts** and unzip it: `app-release.aab`.

Version: name **2.0.0** (from `pubspec.yaml`), version code **200 + the run number** (e.g. 202).
Google needs a higher version code than the last upload. If Play Console says the code is already
used or too low, run the workflow again and type a bigger number in **Version code** (Play Console →
App bundle explorer shows the last one).

## Step 3. Test it first (Internal testing, no review, minutes)

1. Play Console → the app → **Test and release → Testing → Internal testing → Create new release**.
2. Upload `app-release.aab`. Release name: `2.0.0`. Release notes: the text in Step 6.
3. **Next → Save → Start rollout to Internal testing.**
4. **Testers** tab → add your Gmail address (an email list) → copy the opt-in link → open it on your
   Android phone → **Accept → Download it on Google Play**.
5. Check: sign in with email, and with **Google** (see "Google sign-in" below); open Groups, mark an
   item Not available, scan a receipt, open the Shopping List from the cart on the Dashboard.

## Step 4. Change the name and the store listing

Play Console → **Grow users → Store presence → Main store listing** (or "Store listing"):

| Field | Answer |
| --- | --- |
| App name (30) | `My Grocery by Nestiy` |
| Short description (80) | `Know what's running low, scan receipts and share the grocery list with family.` |
| Full description (4000) | the App Store description (`store/APP_STORE_LISTING.md`, step 5d), with one change: "Sign in with Apple, Google or email" → **"Sign in with Google or email"** (Apple sign-in is iPhone only) |
| App icon (512 × 512) | `store/play/app-icon-512.png` |
| Feature graphic (1024 × 500) | `store/play/feature-graphic-1024x500.png` |
| Phone screenshots (2–8) | `store/appstore/android/`: delete the old ones (they show Nestiy and Finance), then upload 8 of the 9; suggested **01, 02, 03, 04, 05, 06, 07, 09** (or swap one for 08-dark) |
| 10-inch tablet screenshots | `store/appstore/android-tablet/` (1600 × 2560): delete the old ones, upload 8 of the 9 (same choice as the phone) |
| 7-inch tablet screenshots | optional: the same `android-tablet/` images work, or leave empty (delete old Finance ones) |
| Video | none |

**Save.** The new name and listing show only after Google reviews the update (Step 7).

The name on the phone's home screen already says **My Grocery** in the new build.

**Store settings** (Store presence → Store settings):
- App category: **Food & Drink**. Tags: Grocery list, Shopping list, Home & household (choose up to
  5 that fit).
- Email `hello@nestiy.com`, website `https://www.nestiy.com`, phone empty.

## Step 5. App content (Policy and programmes → App content): check every row

The app changed (Finance is gone; receipt photos and families are new), so open each item and update it:

| Section | Answer |
| --- | --- |
| Privacy policy | `https://www.nestiy.com/privacy-policy.html` (section 17 is My Grocery) |
| Ads | **No**, my app does not contain ads |
| App access | **All or some functionality is restricted** → "Demo account": the demo email and password (the same as for App Review, e.g. `appreview@nestiy.com`), note "Sign in with email on the first screen." |
| Content rating | Start a new questionnaire (the old one was for an app with Finance): category **All other app types** → violence, sexuality, language, controlled substances, gambling: **No** → users interact or exchange content: **Yes** (a grocery list is shared with family members the owner invites) → shares location: **No** → digital purchases: **No**. Result: Everyone / PEGI 3. |
| Target audience | **18 and over** (not designed for children) |
| News app | No |
| Financial features | **My app doesn't provide any financial features** (budgets moved to My Wallet). If it was answered before for Finance, change it. |
| Health | No health features |
| Government app | No |
| Advertising ID | **No** (the app doesn't use it) |
| Data safety | Step 5b |

### 5b. Data safety

- Collects or shares required user data: **Yes**. Encrypted in transit: **Yes**.
- Account creation: **Username and password** and **OAuth** (Google). Users can ask for deletion:
  **Yes**: in the app (Settings → Delete Account); delete URL
  `https://www.nestiy.com/privacy-policy.html`.
- For **each** type below: *Collected* ✔, *Shared* ✘, *Processed ephemerally* ✘ (receipt photos ✔,
  see below), purposes **App functionality** and **Account management** only.

| Category | Data type | Required? | What it is |
| --- | --- | --- | --- |
| Personal info | Name | Required | the account's display name (shown to family members) |
| Personal info | Email address | Required | sign-in email (shown to family members) |
| Personal info | User IDs | Required | the Nestiy account ID |
| Photos and videos | Photos | Optional | item photos the user adds; receipt photos the user scans (read on our server and not kept: tick **Processed ephemerally** for receipts if asked separately) |
| App activity | Other user-generated content | Required | grocery groups and items, how long items last, restock history |
| Device or other IDs | Device or other IDs | Optional | the notification token for "Not available" and "Running out soon" notifications |

Remove anything left from the old app: **Financial info** (purchase history, other financial info).
Don't add: location, contacts, app activity/analytics, crash logs, advertising ID.

## Version 2.0.2 (the Glass look)

Upload `my-grocery-2.0.2-208.aab` (or later) as a new release, replace the phone and 10-inch
tablet screenshots with the new ones in `store/appstore/android/` and `android-tablet/`, and use
these release notes:
```
A fresh new look: calm glass cards and a floating tab bar, in light and dark. Your shopping list opens on All, each item shows when it was last stocked, and the Dashboard graph shows how many items you stocked each day.
```

## Step 6. Release notes ("What's new", 500 max)

```
Nestiy is now My Grocery, all about your home's groceries. Mark items available or not in a tap, scan your receipt after shopping and Nestiy updates your list, get reminded before things run out, and share your list with your family. Budgets and spending moved to our new My Wallet app; your data is safe on nestiy.com.
```

## Step 7. Publish (Production)

1. Test and release → **Production → Create new release** (or, from Internal testing: the release →
   **Promote release → Production**).
2. Upload `app-release.aab` if it isn't there (it is when promoted), release name `2.0.0`,
   release notes from Step 6.
3. Rollout: 100 % (or start at 20 % and raise it after a day or two: **Staged rollout**).
4. **Next → Save → Go to Publishing overview → Send changes for review.** Google reviews the build,
   the new name and listing together: usually a few hours to 3 days.
5. If **Managed publishing** is on (Publishing overview), press **Publish** after approval.
   Otherwise it goes live when approved.

Before you send it: website **v116** must be live on nestiy.com (as for the App Store).

## Google sign-in on Android

The app uses the Firebase project `nestiy-6a9d7`, which has two Android OAuth clients for
`com.nestiy.app` (SHA-1 `5E:80:E0:76:…:AB:32:0` and `F7:A9:88:7C:…:42:AE:9`). Google sign-in
works for the Play build when the **App signing key certificate** SHA-1 (Play Console → App
integrity → App signing) is one of them. If Google sign-in fails on the Internal testing build
("sign-in failed" or error 10): Firebase console → project `nestiy-6a9d7` → Project settings →
Android app `com.nestiy.app` → **Add fingerprint** → paste the App signing key SHA-1 (and the
upload key's), then try again (no new build needed).

## Making the images again (after the app changes)

```
flutter test test/store_screenshots_test.dart --update-goldens --dart-define=STORE_SHOTS=../store/raw
python3 store/frame.py          # store/appstore/{iphone,iphone-large,ipad,android,android-tablet}/
python3 store/feature_art.py    # store/featuring/ and store/play/
```
