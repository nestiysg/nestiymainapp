"""Nestiy character generator: writes one SVG per pose (1024 x 1024 canvas, transparent).

Every pose is built from the same parts (glow, wings, feet, arms, body, roof, chimney,
face), so the character stays identical across poses. Run:  python3 gen.py
"""
import math, os

OUT = os.path.join(os.path.dirname(__file__), 'svg')

DEFS = """
<defs>
  <radialGradient id="glow" cx="50%" cy="50%" r="50%">
    <stop offset="0" stop-color="#FFE6A0" stop-opacity="0.9"/>
    <stop offset="0.45" stop-color="#FFD98A" stop-opacity="0.32"/>
    <stop offset="1" stop-color="#FFD27A" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="body" cx="0.46" cy="0.5" r="0.62">
    <stop offset="0" stop-color="#FFFEF6"/>
    <stop offset="0.38" stop-color="#FFF4D2"/>
    <stop offset="0.74" stop-color="#FCE3A6"/>
    <stop offset="1" stop-color="#F2C886"/>
  </radialGradient>
  <radialGradient id="limb" cx="0.4" cy="0.35" r="0.75">
    <stop offset="0" stop-color="#FFF6DA"/>
    <stop offset="0.7" stop-color="#F8DCA0"/>
    <stop offset="1" stop-color="#EBBF7A"/>
  </radialGradient>
  <radialGradient id="roof" cx="0.45" cy="0.75" r="0.75">
    <stop offset="0" stop-color="#E9987E"/>
    <stop offset="0.6" stop-color="#DD8A71"/>
    <stop offset="1" stop-color="#CF7C64"/>
  </radialGradient>
  <linearGradient id="brim" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#D07B62"/>
    <stop offset="1" stop-color="#C46E57"/>
  </linearGradient>
  <linearGradient id="chimney" x1="0" y1="0" x2="1" y2="0">
    <stop offset="0" stop-color="#9CC3B2"/>
    <stop offset="0.55" stop-color="#83AC9B"/>
    <stop offset="1" stop-color="#6C9585"/>
  </linearGradient>
  <linearGradient id="wing" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#FFF6EA" stop-opacity="0.96"/>
    <stop offset="0.55" stop-color="#FBEDE2" stop-opacity="0.82"/>
    <stop offset="1" stop-color="#BFE3D3" stop-opacity="0.78"/>
  </linearGradient>
  <radialGradient id="cheek" cx="0.5" cy="0.5" r="0.5">
    <stop offset="0" stop-color="#F29C86" stop-opacity="0.75"/>
    <stop offset="1" stop-color="#F29C86" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="shade" cx="0.5" cy="1.05" r="0.75">
    <stop offset="0" stop-color="#E2A35E" stop-opacity="0.45"/>
    <stop offset="1" stop-color="#E2A35E" stop-opacity="0"/>
  </radialGradient>
  <filter id="soft" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="3"/></filter>
  <filter id="blur18" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="18"/></filter>
  <filter id="drop" x="-30%" y="-30%" width="160%" height="160%">
    <feDropShadow dx="0" dy="10" stdDeviation="10" flood-color="#7A3E2C" flood-opacity="0.25"/>
  </filter>
</defs>
"""

INK = '#4A2618'


def arm(px, py, angle, side, length=62, front=False):
    """A stubby arm pivoting at the shoulder (px, py). angle 0 = straight out sideways,
    positive = raised, -90 = hanging down."""
    rot = angle if side == 'L' else -angle
    cx = px + (-length * 0.75 if side == 'L' else length * 0.75)
    hl = -12 if side == 'L' else 12
    return (f'<g transform="rotate({rot} {px} {py})">'
            f'<ellipse cx="{cx}" cy="{py}" rx="{length}" ry="36" fill="url(#limb)"/>'
            f'<ellipse cx="{cx + hl}" cy="{py - 12}" rx="{length * 0.45}" ry="10" fill="#FFFDF0" opacity="0.6" filter="url(#soft)"/>'
            f'</g>')


EYE_Y = 648
EYE_X = (438, 586)


def eyes(kind, look=(0, 0), dx=0):
    ly = EYE_Y + look[1]
    xs = [x + dx + look[0] for x in EYE_X]
    if kind == 'open':
        return ''.join(f'<ellipse cx="{x}" cy="{ly}" rx="21" ry="26" fill="{INK}"/>'
                       f'<circle cx="{x - 7}" cy="{ly - 10}" r="7.5" fill="#FFFFFF" opacity="0.92"/>' for x in xs)
    if kind == 'happy':   # ^ ^
        return ''.join(f'<path d="M{x - 22} {ly + 6} Q{x} {ly - 22} {x + 22} {ly + 6}" fill="none" stroke="{INK}" stroke-width="11" stroke-linecap="round"/>' for x in xs)
    if kind == 'closed':  # sleeping
        return ''.join(f'<path d="M{x - 22} {ly} Q{x} {ly + 17} {x + 22} {ly}" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>' for x in xs)
    if kind == 'wide':    # surprised / idea
        return ''.join(f'<ellipse cx="{x}" cy="{ly}" rx="24" ry="30" fill="{INK}"/>'
                       f'<circle cx="{x - 8}" cy="{ly - 11}" r="8.5" fill="#FFFFFF"/>'
                       f'<circle cx="{x + 7}" cy="{ly + 9}" r="4" fill="#FFFFFF" opacity="0.85"/>' for x in xs)
    if kind == 'wink':
        a, b = xs
        return (f'<ellipse cx="{a}" cy="{ly}" rx="21" ry="26" fill="{INK}"/><circle cx="{a - 7}" cy="{ly - 10}" r="7.5" fill="#FFFFFF" opacity="0.92"/>'
                f'<path d="M{b - 22} {ly + 4} Q{b} {ly - 18} {b + 22} {ly + 4}" fill="none" stroke="{INK}" stroke-width="11" stroke-linecap="round"/>')
    raise ValueError(kind)


MOUTH_Y = 700


def mouth(kind, dx=0):
    x, y = 512 + dx, MOUTH_Y
    if kind == 'smile':
        return f'<path d="M{x - 28} {y} Q{x} {y + 30} {x + 28} {y}" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>'
    if kind == 'grin':
        return (f'<path d="M{x - 36} {y - 4} Q{x} {y + 2} {x + 36} {y - 4} Q{x + 32} {y + 44} {x} {y + 46} Q{x - 32} {y + 44} {x - 36} {y - 4} Z" fill="{INK}"/>'
                f'<path d="M{x - 18} {y + 31} Q{x} {y + 20} {x + 18} {y + 31} Q{x} {y + 44} {x - 18} {y + 31} Z" fill="#E7836B"/>')
    if kind == 'talk':
        return (f'<ellipse cx="{x}" cy="{y + 12}" rx="19" ry="17" fill="{INK}"/>'
                f'<ellipse cx="{x}" cy="{y + 21}" rx="11" ry="7" fill="#E7836B"/>')
    if kind == 'small':
        return f'<path d="M{x - 14} {y + 6} Q{x} {y + 15} {x + 14} {y + 6}" fill="none" stroke="{INK}" stroke-width="9" stroke-linecap="round"/>'
    if kind == 'worry':
        return f'<path d="M{x - 24} {y + 16} Q{x} {y - 2} {x + 24} {y + 16}" fill="none" stroke="{INK}" stroke-width="9" stroke-linecap="round"/>'
    if kind == 'o':
        return f'<ellipse cx="{x}" cy="{y + 10}" rx="11" ry="13" fill="{INK}"/>'
    raise ValueError(kind)


def brows(kind, dx=0):
    l, r = EYE_X[0] + dx, EYE_X[1] + dx
    y = EYE_Y - 44
    if kind == 'worry':
        return ''.join(f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.85"/>'
                       for d in (f'M{l - 20} {y + 8} L{l + 18} {y - 4}', f'M{r - 18} {y - 4} L{r + 20} {y + 8}'))
    if kind == 'think':
        return f'<path d="M{r - 22} {y + 2} Q{r} {y - 14} {r + 22} {y - 2}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.85"/>'
    return ''


def _wing_pair(flap):
    return (f'<ellipse cx="846" cy="492" rx="140" ry="86" transform="rotate({-30 - flap} 760 580)" fill="url(#wing)" stroke="#FFFFFF" stroke-opacity="0.8" stroke-width="4"/>'
            f'<ellipse cx="836" cy="672" rx="98" ry="62" transform="rotate({24 + flap * 0.6} 760 640)" fill="url(#wing)" stroke="#FFFFFF" stroke-opacity="0.8" stroke-width="4"/>')


def wings(flap=0, turn=0):
    """Wings on both sides of the back. When Nestiy turns (turn = face shift, < 0 = facing left),
    the wings on the side it turns away from show a little more, the other side a little less."""
    t = max(-60, min(60, turn)) / 60
    r_scale = 1 - 0.28 * max(0, t) + 0.06 * max(0, -t)   # right-hand wings
    l_scale = (1 - 0.28 * max(0, -t) + 0.06 * max(0, t)) * 0.92  # left-hand wings sit a bit further back
    return (f'<g transform="translate(512 600) scale({r_scale}) translate(-512 -600)">{_wing_pair(flap)}</g>'
            f'<g transform="translate(512 600) scale({-l_scale} {l_scale}) translate(-512 -600)">{_wing_pair(flap)}</g>')


def roof(tilt=0, apex_dx=0):
    ax = 512 + apex_dx
    # soft, puffy cone: rounded tip, bulging sides, thick rounded brim
    cone = (f'M{ax - 56} 212 Q{ax} 160 {ax + 56} 212 '
            f'Q712 300 792 400 Q826 438 792 462 '
            f'Q512 520 232 462 Q198 438 232 400 '
            f'Q312 300 {ax - 56} 212 Z')
    brim = ('M228 430 Q512 494 796 430 Q820 452 792 470 Q512 528 232 470 Q204 452 228 430 Z')
    return (f'<g transform="rotate({tilt} 512 440)">'
            f'<g transform="rotate(-12 360 270)">'
            f'<rect x="326" y="208" width="68" height="126" rx="14" fill="url(#chimney)"/>'
            f'<rect x="310" y="190" width="100" height="40" rx="18" fill="#A3CABA"/>'
            f'</g>'
            f'<path d="{cone}" fill="#FFB892" opacity="0.55" filter="url(#blur18)"/>'
            f'<path d="{cone}" fill="url(#roof)"/>'
            f'<path d="{brim}" fill="url(#brim)" opacity="0.9"/>'
            f'<path d="{brim}" fill="none" stroke="#FFD2B4" stroke-width="8" opacity="0.35" filter="url(#soft)"/>'
            f'</g>')


BODY = ('M512 396 C658 396 756 468 774 580 C788 662 799 742 774 792 '
        'C752 838 655 852 512 852 C369 852 272 838 250 792 '
        'C225 742 236 662 250 580 C268 468 366 396 512 396 Z')


def character(p):
    """p: pose dict."""
    dx = p.get('face_dx', 0)
    parts = ['<ellipse cx="500" cy="640" rx="440" ry="420" fill="url(#glow)" filter="url(#blur18)"/>',
             '<ellipse cx="505" cy="640" rx="300" ry="270" fill="#FFE29A" opacity="0.45" filter="url(#blur18)"/>',
             wings(p.get('flap', 0), p.get('face_dx', 0)),
             '<ellipse cx="428" cy="852" rx="46" ry="32" fill="url(#limb)"/>'
             '<ellipse cx="596" cy="852" rx="46" ry="32" fill="url(#limb)"/>']
    la, ra = p.get('arms', (-28, None))
    raised = []  # raised arms are drawn in front of the body so the hand shows
    for ang, side, px, key in ((la, 'L', 300, 'l_len'), (ra, 'R', 724, 'r_len')):
        if ang in (None, 'none'):
            continue
        if ang > 20:
            raised.append(arm(px + (-34 if side == 'L' else 34), 640, ang, side, p.get(key, 74)))
        else:
            parts.append(arm(px + (-30 if side == 'L' else 30), 668, ang, side, p.get(key, 62)))
    parts += [f'<path d="{BODY}" fill="url(#body)"/>',
              f'<path d="{BODY}" fill="url(#shade)"/>',
              f'<path d="{BODY}" fill="none" stroke="#FFF3C4" stroke-width="10" opacity="0.55" filter="url(#soft)"/>',
              '<ellipse cx="420" cy="540" rx="80" ry="44" fill="#FFFFFF" opacity="0.4" filter="url(#soft)"/>',
              f'<ellipse cx="{380 + dx}" cy="708" rx="46" ry="28" fill="url(#cheek)"/>'
              f'<ellipse cx="{644 + dx}" cy="708" rx="46" ry="28" fill="url(#cheek)"/>',
              brows(p.get('brows', ''), dx),
              eyes(p.get('eyes', 'open'), p.get('look', (0, 0)), dx),
              mouth(p.get('mouth', 'smile'), dx)]
    parts += raised
    if ra is None:  # resting right arm, in front of the body edge (as in the reference)
        parts.append('<g transform="rotate(-8 750 700)"><ellipse cx="750" cy="712" rx="30" ry="58" fill="url(#limb)"/>'
                     '<ellipse cx="744" cy="690" rx="12" ry="26" fill="#FFFDF0" opacity="0.6" filter="url(#soft)"/></g>')
    parts.append(roof(p.get('roof_tilt', 0), p.get('apex_dx', 0)))
    parts += p.get('front', [])
    body = ''.join(parts)
    t = p.get('transform', '')
    return f'<g transform="{t}">{body}</g>' if t else body


def svg(p):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'
            f'{DEFS}{"".join(p.get("back", []))}{character(p)}{"".join(p.get("top", []))}</svg>')


# ---------------- props (same soft style as the character) ----------------
CORAL, MINT, AMBER, LAVENDER, CREAM = '#F0896C', '#8ED3B6', '#F6C25F', '#B9A6F0', '#FFF4D6'


def sparkle(x, y, r, color=CREAM, opacity=1.0):
    return (f'<path d="M{x} {y - r} Q{x + r * 0.18} {y - r * 0.18} {x + r} {y} Q{x + r * 0.18} {y + r * 0.18} {x} {y + r} '
            f'Q{x - r * 0.18} {y + r * 0.18} {x - r} {y} Q{x - r * 0.18} {y - r * 0.18} {x} {y - r} Z" fill="{color}" opacity="{opacity}"/>')


def speech_bubble(x, y, w=230, h=150, tail='left'):
    tx = x + 40 if tail == 'left' else x + w - 40
    dots = ''.join(f'<circle cx="{x + w / 2 + (i - 1) * 46}" cy="{y + h / 2}" r="15" fill="{c}"/>' for i, c in enumerate((CORAL, AMBER, MINT)))
    return (f'<g filter="url(#drop)"><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="48" fill="#FFFFFF" opacity="0.95"/>'
            f'<path d="M{tx - 22} {y + h - 6} L{tx + (-34 if tail == "left" else 34)} {y + h + 44} L{tx + 22} {y + h - 6} Z" fill="#FFFFFF" opacity="0.95"/></g>{dots}')


def thought_bubble(x, y):
    return (f'<g filter="url(#drop)" opacity="0.96">'
            f'<circle cx="{x}" cy="{y}" r="70" fill="#FFFFFF"/><circle cx="{x + 76}" cy="{y - 18}" r="58" fill="#FFFFFF"/>'
            f'<circle cx="{x + 140}" cy="{y + 10}" r="56" fill="#FFFFFF"/><rect x="{x - 40}" y="{y}" width="200" height="60" rx="30" fill="#FFFFFF"/>'
            f'<circle cx="{x - 50}" cy="{y + 104}" r="22" fill="#FFFFFF"/><circle cx="{x - 84}" cy="{y + 148}" r="12" fill="#FFFFFF"/></g>'
            + ''.join(f'<circle cx="{x + 4 + i * 64}" cy="{y + 18}" r="14" fill="{c}"/>' for i, c in enumerate((LAVENDER, AMBER, MINT))))


def bulb(x, y):
    rays = ''.join(f'<line x1="{x + 92 * math.cos(a)}" y1="{y + 92 * math.sin(a)}" x2="{x + 122 * math.cos(a)}" y2="{y + 122 * math.sin(a)}" '
                   f'stroke="{AMBER}" stroke-width="12" stroke-linecap="round"/>'
                   for a in [math.radians(d) for d in (-150, -115, -65, -30, 0, 180)])
    return (f'<circle cx="{x}" cy="{y}" r="120" fill="#FFE7A0" opacity="0.5" filter="url(#blur18)"/>{rays}'
            f'<circle cx="{x}" cy="{y}" r="66" fill="#FFE07F"/><circle cx="{x - 20}" cy="{y - 22}" r="22" fill="#FFF8DC" opacity="0.9"/>'
            f'<rect x="{x - 32}" y="{y + 52}" width="64" height="44" rx="12" fill="{MINT}"/>'
            f'<rect x="{x - 32}" y="{y + 66}" width="64" height="8" fill="#6FB79A"/>')


def notebook():
    return (f'<g transform="translate(0 56)"><g transform="rotate(-8 560 740)" filter="url(#drop)">'
            f'<rect x="440" y="650" width="230" height="180" rx="22" fill="{MINT}"/>'
            f'<rect x="456" y="662" width="200" height="156" rx="14" fill="#FFFDF5"/>'
            + ''.join(f'<rect x="480" y="{698 + i * 30}" width="{150 - (i % 2) * 40}" height="9" rx="4.5" fill="#D9E7DF"/>' for i in range(4)) +
            f'<rect x="620" y="650" width="22" height="64" rx="4" fill="{CORAL}"/>'
            f'</g>'
            f'<g transform="rotate(-38 690 660)"><rect x="640" y="648" width="150" height="24" rx="12" fill="{CORAL}"/>'
            f'<path d="M790 648 L826 660 L790 672 Z" fill="#FFE2C8"/><rect x="640" y="648" width="26" height="24" rx="10" fill="{LAVENDER}"/></g>'
            f'<ellipse cx="452" cy="760" rx="32" ry="40" fill="url(#limb)"/><ellipse cx="676" cy="700" rx="30" ry="34" fill="url(#limb)"/></g>')


def confetti():
    bits = [(170, 250, CORAL, 20), (860, 210, MINT, -25), (230, 470, AMBER, 40), (850, 420, LAVENDER, 10),
            (300, 150, MINT, -10), (720, 120, AMBER, 30), (120, 620, LAVENDER, -30), (900, 640, CORAL, 15)]
    out = ''.join(f'<rect x="{x}" y="{y}" width="36" height="18" rx="9" fill="{c}" transform="rotate({r} {x + 18} {y + 9})"/>' for x, y, c, r in bits)
    return out + sparkle(200, 360, 30) + sparkle(820, 300, 36) + sparkle(520, 90, 26, AMBER)


def sweat():
    return ('<path d="M690 520 Q712 556 712 574 A22 22 0 0 1 668 574 Q668 556 690 520 Z" fill="#A9D8F0"/>'
            '<ellipse cx="682" cy="568" rx="6" ry="9" fill="#FFFFFF" opacity="0.8"/>')


def zzz():
    def z(x, y, s, o):
        return (f'<path d="M{x} {y} L{x + s} {y} L{x} {y + s} L{x + s} {y + s}" fill="none" stroke="{LAVENDER}" '
                f'stroke-width="{s * 0.2}" stroke-linecap="round" stroke-linejoin="round" opacity="{o}"/>')
    return z(720, 300, 60, 1) + z(810, 210, 46, 0.85) + z(880, 140, 34, 0.7)


def sound_waves():
    return ''.join(f'<path d="M{820 + i * 34} {560 - i * 22} Q{860 + i * 46} 620 {820 + i * 34} {680 + i * 22}" fill="none" '
                   f'stroke="{MINT}" stroke-width="14" stroke-linecap="round" opacity="{1 - i * 0.25}"/>' for i in range(3))


def motion_lines():
    return ''.join(f'<rect x="{800 + i * 18}" y="{560 + i * 70}" width="{150 - i * 30}" height="16" rx="8" fill="#FFFFFF" opacity="{0.55 - i * 0.12}"/>' for i in range(3))


def wave_marks():
    return ''.join(f'<path d="{d}" fill="none" stroke="{CREAM}" stroke-width="11" stroke-linecap="round" opacity="0.9"/>'
                   for d in ('M196 470 Q172 502 184 540', 'M154 444 Q122 494 140 556'))


def chin_hand():
    return '<ellipse cx="592" cy="752" rx="34" ry="28" fill="url(#limb)"/><ellipse cx="584" cy="742" rx="14" ry="8" fill="#FFFDF0" opacity="0.7" filter="url(#soft)"/>'


TILT = lambda deg: f'rotate({deg} 512 620)'

POSES = {
    # the reference look
    'nestiy-main': {},
    # greeting a person when they open the assistant
    'nestiy-hello': {'arms': (62, None), 'mouth': 'grin', 'top': [wave_marks()]},
    # the person is speaking / typing
    'nestiy-listening': {'transform': TILT(-7), 'look': (6, -4), 'mouth': 'small', 'top': [sound_waves()]},
    # working on an answer
    'nestiy-thinking': {'look': (-8, -10), 'brows': 'think', 'mouth': 'small', 'arms': (-40, 'none'),
                        'front': [chin_hand()], 'top': [thought_bubble(700, 170)]},
    # giving an answer
    'nestiy-talking': {'arms': (12, None), 'mouth': 'talk', 'top': [speech_bubble(40, 60, 200, 130)]},
    # found something useful / a tip
    'nestiy-idea': {'eyes': 'wide', 'mouth': 'grin', 'arms': (40, None), 'top': [bulb(820, 200), sparkle(170, 300, 30), sparkle(260, 200, 18, '#FFE07F')]},
    # Smart Office: writing notes or minutes
    'nestiy-working': {'look': (6, 8), 'mouth': 'smile', 'arms': ('none', 'none'), 'front': [notebook()]},
    # task done / saved / success
    'nestiy-celebrate': {'eyes': 'happy', 'mouth': 'grin', 'arms': (64, 64), 'back': [confetti()]},
    # something went wrong (never angry)
    'nestiy-oops': {'eyes': 'open', 'brows': 'worry', 'mouth': 'worry', 'arms': (-62, None), 'top': [sweat()]},
    # empty states / nothing here yet
    'nestiy-sleeping': {'eyes': 'closed', 'mouth': 'small', 'arms': (-70, None), 'transform': TILT(6), 'top': [zzz()]},
    # pointing at something in the app
    'nestiy-pointing': {'arms': (8, None), 'l_len': 80, 'look': (-10, 0), 'mouth': 'smile', 'top': [sparkle(120, 650, 22)]},
    # angles
    'nestiy-flying': {'transform': TILT(-14), 'face_dx': -26, 'apex_dx': -18, 'flap': 12, 'arms': (20, None), 'eyes': 'happy', 'mouth': 'smile', 'back': [motion_lines()]},
    'nestiy-three-quarter-left': {'face_dx': -46, 'apex_dx': -24, 'look': (-6, 0)},
    'nestiy-three-quarter-right': {'face_dx': 46, 'apex_dx': 24, 'look': (6, 0), 'arms': (-20, None)},
    'nestiy-wink': {'eyes': 'wink', 'mouth': 'grin', 'arms': (30, None)},
}

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for name, pose in POSES.items():
        with open(os.path.join(OUT, name + '.svg'), 'w') as f:
            f.write(svg(pose))
    print('wrote', len(POSES))
