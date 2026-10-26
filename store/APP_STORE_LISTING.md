# My Grocery by Nestiy: App Store update (with Nestiy Pro subscriptions)

My Grocery is the app already on the App Store as **Nestiy** (bundle ID `com.nestiy.app`). This
update renames it, removes Finance (now in My Wallet), and adds the Nestiy Pro subscriptions.
Everything below is what to set up, paste or choose in App Store Connect
(https://appstoreconnect.apple.com), in order. Use the newest TestFlight build.

Files you upload (all in this repo, folder `store/`):

| What | File(s) |
| --- | --- |
| App screenshots, iPhone 6.9" | `store/appstore/iphone-large/01-dashboard.png` … `09-pro.png` (1320 × 2868) |
| App screenshots, iPhone 6.3" (optional) | `store/appstore/iphone/01-dashboard.png` … `09-pro.png` (1206 × 2622) |
| App screenshots, iPad 13" | `store/appstore/ipad/01-dashboard.png` … `09-pro.png` (2064 × 2752) |
| Subscription review screenshot | `store/review/nestiy-pro-iphone.png` (the same one for both subscriptions) |

The prices in the screenshots (S$9.98 / S$99.98) are the prices you set in step 3. The app
always shows the real App Store price in the buyer's own currency.

---

## Step 0. Before you start (checklist)

- [ ] **Website v79 is live on nestiy.com.** It has My Grocery's free-plan limits, its App Store
      subscriptions, Terms of Use 5.1 and Privacy Policy section 17 (My Grocery). Check:
      https://www.nestiy.com/terms.html shows "5.1 Nestiy Pro subscriptions in the My Wallet and
      My Grocery apps".
- [ ] **Prices on nestiy.com:** Admin → Plans & pricing. If the plans were saved there before,
      set Pro — 1 month to **9.98** and Pro — 12 months to **99.98** and click Save (saved plans
      keep their own prices). Check the My Grocery limits too: family 1, groups 2, items / group
      10, Ask Nestiy / month 10 (blank = no limit).
- [ ] **Paid Apps agreement is active:** App Store Connect → Business → Agreements.
- [ ] **Demo account for App Review:** a normal (not admin) nestiy.com account you keep, e.g.
      `appreview@nestiy.com`, on the **free plan**, with 2 grocery groups and a few items (some
      below their limit, so the shopping list has something in it).

---

## Step 1. App Information (left menu → General → App Information)

| Field | Value |
| --- | --- |
| Name (30 max) | `My Grocery by Nestiy` |
| Subtitle (30 max) | `Home stock & shopping list` |
| Primary category | Food & Drink (or keep the current one) |
| Secondary category | Shopping |

Renaming keeps the app's ratings, reviews and every existing user (it's the same bundle ID).

On the same page, **App Store Server Notifications**:

| Field | Value |
| --- | --- |
| Production Server URL | `https://www.nestiy.com/api/billing.php?action=apple_notify` |
| Sandbox Server URL | `https://www.nestiy.com/api/billing.php?action=apple_notify` |
| Version | **Version 2 Notifications** |

---

## Step 2. Nestiy Pro subscriptions (left menu → Monetization → Subscriptions)

What Pro gives: My Grocery's free plan has 1 family member, 2 grocery groups, 10 items in each
group and 10 Ask Nestiy searches a month; Pro has no limits. A family shares its owner's plan.
Pro belongs to the Nestiy account, so it also works on nestiy.com and in every Nestiy app.

### 2a. Subscription group

Subscription Groups → **+** → Reference name `Nestiy Pro`. Localization → English (U.S.):
Display Name `Nestiy Pro`, App Name Display Options "Use App Name".

### 2b. The two subscriptions (in the group → Subscriptions → **+**)

| Field | Monthly | Yearly |
| --- | --- | --- |
| Reference name | `Nestiy Pro Monthly` | `Nestiy Pro Yearly` |
| Product ID (**must match exactly**) | `com.nestiy.app.pro.monthly` | `com.nestiy.app.pro.yearly` |
| Subscription Duration | 1 Month | 1 Year |
| Price | **SGD 9.98** (Apple fills the other countries) | **SGD 99.98** |
| Family Sharing | Off | Off |
| Display Name (35 max) | `Nestiy Pro Monthly` | `Nestiy Pro Yearly` |
| Description (55 max) | `No limits in My Grocery and every Nestiy app` | `No limits in My Grocery and every Nestiy app` |
| Review Screenshot | `store/review/nestiy-pro-iphone.png` | `store/review/nestiy-pro-iphone.png` |

Review Notes for both:

> Nestiy Pro removes My Grocery's free limits (1 family member, 2 grocery groups, 10 items in each group, and 10 Ask Nestiy price searches a month). It is sold in the app at Settings → Go Nestiy Pro, and when a free limit is reached the app shows a message with "See Nestiy Pro". Pro belongs to the user's Nestiy account, so it also applies on nestiy.com and in our other apps. To test: sign in with the demo account in the App Review Information, open Settings → Go Nestiy Pro, choose Monthly or Yearly and tap Subscribe. Restore purchases and Manage subscription are on the same page.

### 2c. Levels, offers, sandbox

- Subscription levels: **Yearly at level 1**, Monthly at level 2.
- No free trial or offers needed.
- Test in the sandbox (App Store Connect → Users and Access → Sandbox → Test Accounts; then on
  the iPhone: Settings → App Store → Sandbox Account). Open My Grocery from TestFlight, Settings →
  Go Nestiy Pro, Subscribe. You should see "Thank you! Nestiy Pro is on your account."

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
| Purchases | Purchase History | Nestiy Pro subscriptions (product, dates, transaction number from Apple) |
| Identifiers | User ID | The Nestiy account ID |
| Identifiers | Device ID | The notification token for "Running low" notifications |

If **Financial Info** is still listed from when the app had Finance, remove it.

---

## Step 4. Version page (left menu → iOS App → the new version)

### 4a. Screenshots (drag in 01 to 09; replace the old ones)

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
| 09 | No limits with Nestiy Pro |

### 4b. What's New

```
Nestiy is now My Grocery, all about your home's groceries.
• Share your list with family: invite them as admins or members
• Ask Nestiy finds the cheapest shop for an item, cheapest first
• Faster item photos; tap one to see it large
• A fresh look, with light and dark themes
• Nestiy Pro: no limits for you and your family
Budgets and spending have moved to our new My Wallet app. They're safe on nestiy.com; sign in there with the same account.
```

### 4c. Promotional text (170 max)

```
Know what's running low, get a ready shopping list, find the cheapest shop with Ask Nestiy, and share it all with your family.
```

### 4d. Description (4000 max)

```
My Grocery keeps track of what you have at home, with Nestiy, your friendly helper, by your side.

KNOW WHAT'S RUNNING LOW
• Group your groceries the way your home works: fridge, pantry, bathroom, cleaning
• Give each item a low-stock limit; Nestiy tells you when it runs low
• Update stock in a tap, or scan an item's QR code

YOUR SHOPPING LIST, READY
• Everything below its limit, grouped and ready to share
• Tick items off as you shop

ASK NESTIY: CHEAPEST SHOP FIRST
• Ask Nestiy searches shops near you for an item and lists their products and prices, cheapest first
• Tap a shop to open its page

SHOP TOGETHER AS A FAMILY
• Invite family by WhatsApp, Messages, email or a link
• Admins can change everything; members update what's in stock
• "Running low" notifications for everyone in the family

NESTIY PRO (OPTIONAL)
• My Grocery is free to use. Nestiy Pro removes the free limits: unlimited family members, grocery groups, items and Ask Nestiy searches
• Pro comes with your Nestiy account, so it's Pro on nestiy.com and in every Nestiy app too
• Monthly or yearly subscription, charged to your Apple Account. It renews automatically unless you turn off auto-renew at least 24 hours before the period ends; manage or cancel it in your Apple Account settings

ONE ACCOUNT, EVERYWHERE
• Sign in with Apple, Google or email
• Your lists sync with nestiy.com
• Light and dark themes
• No ads, no tracking

Terms of Use: https://www.nestiy.com/terms.html
Apple's standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://www.nestiy.com/privacy-policy.html

Questions or ideas? Write to hello@nestiy.com.
```

### 4e. Keywords (100 max)

```
grocery,shopping list,pantry,stock,inventory,family,household,price,compare,fridge,groceries,home
```

### 4f. Build and subscriptions

- Build → **+** → the newest TestFlight build.
- **In-App Purchases and Subscriptions** (below Build): tick **both** Nestiy Pro Monthly and
  Nestiy Pro Yearly. Required: the first subscriptions are reviewed with the app version.

### 4g. App Review Information → Notes (paste)

```
My Grocery (formerly Nestiy) tracks home groceries. Accounts are shared with nestiy.com and our My Wallet app; the demo account above is on the free plan and has sample groups and items. Budgets and spending moved from this app to our separate My Wallet app; the app shows a one-time notice about it.

Sign-in: email, Sign in with Apple and Sign in with Google. To delete an account: Settings → Delete Account.

Nestiy Pro (auto-renewing subscription, monthly or yearly): Settings → Go Nestiy Pro. It removes the free plan's limits (1 family member, 2 grocery groups, 10 items in each group, 10 Ask Nestiy searches a month). When a limit is reached the app explains it and offers "See Nestiy Pro". The Pro page shows each subscription's length and price, the auto-renewal terms, Restore purchases, Manage subscription, and links to our Terms of Use (nestiy.com/terms.html, section 5.1), Apple's standard EULA and our Privacy Policy. Purchases are verified on our server with Apple's signed transactions. A family shares its owner's plan.

Family: Settings → Family → Invite a family member makes a one-time code and link that can be shared with any app. The other person joins with their own Nestiy account.

Ask Nestiy: on the shopping list, "Ask Nestiy" looks up shop prices for an item in the user's country (from their profile). Only the item name and country are sent to Google's Gemini.
```

Then **Add for Review** → **Submit to App Review**, and check the summary lists the version
**and** both subscriptions.

---

## Making the screenshots again (after the app changes)

```bash
flutter test test/store_screenshots_test.dart --update-goldens --dart-define=STORE_SHOTS=../store/raw
mv store/raw/iphone-large/review-pro.png store/review/nestiy-pro-iphone.png
mv store/raw/ipad/review-pro.png store/review/nestiy-pro-ipad.png
rm store/raw/iphone/review-pro.png
python3 store/frame.py
```

`store/raw/` has the same screens without captions.
