# My Grocery (Nestiy app)

This app is **My Grocery** (App Store identity `com.nestiy.app`, kept so existing users just update).
Its Finance part is moving to the separate **My Wallet** app (`nestiysg/MyWallet`, `com.nestiy.mywallet`).
Keep Finance here until My Wallet is live in the App Store, then remove it with a Nestiy notice that
links to My Wallet. Both apps use the same nestiy.com accounts and data.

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

In the app, Nestiy is in `assets/nestiy/<pose>.webp`: 512 px copies of the official 3D renders
(`brand/nestiy/3d/` in the website and Smart Office repos). Show it through
`lib/shared/widgets/nestiy.dart`: `NestiyImage`, `NestiyTip` (closable guidance) and
`NestiyMessage` (empty, loading and error states). Add a pose by copying another official render;
don't redraw the character.
