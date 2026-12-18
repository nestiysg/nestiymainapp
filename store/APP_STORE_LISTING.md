# My Grocery by Nestiy: App Store submission guide

Everything to check, paste or choose in App Store Connect (https://appstoreconnect.apple.com), in
order. My Grocery is the app already on the App Store as **Nestiy** (bundle ID `com.nestiy.app`,
iPhone and iPad). This update is **version 2.0.0**: it renames the app, moves Finance to the
separate My Wallet app, and adds families, receipt scanning, run-out reminders and the Nestiy helper. Use the
newest TestFlight build (**119 or later**: Available / Not available items, new items from a
receipt, the Groups tab and the shopping list on the Dashboard). It needs nestiy.com **website
v116** live first.

## Version 2.0.2 (the Glass look): what to change in App Store Connect

2.0.0 and 2.0.1 are approved / submitted. For 2.0.2:

1. App Store tab → **+** next to "iOS App" → version `2.0.2`.
2. **Screenshots**: replace them with the new **01 to 09** from `store/appstore/iphone-large/`
   (6.9"), `iphone/` (6.3", optional) and `ipad/` (13"). Header and Search Results artwork are unchanged.
3. **What's New in This Version**:
   ```
   • A fresh new look: calm glass cards and a floating tab bar, in light and dark.
   • Your shopping list opens on All, and each item shows when it was last stocked.
   • The Dashboard graph shows how many items you stocked each day.
   • Small improvements and fixes.
   ```
4. **Build**: **126 or later** (version 2.0.2).
5. **App Privacy**: if not already done for 2.0.1, add Usage Data → Product Interaction (Step 3).
6. Everything else (name, description, keywords, review notes) stays as below.

## Version 2.0.0: what to change in App Store Connect

1. App Store tab → **+** next to "iOS App" → version `2.0.0`.
2. **App Information** (Step 1): new name and subtitle.
3. **What's New in This Version** (Step 5c).
4. **Screenshots**: delete all the old ones (they show Nestiy and Finance) and upload the new
   **01 to 09** for iPhone 6.9" and iPad 13" (Step 5a). Featuring artwork: upload the Header and
   Search Results images (Step 5a+).
5. **App Privacy**: update it as in Step 3 (remove Financial Info, Purchases, Payment Info), then
   **Publish** it before submitting.
6. **Build**: choose the newest build (Step 5g). Review notes: paste the text in Step 5i.
7. Make sure nestiy.com runs website **v116** before you press Submit (receipt scan, new items from
   a receipt, run-out reminders, the Dashboard graph and the right item counts need it).

## The story for App Review

My Grocery is the **free mobile companion of nestiy.com**. It shows and edits the same grocery
lists as the website, with the same Nestiy account. It has **no in-app purchases**. It never shows
prices for Nestiy, plans, memberships or anything to buy from Nestiy, and it never points anywhere
to buy. When an account reaches one of its limits, the app says which limit was reached and adds
the plain-text line "Manage your account at nestiy.com" (not a link, nothing to tap; owner, 1 Dec 2026).

This fits Apple guideline **3.1.3(f), "Free stand-alone apps"**: a free app that goes with a paid
web service needs no in-app purchase, as long as there's no purchasing inside the app and no call
to action to buy outside it. Keep it that way in every update: no plans, memberships, Pro,
"upgrade" or links to buy in the app, its screenshots or its App Store text. (Ask Nestiy shows
**shop prices for groceries**: that's the feature, not a sale, and is fine.)

## Files you upload (folder `store/`)

| What | File(s) | Size |
| --- | --- | --- |
| Screenshots, iPhone 6.9" (required) | `store/appstore/iphone-large/01-dashboard.png` … `09-receipt.png` | 1320 × 2868 |
| Screenshots, iPhone 6.3" (optional) | `store/appstore/iphone/01-dashboard.png` … `09-receipt.png` | 1206 × 2622 |
| Screenshots, iPad 13" (required: the app is on iPad) | `store/appstore/ipad/01-dashboard.png` … `09-receipt.png` | 2064 × 2752 |
| Featuring artwork, Header | `store/featuring/header-5244x2950.png` | 5244 × 2950 |
| Featuring artwork, Search Results | `store/featuring/search-results-3840x1646.png` | 3840 × 1646 |
| App icon (only if a form asks; normally it comes from the build) | `store/appstore/app-icon-1024.png` | 1024 × 1024 |

No review screenshots: there are no in-app purchases. The app stays on iPad: it is already on the
App Store for iPad, and Apple doesn't let an update take that away.

---

## Step 0. Before you start (checklist)

- [ ] **Website v116 is live on nestiy.com** (merged as WebSite#61, which includes v113–v115;
      upload the zip after a backup).
      Open the My Grocery Dashboard once afterwards: the 30-day graph should show today.
      Check https://www.nestiy.com/privacy-policy.html: section 17 "My Grocery" mentions the
      receipt scan and says the app has no in-app purchases.
- [ ] **Live `api/config.php`:** `com.nestiy.app` is in `apple_client_ids` (Sign in with Apple), and
      both Google clients the app uses are in `google_app_client_ids` (`482392428890-n358j9em…`
      and `482392428890-h7l1sv51…`).
- [ ] **The daily job runs** (Admin → System check → "Daily job"): it sends "Running out soon".
- [ ] **On the TestFlight build, sign in all three ways:** Sign in with Apple, Google and email.
      Sign in with Apple failing is the most common rejection.
- [ ] **Demo account for App Review:** a normal (not admin) nestiy.com account you keep, e.g.
      `appreview@nestiy.com`, with a strong password. Give it **2 grocery groups** (e.g. Fridge,
      Pantry) with **8–10 items each** (the free limits are 2 groups and 10 items a group), a few
      marked Not available so the shopping list has something in it, and **1 family
      member** (a second account you keep). Include **Fresh Milk, Eggs and Rice**: the review notes
      ask the reviewer to scan a receipt with those. Sign in to it once on TestFlight to check.
- [ ] **Try the receipt scan once** on TestFlight with a real receipt from your shop: the items it
      finds, then Update.
- [ ] **Links in the app open** (Settings): About Us, Privacy Policy, Contact Support.
- [ ] **https://www.nestiy.com/#contact** shows the contact form and email (it's the Support URL).
- [ ] **No subscriptions or in-app purchases:** if you created `com.nestiy.app.pro.monthly` /
      `.yearly` in App Store Connect, leave them unsubmitted (or remove them). Don't add any to
      this version.
- [ ] **Agreements:** App Store Connect → Business → Agreements. Nothing "Pending".

---

## Step 1. App Information (left menu → General → App Information)

| Field | Value |
| --- | --- |
| Name (30 max) | `My Grocery by Nestiy` |
| Subtitle (30 max) | `Home stock & shopping list` |
| Primary category | Food & Drink |
| Secondary category | Shopping |
| Content rights | "No, it does not contain, show, or access third-party content" |
| Age rating | 4+ (step 4) |

Renaming keeps the app's ratings, reviews and every existing user (it's the same bundle ID). No App
Store Server Notifications needed (nothing is sold in the app).

---

## Step 2. Pricing and Availability (left menu → Monetization → Pricing and Availability)

- Price: **Free** (USD 0). No in-app purchases.
- Availability: keep as it is (or all countries and regions).

---

## Step 3. App Privacy (left menu → App Privacy)

- **Privacy Policy URL:** `https://www.nestiy.com/privacy-policy.html` (section 17 is My Grocery)
- **Do you or your third-party partners collect data from this app?** Yes

Choose these data types. For **every** one the answers are the same:
*Used for:* **App Functionality** only. *Linked to the user's identity:* **Yes**. *Used for tracking:* **No**.

| Category | Data type | Why |
| --- | --- | --- |
| Contact Info | Name | The account's display name (also shown to family members) |
| Contact Info | Email Address | The sign-in email (also shown to family members) |
| User Content | Photos or Videos | Item photos the user adds, and receipt photos the user scans (read on our server, not kept) |
| User Content | Other User Content | Grocery groups and items, how long items last, restock history |
| Identifiers | User ID | The Nestiy account ID |
| Identifiers | Device ID | The notification token for "Not available" and "Running out soon" notifications |

**Plus one more, for Firebase Analytics** (added Dec 2026: answer this when you submit the first build with it, after build 122;
only so Google Ads can count installs, `first_open`), with *different* answers:

| Category | Data type | Used for | Linked to identity | Tracking |
| --- | --- | --- | --- | --- |
| Usage Data | Product Interaction | **Analytics** and **Developer's Advertising or Marketing** (measuring our own install ads) | **No** | **No** |

(The website team suggested "Third-Party Advertising"; Apple's list says that is for showing other
companies' ads in the app, which My Grocery doesn't do, while measuring *our* ads with Google Ads is
"Developer's Advertising or Marketing". Choose that one.) The analytics uses no advertising ID
(`FirebaseAnalyticsWithoutAdIdSupport`) and sets no user ID, so it's not linked and not tracking; the
app shows no tracking prompt.

Remove if they're still listed: **Financial Info** (from when the app had Finance), **Purchases**
and **Payment Info**. Do **not** choose: Location, Contacts, Browsing/Search History, Health,
Diagnostics, Advertising Data.
- Location: Ask Nestiy uses the country in the account's profile, not the phone's location.
- Purchases, Payment Info: the app sells nothing and handles no payments.

**Tracking:** No (no ads in the app, no advertising ID, no data brokers). Then **Publish**.

---

## Step 4. Age Rating (App Information → Age Rating → Edit)

Answer **None** / **No** to everything:

| Question | Answer |
| --- | --- |
| Parental controls, age assurance | No |
| Unrestricted web access | No (in-app pages are only nestiy.com's About, Privacy Policy and contact form; shop pages open in Safari) |
| User-generated content shared with others | No (a grocery list is shared only with family members the owner invites) |
| Messaging or chat | No |
| Advertising | No |
| Violence, sexual content, profanity, horror, drugs, alcohol, tobacco | None |
| Medical or wellness topics | No |
| Gambling, simulated gambling, contests, loot boxes | None / No |

Result: **4+**.

---

## Step 5. Version page (left menu → iOS App → 2.0.0 Prepare for Submission)

### 5a. Screenshots

Delete the old screenshots, then upload **01 to 09** in order (drag them in; App Store Connect
keeps the file order).

| Tab in App Store Connect | Folder | Size | |
| --- | --- | --- | --- |
| iPhone 6.9" (or "iPhone with Dynamic Island, large") | `store/appstore/iphone-large/` | 1320 × 2868 | required |
| iPhone 6.3" | `store/appstore/iphone/` | 1206 × 2622 | optional (App Store Connect scales the 6.9" ones) |
| iPad 13" | `store/appstore/ipad/` | 2064 × 2752 | required (the app runs on iPad) |

| # | Caption on the image |
| --- | --- |
| 01 | Know what's running low |
| 02 | Groceries, neatly grouped |
| 03 | Available or not, in a tap |
| 04 | Your shopping list, ready |
| 05 | Cheapest shop first |
| 06 | Shop together as a family |
| 07 | Add items in seconds |
| 08 | Light and dark themes |
| 09 | Scan the receipt |

No App Preview video needed.

### 5a+. Header and Search Results artwork

In the artwork box with the **Header** and **Search Results** tabs:
- **Header** tab → **Upload** → `store/featuring/header-5244x2950.png`
- **Search Results** tab → **Upload** → `store/featuring/search-results-3840x1646.png`

Then **Preview** to check the crop. The artwork has no text: Nestiy celebrating, the basket icon
artwork, soft green bubbles and the Dashboard's glowing stock line. The important parts are in the
middle, so Apple's crops keep them. To make them again: `python3 store/feature_art.py`.

### 5b. Promotional text (170 max)

```
Know what's running low, scan your receipt to restock in one tap, get reminded before things run out, and share your grocery list with your family.
```

### 5c. What's New in This Version

```
Nestiy is now My Grocery, all about your home's groceries.
• Scan your receipt after shopping: Nestiy finds your items on it and, once you confirm, marks them available or adds new ones to your list
• Nestiy learns how long each item lasts and reminds you before it runs out
• A 30-day graph of how well stocked your home has been
• Share your list with family: invite them as admins or members
• Ask Nestiy finds the cheapest shop for an item, cheapest first
• Faster item photos; tap one to see it large
• Meet Nestiy, a fresh look, and light and dark themes
Budgets and spending have moved to our new My Wallet app. They're safe on nestiy.com; sign in there with the same account.
```

### 5d. Description (4000 max)

```
My Grocery brings your nestiy.com grocery lists to your phone. Sign in with your Nestiy account (or create one for free) and keep track of what you have at home, with Nestiy, your friendly helper, by your side.

KNOW WHAT'S RUNNING LOW
• Group your groceries the way your home works: fridge, pantry, bathroom, cleaning
• Mark each item Available or Not available in a tap, or scan its QR code
• Anything not available goes straight on your shopping list
• A 30-day graph shows how well stocked your home has been

SCAN THE RECEIPT AFTER YOU SHOP
• Take a photo of your receipt: Nestiy finds your items on it
• Check the list, then mark everything available in one tap
• Something new on the receipt? Add it to your list and choose its group

KNOWS WHEN THINGS RUN OUT
• Nestiy learns how long each item lasts from how often you restock it, and you can change it
• A reminder before something runs out, and it goes on your shopping list

YOUR SHOPPING LIST, READY
• Everything not available or running out, grouped and ready to share
• Tick items off as you shop

ASK NESTIY: CHEAPEST SHOP FIRST
• Ask Nestiy searches shops near you for an item and lists their products and prices, cheapest first
• Tap a shop to open its page

SHOP TOGETHER AS A FAMILY
• Invite family by WhatsApp, Messages, email or a link
• Admins can change everything; members mark what's available
• "Not available" notifications for everyone in the family

ONE ACCOUNT, EVERYWHERE
• The same Nestiy account and lists as nestiy.com
• Sign in with Apple, Google or email
• Light and dark themes
• No ads, no tracking

Terms of Use: https://www.nestiy.com/terms.html
Privacy Policy: https://www.nestiy.com/privacy-policy.html

Questions or ideas? Write to hello@nestiy.com. We'd love to hear from you.
```

### 5e. Keywords (100 max, comma separated, no spaces after commas)

```
grocery,shopping list,pantry,stock,inventory,receipt,family,household,fridge,groceries,home,price
```

### 5f. URLs and copyright

| Field | Value |
| --- | --- |
| Support URL | `https://www.nestiy.com/#contact` |
| Marketing URL (optional) | `https://www.nestiy.com` |
| Copyright | `2026 Nestiy` |

### 5g. Build

Build → **+** → choose the newest build (**119 or later**, version 2.0.0). It won't ask about
encryption: `ITSAppUsesNonExemptEncryption` is NO in the app (only the standard HTTPS built into
iOS).

There is no "In-App Purchases and Subscriptions" section to fill in. If App Store Connect shows
one, leave it empty.

### 5h. General App Information

- App icon: from the build.
- Version: `2.0.0`
- Copyright: `2026 Nestiy`
- Routing app coverage file: none.

### 5i. App Review Information

| Field | Value |
| --- | --- |
| Sign-in required | **Yes** |
| User name | the demo account email (step 0), e.g. `appreview@nestiy.com` |
| Password | its password |
| Contact: first and last name, phone, email | yours |
| Attachment | none needed |

**Notes** (paste):

```
My Grocery (formerly "Nestiy") is the free mobile companion of nestiy.com: it shows and edits the same grocery lists as the website, with the same Nestiy account (also shared with our My Wallet app). The demo account above has sample groups and items. Budgets and spending moved from this app to our separate My Wallet app.

Sign-in: email, Sign in with Apple and Sign in with Google are on the sign-in screen. New users can also create a free account in the app. To delete an account: Settings → Delete Account.

Account limits: the app contains no in-app purchases and no prices for our service, plans, memberships, or links or calls to action to buy anything (guideline 3.1.3(f)). Nestiy accounts have usage limits (1 family member, 2 grocery groups, 10 items in each group, and 10 Ask Nestiy searches a month), which the website sets for each account; a family shares its owner's limits. The demo account is at its group limit, so adding a third group shows the notice. When a limit is reached, the notice shows which limit was reached and the plain-text line 'Manage your account at nestiy.com', not a link.

Items are simply marked Available or Not available (Groups tab → a group → tap the status); anything not available or running out is on the Shopping List (the cart at the top of the Dashboard).

Receipt scan: Dashboard → "Back from shopping?" (or the receipt button at the top of the Shopping List). The photo is sent to our server, where Google's Gemini reads it and matches its lines to the user's items; the photo isn't kept. The app shows the matches for the user to check; lines that match nothing can be added as new items to a group the user picks. Nothing changes until they confirm. To test it, photograph any supermarket receipt that lists milk, eggs or rice (the demo account has these items).

How long items last: the app learns from restocks how long each item lasts (shown on each item, and the owner can change it). A few days before an item should run out, it goes on the shopping list and our server sends a "Running out soon" notification. The Dashboard shows a 30-day graph of how much of the list was stocked.

Family: Settings → Family → Invite a family member makes a one-time code and link that can be shared with any app. The other person joins with their own Nestiy account; admins can change everything, members only mark items available or not.

Ask Nestiy: on the Shopping List, "Ask Nestiy" looks up shop prices for a grocery item in the account's country (from the profile), cheapest first; tapping a shop opens its page in Safari. Only the item name and country are sent to Google's Gemini.

Notifications ("Not available" and "Running out soon") are sent by our server through Firebase Cloud Messaging. There are no ads and no tracking.
```

### 5j. Version Release

Choose **"Manually release this version"**, so you pick the launch day after approval.

Then **Add for Review** (top right) → **Submit to App Review**.

---

## Step 6. Export compliance

Nothing to answer: `ITSAppUsesNonExemptEncryption` is `NO` in the app.

---

## Step 7. What App Review checks, and how My Grocery meets it

| Guideline | How My Grocery meets it |
| --- | --- |
| 2.1 App completeness | Demo account with sample data; all links open; no placeholder content |
| 2.3.1 Hidden features | The review notes list the account limits and every feature openly |
| 2.3.3 Screenshots | Real app screens of the current version, with no Finance |
| 3.1.1 / 3.1.3(f) Payments | A free companion app to nestiy.com: nothing is sold in the app, and no prices for our service, plans, memberships, purchase buttons, links or calls to action to buy. The limit notice says which limit was reached and the plain-text line 'Manage your account at nestiy.com' (not a link) |
| 4.2 Minimum functionality | Native lists, QR scanning, receipt scanning, notifications, family sharing |
| 4.8 Login services | Sign in with Apple next to Google and email |
| 5.1.1(v) Account deletion | Settings → Delete Account deletes the account and its data |
| 5.1.1 Purpose strings | Camera and Photos texts say they're for QR codes, item photos and receipts |
| 5.1.1 Privacy policy | nestiy.com/privacy-policy.html, section 17 My Grocery (covers the receipt scan) |

---

## Step 8. After you submit

### If App Review writes back

Answer in App Store Connect → the app → **App Review** (the message thread). Review is paused until
you reply.
- **2.1 "We were unable to sign in"**: check the demo account works and Sign in with Apple is set
  (`apple_client_ids`). Reply "Resolved" with the account details again.
- **3.1.1 / 3.1.3 (payments)**: reply that My Grocery is a free companion app to nestiy.com
  (3.1.3(f)): it contains no purchases and no calls to action to buy, and the limit notice only
  says which limit was reached. Ask Nestiy shows shop prices for groceries, which isn't a sale.
- **5.1.1 / 5.1.2 about the receipt photo**: reply with the receipt paragraph from the notes (the
  user takes the photo; it's read on our server to match the user's own items and isn't kept;
  nothing changes until the user confirms; Privacy Policy section 17 says so).
- **4.0 / 2.3 about the new name**: reply that the app is the same product, renamed "My Grocery"
  because the budgets part moved to the separate My Wallet app.
- Anything else: paste their message to me and I'll draft the reply and any fix.

### If review is slow (more than 2–3 days in "Waiting for Review")

1. Look for an unanswered message from Apple on the app's **App Review** page, and in your email
   (the Apple Account that owns the developer account).
2. Check **Business → Agreements** for anything pending.
3. If nothing is waiting on you, ask for an expedited review:
   https://developer.apple.com/contact/app-store/?topic=expedite (use it sparingly).

---

## Making the screenshots and artwork again (after the app changes)

```bash
flutter test test/store_screenshots_test.dart --update-goldens --dart-define=STORE_SHOTS=../store/raw
python3 store/frame.py
python3 store/feature_art.py
```

`store/raw/` has the same screens without captions.
