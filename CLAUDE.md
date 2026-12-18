# My Grocery (Nestiy app)

This app is **My Grocery** (App Store identity `com.nestiy.app`, kept so existing users just update).
Its Finance part moved to the separate **My Wallet** app (`nestiysg/MyWallet`, `com.nestiy.mywallet`)
and is removed from this app (the Dashboard's "Budgets have moved" notice was removed too, owner, Dec 2026).
Both apps use the same nestiy.com accounts and data.

Membership (owner's decision, Nov 2026, as My Wallet): **no in-app purchases and no talk of Pro, free
plans, prices for Nestiy or buying anywhere in the app**, its screenshots or its App Store text. It is
the free mobile companion of nestiy.com (App Review 3.1.3(f)); memberships are bought only on
nestiy.com. Account limits (1 family member, 2 grocery groups, 10 items per group, 10 Ask Nestiy
searches a month; a family shares its owner's limits; nestiy.com Admin → Plans & pricing) are enforced
by grocery.php / family.php (402 `plan_limit`). Only then does the app show a notice
(`lib/modules/membership/membership_notice.dart`, `showIfLimitReached`) saying which limit was
reached, plus one plain-text line, exactly "Manage your account at nestiy.com"
(`membershipNoticeAccountLine`; owner, 1 Dec 2026, the same in every Nestiy app): not tappable, not a
link. Never the server's own message, and no buy, upgrade, Pro, plan, price, membership or trial words.
`test/membership_notice_test.dart` checks the line is there (plain text) and no sales words appear. The look is the **Glass theme** (owner, 7 Dec 2026), the
Nestiy benchmark from My Wallet (`nestiysg/mywallet` docs/glass-theme/README.md), values copied
exactly (final, My Wallet build 38 / fa0a8f3): `AppTheme.glass(radius:)` = one plain colour
(#FBFCFB / #282E2B) with `GlassRim` (a zero-size BoxBorder: graded rim + inner highlight), no
shadows anywhere except the selected green (radius 22 tiles, 24 big cards, 20 rows); a list's rows
sit together in ONE glass card with thin dividers; tinted notices keep their tint with `GlassRim`;
glass goes on a Container/DecoratedBox, never an `Ink` (it would paint under the background); `GlassBackground` behind every page (the tabs get it
from HomePage), the floating frosted `GlassTabBar` (content scrolls behind it, `extendBody`),
`AppTheme.glassField` for fields, `GlassSegmented`/`GlassProgress` when a choice bar or bar is
needed. Sheets and dialogs stay solid. Main buttons and `AddFab` keep My Wallet's green gradient.

Character: drawn with the **Eggi** art (owner's decision, Nov 2026, as the website):
`assets/eggi/<pose>.webp`, 512 px copies of `brand/eggi/webp` in the website repo, shown through
`NestiyImage` (`NestiyPose`). **Its name in every text is Nestiy** (owner, 29 Nov 2026: "The character
name should be Nestiy. Not Eggi"): "Tip from Nestiy", "Hi, I'm Nestiy!", store captions. Never write
"Eggi" in the app or its store texts. `test/character_name_test.dart` fails on Eggi/Fairy or "Nestiy App"
in any app text and checks the app names (iPhone display + bundle name, Android label: My Grocery). The earlier
character's images stay in `assets/nestiy/` (never delete a character's files) but aren't bundled.

Receipt scan and run-out reminders (website v113): `lib/modules/receipt/` sends a receipt photo to
grocery.php `receipt_scan` (Gemini matches its lines to the items); the person checks the list and
confirms before `receipt_apply` marks them available (the Dashboard offers the scan even with no
items yet, website v122; the group picker can make a new group); lines matching nothing can be ticked
and added as new items to a group the person picks (`item_save`). Items show only **Available /
Not available** (owner's decision, Nov 2026; `AvailabilityToggle`, `GroceryApi.setAvailable`): the
server's count and limit stay but the app never shows or asks for quantities. New items from a receipt get no
group picked in advance, and names lose counts/prices (`stripCount`, `ReceiptNewItem.tidy`). Lists
reload themselves after any change and when the app comes back (`DataChangeService`, `LiveRefresh`:
quiet reload, numbered loads so a late or doubled answer never duplicates rows). The character is one size
everywhere (`NestiyImage.standardSize`; the 512 px webp files share one face size and position). Each item has `usageDays` (learnt from restocks,
or set by owner/admins in `usage_sheet.dart`) and `isRunningOut`; running-out items are on the
shopping list (`ItemModel.isNeeded`) and the server's daily job sends "Running out soon".
The Dashboard shows the last 30 days of how much of the list was stocked (`stock_trend_chart.dart`,
grocery.php `stock_history`): a glowing light-green curve straight on the Groceries glass card (Glass
theme: no separate panel).
In the same graph (owner: "merge two graphs into one"), sky-blue bars of the items stocked each day
(`StockDay.restocked`, website v147) with a legend; the total /
needed numbers under the graph were removed (owner, Dec 2026). Items show "Last stocked …"
(`lastStockedLabel`). The shopping list (cart) starts on **All** (every group's items that ran
out or are running out; `CategoryLowStockController.allGroup`), then each group.

App Store: `store/APP_STORE_LISTING.md` has every App Store Connect answer. Screenshots are the real
screens with sample data (`test/store_screenshots_test.dart` → `store/raw/`), framed with captions
and Nestiy by `store/frame.py` → `store/appstore/{iphone,iphone-large,ipad}/`. The app stays on
iPad (it was already on the App Store for iPad).

Google Play: a **new app, package `com.nestiy.mygrocery`** (owner, 16 Dec 2026: the old "Nestiy"
listing `com.nestiy.app` waited too long in review). The iPhone app stays `com.nestiy.app`. Firebase
(nestiy-6a9d7) has the Android app `1:482392428890:android:7772ac899755cd61f1a363`
(`google-services.json`, `firebase_options.dart`); after the first upload add Play's app signing SHA-1
there for Google sign-in. Upload key: `my-grocery-upload.jks` (SHA-1 03:E0:2B:69…).
`store/PLAY_STORE_GUIDE.md` has the steps. `.github/workflows/android-aab.yml` builds the signed `.aab` (upload key in the
ANDROID_* secrets) for the owner to upload; images in `store/appstore/android/` (1080 × 2160) and
`store/play/` (`store/feature_art.py`). Build it only when the owner asks.

Firebase Analytics (owner, Dec 2026), iPhone only and minimal, so Google Ads can count installs
(automatic `first_open`): `firebase_analytics` in the existing Firebase project `nestiy-6a9d7`,
`$FirebaseAnalyticsWithoutAdIdSupport = true` in `ios/Podfile` (no advertising ID, no AdSupport,
no tracking prompt), Info.plist `GOOGLE_ANALYTICS_DEFAULT_ALLOW_AD_PERSONALIZATION_SIGNALS` and
`FirebaseAutomaticScreenReportingEnabled` false. No events or user IDs are logged from Dart. On Android
it's off (`firebase_analytics_collection_deactivated`) and the AD_ID permission is removed.
`.github/workflows/build-check.yml` builds both (unsigned, no upload) and checks both points.
App Store privacy: Usage Data → Product Interaction (store/APP_STORE_LISTING.md, Step 3).

Uploads to TestFlight only with the owner's approval each time (the workflow runs from the Actions tab
or a testflight-* tag, never on push).

# Nestiy brand

## Character: Nestiy

All Nestiy products share one character, **Nestiy**: a glowing, egg-shaped peach body wearing a
matte salmon-coral house-roof hat with a blue chimney pipe, with dot eyes, a smile, rosy cheeks,
small arm nubs, stubby legs and iridescent butterfly wings on both sides. The brand guide and the
official design (`brand/NESTIY_CHARACTER.md`, `brand/nestiy-turnaround.jpg`) live in the website
repo.

**Never replace the official Nestiy logo** (the green house with the leaf, `assets/logo*.png` and
`assets/images/logo.svg`) with the character. Splash screens, sign-in screens, headers and other
places for the logo keep it as it is; the character goes alongside it.

**Exception, app icon (owner's request, Oct 2026):** the launcher icon is the owner's own artwork,
a soft 3D green house-shaped basket full of groceries on a light-blue square
(`assets/icon/app_icon_original.jpg`), not the official logo. Keep it. `assets/icon/app_icon.png`
is the same artwork reframed as a full square, plus Android adaptive layers; rebuild the icons with
`dart run flutter_launcher_icons`.

**Whenever you create or change graphics** (icons, splash screens, illustrations, empty states,
onboarding, store artwork), read the brand guide first and use Nestiy as described there.

In the app, the character (called Nestiy, Eggi art) is in `assets/eggi/<pose>.webp`. Show it through
`lib/shared/widgets/nestiy.dart`: `NestiyImage`, `NestiyTip` (closable guidance) and
`NestiyMessage` (empty, loading and error states). Add a pose by copying another official render
from `brand/eggi/` in the website repo; don't redraw the character.
