# My Grocery by Nestiy: App Store update guide

My Grocery is the app already on the App Store as **Nestiy** (bundle ID `com.nestiy.app`). This
update renames it and removes Finance (now in the separate My Wallet app). Everything below is
what to check, paste or choose in App Store Connect (https://appstoreconnect.apple.com), in order.
Use the newest TestFlight build (the first without in-app purchases).

## The story for App Review

My Grocery is the **free mobile companion of nestiy.com**. It shows and edits the same grocery
lists as the website, with the same Nestiy account. It has **no in-app purchases**. It never shows
prices for Nestiy, plans, memberships or anything to buy from Nestiy, and it never points anywhere
to buy. When an account reaches one of its limits, the app only says which limit was reached.

This fits Apple guideline **3.1.3(f), "Free stand-alone apps"**: a free app that goes with a paid
web service needs no in-app purchase, as long as there's no purchasing inside the app and no call
to action to buy outside it. Keep it that way in every update: no plans, memberships, Pro,
"upgrade" or links to buy in the app, its screenshots or its App Store text. (Ask Nestiy shows
**shop prices for groceries**; that's the feature, not a sale, and is fine.)

## Files you upload (folder `store/`)

| What | File(s) | Size |
| --- | --- | --- |
| Screenshots, iPhone 6.9" (required) | `store/appstore/iphone-large/01-dashboard.png` … `09-receipt.png` | 1320 × 2868 |
| Screenshots, iPhone 6.3" (optional) | `store/appstore/iphone/01-dashboard.png` … `09-receipt.png` | 1206 × 2622 |
| Screenshots, iPad 13" (required: the app is on iPad) | `store/appstore/ipad/01-dashboard.png` … `09-receipt.png` | 2064 × 2752 |

No review screenshots: there are no in-app purchases. Replace **all** the old screenshots,
including any that show Finance or budgets.

The app stays on iPad: it is already on the App Store for iPad, and Apple doesn't let an update
take that away.

---

## Step 0. Before you start (checklist)

- [ ] **Website v84 is live on nestiy.com.** Terms of Use no longer describe App Store
      subscriptions, and Privacy Policy section 17 (My Grocery) says the app has no in-app
      purchases. Check https://www.nestiy.com/terms.html: section 5 has only "5.1 One account,
      every Nestiy product".
- [ ] **Live `api/config.php`:** `com.nestiy.app` is in `apple_client_ids` (Sign in with Apple), and
      both Google clients the app uses are in `google_app_client_ids`
      (`482392428890-n358j9em…` and `482392428890-h7l1sv51…`).
- [ ] **Demo account for App Review:** a normal (not admin) nestiy.com account you keep, e.g.
      `appreview@nestiy.com`, with 2 grocery groups and a few items, some below their low-stock
      limit so the shopping list has something in it. Sign in to it once on TestFlight to check.
- [ ] **Sign-ins work on the TestFlight build:** email, Sign in with Apple and Sign in with Google.
- [ ] **In-app purchases:** if you created `com.nestiy.app.pro.monthly` / `.yearly` in App Store
      Connect, leave them unsubmitted (or remove them). Don't add any to this version.

---

## Step 1. App Information (left menu → General → App Information)

| Field | Value |
| --- | --- |
| Name (30 max) | `My Grocery by Nestiy` |
| Subtitle (30 max) | `Home stock & shopping list` |
| Primary category | Food & Drink (or keep the current one) |
| Secondary category | Shopping |

Renaming keeps the app's ratings, reviews and every existing user (it's the same bundle ID).
No App Store Server Notifications URL is needed for this app.

## Step 2. Pricing and Availability

Price: **Free**. Nothing else changes.

---

## Step 3. App Privacy (left menu → App Privacy)

Privacy Policy URL: `https://www.nestiy.com/privacy-policy.html` (section 17 is My Grocery).
Every data type: *Used for* **App Functionality** only, *linked to the user* **Yes**, *tracking* **No**.

| Category | Data type | Why |
| --- | --- | --- |
| Contact Info | Name | The account's display name (also shown to family members) |
| Contact Info | Email Address | The sign-in email (also shown to family members) |
| User Content | Photos or Videos | Item photos the user adds |
| User Content | Other User Content | Grocery groups and items |
| Identifiers | User ID | The Nestiy account ID |
| Identifiers | Device ID | The notification token for "Running low" notifications |

Remove if they're still listed: **Financial Info** (from when the app had Finance), **Purchases**
and **Payment Info**. Tracking: **No**. Then **Publish**.

---

## Step 4. Version page (left menu → iOS App → the new version)

### 4a. Screenshots (drag in 01 to 09 for each device; replace the old ones)

| # | Caption |
| --- | --- |
| 01 | Know what's running low |
| 02 | Groceries, neatly grouped |
| 03 | Update stock in a tap |
| 04 | Your shopping list, ready |
| 05 | Cheapest shop first |
| 06 | Shop together as a family |
| 07 | Add items in seconds |
| 08 | Light and dark themes |
| 09 | Scan the receipt |

### 4b. What's New

```
Nestiy is now My Grocery, all about your home's groceries.
• Scan your receipt after shopping: Eggi finds your items on it and, once you confirm, updates your stock
• Eggi learns how long each item lasts and reminds you before it runs out
• Meet Eggi, your new home helper
• Share your list with family: invite them as admins or members
• Ask Nestiy finds the cheapest shop for an item, cheapest first
• Faster item photos; tap one to see it large
• A fresh look, with light and dark themes
Budgets and spending have moved to our new My Wallet app. They're safe on nestiy.com; sign in there with the same account.
```

### 4c. Promotional text (170 max)

```
Your nestiy.com grocery lists on your phone: know what's running low, get a ready shopping list, find the cheapest shop and share it all with your family.
```

### 4d. Description (4000 max)

```
My Grocery brings your nestiy.com grocery lists to your phone. Sign in with your Nestiy account (or create one for free) and keep track of what you have at home, with Eggi, your friendly helper, by your side.

KNOW WHAT'S RUNNING LOW
• Group your groceries the way your home works: fridge, pantry, bathroom, cleaning
• Give each item a low-stock limit; Nestiy tells you when it runs low
• Update stock in a tap, or scan an item's QR code

SCAN THE RECEIPT AFTER YOU SHOP
• Take a photo of your receipt: Eggi finds your items on it
• Check the list and the amounts, then update your stock in one tap

KNOWS WHEN THINGS RUN OUT
• Eggi learns how long each item lasts from how often you restock it, and you can change it
• A reminder before something runs out, and it goes on your shopping list

YOUR SHOPPING LIST, READY
• Everything below its limit or running out, grouped and ready to share
• Tick items off as you shop

ASK NESTIY: CHEAPEST SHOP FIRST
• Ask Nestiy searches shops near you for an item and lists their products and prices, cheapest first
• Tap a shop to open its page

SHOP TOGETHER AS A FAMILY
• Invite family by WhatsApp, Messages, email or a link
• Admins can change everything; members update what's in stock
• "Running low" notifications for everyone in the family

ONE ACCOUNT, EVERYWHERE
• The same Nestiy account and lists as nestiy.com
• Sign in with Apple, Google or email
• Light and dark themes
• No ads, no tracking

Terms of Use: https://www.nestiy.com/terms.html
Privacy Policy: https://www.nestiy.com/privacy-policy.html

Questions or ideas? Write to hello@nestiy.com.
```

### 4e. Keywords (100 max)

```
grocery,shopping list,pantry,stock,inventory,family,household,price,compare,fridge,groceries,home
```

### 4f. URLs and copyright

| Field | Value |
| --- | --- |
| Support URL | `https://www.nestiy.com/#contact` |
| Marketing URL (optional) | `https://www.nestiy.com` |
| Copyright | `2026 Nestiy` |

### 4g. Build

Build → **+** → the newest TestFlight build. There is no "In-App Purchases and Subscriptions"
section to fill in; if one shows, leave it empty.

### 4h. App Review Information

| Field | Value |
| --- | --- |
| Sign-in required | **Yes** |
| User name / Password | the demo account (step 0) |
| Contact | your name, phone and email |

**Notes** (paste):

```
My Grocery (formerly Nestiy) is the free mobile companion of nestiy.com: the same Nestiy account and the same grocery lists as the website. The demo account above has sample groups and items. Budgets and spending moved from this app to our separate My Wallet app; the app shows a one-time notice about it.

Sign-in: email, Sign in with Apple and Sign in with Google. A free account can be created in the app. To delete an account: Settings → Delete Account.

Account limits: the app contains no in-app purchases and no prices for our service, plans, memberships, or links or calls to action to buy anything (guideline 3.1.3(f)). Nestiy accounts have usage limits (1 family member, 2 grocery groups, 10 items in each group, and 10 Ask Nestiy searches a month), which the website sets for each account; a family shares its owner's limits. When one is reached, the app only shows a notice saying which limit was reached.

Family: Settings → Family → Invite a family member makes a one-time code and link that can be shared with any app. The other person joins with their own Nestiy account.

Receipt scan: Dashboard → "Back from shopping?" (or the receipt button on the Shopping List). The photo is sent to our server, where Google's Gemini reads it and matches its lines to the user's items; the photo isn't kept. The app shows the matches for the user to check, and the stock changes only after they confirm.

How long items last: the app learns from restocks how long each item lasts (shown on each item, and changeable), and the server sends a "Running out soon" notification and puts the item on the shopping list a few days before.

Ask Nestiy: on the shopping list, "Ask Nestiy" looks up shop prices for a grocery item in the user's country (from their profile), cheapest first, and opens the shop's page. Only the item name and country are sent to Google's Gemini. There are no ads and no tracking.
```

### 4i. Version Release

Choose **"Manually release this version"**, then **Add for Review** → **Submit to App Review**.

---

## Step 5. What App Review checks, and how My Grocery meets it

| Guideline | How My Grocery meets it |
| --- | --- |
| 2.1 App completeness | Demo account with sample data; all links open |
| 2.3.1 Hidden features | The review notes list the account limits openly |
| 2.3.3 Screenshots | Real app screens of the current version, with no Finance |
| 3.1.1 / 3.1.3(f) Payments | Free companion to nestiy.com: nothing sold, no plans, memberships, purchase buttons, links or calls to action to buy. The limit notice only says which limit was reached |
| 4.8 Login services | Sign in with Apple next to Google and email |
| 5.1.1(v) Account deletion | Settings → Delete Account |
| 5.1.1 Privacy policy | nestiy.com/privacy-policy.html, section 17 My Grocery |

### If App Review writes back

- **3.1.1 / 3.1.3 (payments)**: reply that My Grocery is a free companion app to nestiy.com
  (3.1.3(f)): it contains no purchases and no calls to action to buy, and the limit notice only
  says which limit was reached.
- **2.1 "unable to sign in"**: check the demo account and `apple_client_ids`, then reply "Resolved".
- Anything else: paste their message to me and I'll draft the reply and any fix.

---

## Making the screenshots again (after the app changes)

```bash
flutter test test/store_screenshots_test.dart --update-goldens --dart-define=STORE_SHOTS=../store/raw
python3 store/frame.py
```

`store/raw/` has the same screens without captions.
