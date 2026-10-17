# Nestiy, our character

![Nestiy](nestiy-character.png)

**Nestiy** is the character for **every Nestiy product**: the Nestiy app, Smart Office, the
website, Smart Break / Smart Holiday, marketing, and anything new. Any graphic made for a
product (app icons, splash screens, empty states, onboarding, error and success screens, emails,
social posts, store screenshots, website illustrations, loading animations) should feature or
follow Nestiy.

## What Nestiy looks like

Keep these the same in every picture:

- **Body:** a small, round, soft body shaped like a dumpling or teardrop. It is cream / butter-yellow
  and **glows warmly from inside**, as if lit like a lantern.
- **Roof hat:** a wide, cone-shaped **house roof** in terracotta / coral sits on its head. It is
  the "nest" (home) in the name.
- **Chimney:** a small sage-green chimney sticks up from the left side of the roof.
- **Face:** two small dark-brown dot eyes, a small happy curved smile, and soft peach-pink blush
  cheeks. The face sits low on the body. There is no nose and no mouth detail beyond the smile.
- **Arms and feet:** tiny stubby arms (one often raised in a wave) and two small rounded feet.
- **Wings:** two small, translucent, pale wings on its back, like a fairy's. It can float or hover.
- **Style:** soft 3D "clay toy" render with rounded shapes, gentle lighting and a warm glow.
  It is cute, calm and friendly; never sharp, scary or sarcastic.

## Colours

Approximate values, sampled from the reference picture:

| Part | Colour |
| --- | --- |
| Body (glowing) | `#F7E2AB` butter cream |
| Roof | `#D3836E` terracotta (shade `#C26A52`) |
| Chimney | `#84A496` sage green |
| Cheeks | `#E8B17B` → soft peach-pink |
| Eyes | dark brown, near `#3A2418` |
| Wings | translucent off-white, about 60% opacity |
| Glow | warm yellow light around the body |

Nestiy sits well on dark navy / plum backgrounds (`#4F4F70`), where the glow stands out, and on the
product colours (Nestiy green `#1E8E5A`, mint `#E2F2E8`).

## How to use Nestiy

- Use the name **Nestiy** for the character in text, for example "Nestiy is saving your note…".
- **Matching each product:** Nestiy can hold or use a prop for the product: a notebook or pen for
  Smart Office, a suitcase or map for Smart Holiday, a shopping basket for groceries, coins for
  finance. Keep the body, roof, chimney, face and wings unchanged.
- **Moods:** happy (default), waving hello, thinking (for loading), sleepy (for empty states),
  cheering (for success), and gently worried with a small sweat drop (for errors). Never angry.
- **App icons:** use Nestiy's face and roof large and centred, on a plain background.
- Don't stretch it, recolour the roof or body, add a mouth with teeth, remove the wings or
  chimney, or draw it in a flat or sharp-cornered style.

## Nestiy as the personal AI assistant

Nestiy is the face of the **AI assistant features** in every product: each person's own helper.
Use these poses for the assistant's states (files in `brand/nestiy/`):

| Pose | File | Use it when |
| --- | --- | --- |
| Main | `nestiy-main` | The assistant's avatar, chat header, profile picture |
| Hello | `nestiy-hello` | Opening the assistant, first-time welcome, onboarding |
| Listening | `nestiy-listening` | The person is typing or speaking a request |
| Thinking | `nestiy-thinking` | Working on an answer (loading) |
| Talking | `nestiy-talking` | Showing an answer or a message from Nestiy |
| Idea | `nestiy-idea` | Tips, suggestions, "did you know" |
| Working | `nestiy-working` | Writing notes, minutes, summaries (Smart Office) |
| Celebrate | `nestiy-celebrate` | Done, saved, goal reached |
| Oops | `nestiy-oops` | Errors, no connection, limit reached (gently worried, never angry) |
| Sleeping | `nestiy-sleeping` | Empty states, nothing here yet, quiet hours |
| Pointing | `nestiy-pointing` | Highlighting a button or feature in a tour |
| Wink | `nestiy-wink` | Friendly confirmations, small wins |
| Flying | `nestiy-flying` | Moving between screens, "on my way", sync in progress |
| Three-quarter left / right | `nestiy-three-quarter-*` | Placing Nestiy beside text so it faces the content |

Character sheet: `brand/nestiy/nestiy-character-sheet.png`.

## Source files

- `nestiy-character.png`: the original reference picture (290 × 284 px). This is the canon look.
- `nestiy/svg/*.svg`: the vector character, redrawn from the reference. Sharp at any size; use
  these for production artwork.
- `nestiy/png/*.png`: transparent 2048 × 2048 renders of every pose (1024 px in the website and
  marketing repos).
- `nestiy/gen.py`: builds all poses from the same parts (body, roof, chimney, face, arms, wings,
  props), so every pose stays on-model. To add a pose, add an entry to `POSES`, then run
  `python3 gen.py && node render.js 2048`. The renderer needs Node and Playwright with Chromium.
