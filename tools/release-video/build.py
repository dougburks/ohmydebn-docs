#!/usr/bin/python3
"""Builds a release's social media video from the raw clips record.sh made:
1920x1080, 30 fps, H.264 with a silent AAC track. Every frame is drawn
with PIL (title cards, captions, the opening's 3D scenes, the recordings
and, in some releases, theme backgrounds) and piped to ffmpeg. The opening
is made from record.sh's screenshots of this release's desktop and the
docs' theme screenshots.

Each release edits this for its own New and Improvements items: VERSION,
the scenes between scene_new and scene_fixes, FIXES and UPDATED (empty
when no component was updated), and the segment lists cut to its
recordings. This is 4.22.0's, and git history
keeps each release's from then on.

Usage: build.py <work dir> <output.mp4>
       build.py <work dir> <prefix> --preview t1,t2,...   (PNGs at those times)"""
import math
import multiprocessing
import os
import subprocess
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

VERSION = "4.22"  # as the title cards show it
W, H, FPS = 1920, 1080, 30
# This repo's own screenshots, for the opening's ring of themes.
IMG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "images")
THEMES = "/usr/share/ohmydebn-themes"
BOLD = "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf"
REG = "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf"
MONO = "/usr/share/fonts/truetype/noto/NotoSansMono-Bold.ttf"
if not os.path.exists(MONO):
    MONO = BOLD

VOID = (30, 30, 46)
TEXT = (205, 214, 244)
CYAN = (148, 226, 213)
EMERALD = (166, 227, 161)
VIOLET = (137, 180, 250)
DIM = (140, 146, 170)

_fonts = {}


def font(path, size):
    key = (path, size)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(path, size)
    return _fonts[key]


def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def ease(x):
    x = clamp(x)
    return x * x * (3 - 2 * x)


def ease_out(x):
    x = clamp(x)
    return 1 - (1 - x) ** 3


def fade(t, dur, fin=0.4, fout=0.4):
    """Opacity of something shown from 0 to dur, fading in and out."""
    return clamp(min(t / fin if fin else 1, (dur - t) / fout if fout else 1))


# ---------- drawing helpers ----------

def logo(size):
    """The OhMyDebn grin, drawn from config/icons/ohmydebn.svg's shapes."""
    s = size * 4
    u = s / 16
    grad = Image.new("RGB", (s, s))
    stops = [(0, (0x48, 0x8b, 0xff)), (0.5, (0xb2, 0xe7, 0xde)), (1, (0x57, 0xea, 0xf7))]
    gpx = grad.load()
    for y in range(s):
        for x in range(s):
            p = clamp(((x / u - 1) + (y / u - 1)) / 28)
            (a0, c0), (a1, c1) = (stops[0], stops[1]) if p < 0.5 else (stops[1], stops[2])
            k = (p - a0) / (a1 - a0)
            gpx[x, y] = tuple(int(c0[i] + (c1[i] - c0[i]) * k) for i in range(3))
    mask = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse([1 * u, 1 * u, 15 * u, 15 * u], fill=255)
    out = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    out.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(out)
    for cx in (5.6, 10.4):
        d.ellipse([(cx - 1.2) * u, 4.5 * u, (cx + 1.2) * u, 6.9 * u], fill=VOID)
    d.pieslice([4.2 * u, 4.6 * u, 11.8 * u, 12.2 * u], 0, 180, fill=VOID)
    return out.resize((size, size), Image.LANCZOS)


def backdrop():
    """Dark background with a soft glow, for the title cards."""
    bg = Image.new("RGB", (W, H), VOID)
    glow = Image.new("RGB", (W // 8, H // 8), VOID)
    g = ImageDraw.Draw(glow)
    g.ellipse([W // 8 * 0.2, H // 8 * -0.1, W // 8 * 0.8, H // 8 * 0.9], fill=(44, 58, 86))
    glow = glow.filter(ImageFilter.GaussianBlur(18)).resize((W, H), Image.BICUBIC)
    return Image.blend(bg, glow, 0.9)


BACKDROP = None


def text_center(img, y, text, fnt, fill, alpha=1.0, dy=0):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    w = d.textlength(text, font=fnt)
    d.text(((W - w) / 2, y + dy), text, font=fnt, fill=fill + (int(255 * alpha),))
    img.alpha_composite(layer)


def keycap_width(d, label, fnt):
    return d.textlength(label, font=fnt) + 44


def draw_keycaps(d, x, y, keys, fnt, alpha, in_turn=False):
    """Keys like ["Super", "`"] drawn as caps joined by '+', or side by side
    when they're pressed in turn. Returns width."""
    a = int(255 * alpha)
    cx = x
    plus = font(BOLD, 34)
    for i, k in enumerate(keys):
        kw = keycap_width(d, k, fnt)
        d.rounded_rectangle([cx, y + 4, cx + kw, y + 62], 12, fill=(17, 17, 27, a))
        d.rounded_rectangle([cx, y, cx + kw, y + 56], 12, fill=(69, 71, 90, a), outline=(110, 115, 141, a), width=2)
        d.text((cx + 22, y + 6), k, font=fnt, fill=TEXT + (a,))
        cx += kw
        if i < len(keys) - 1:
            if not in_turn:
                d.text((cx + 14, y + 6), "+", font=plus, fill=DIM + (a,))
            cx += 16 if in_turn else 50
    return cx - x


def caption(img, t, dur, title, sub=None, keys=None, accent=CYAN, top=False, in_turn=False):
    """A lower-third card, sliding up as it fades in. top puts it at the top
    instead, for a shot whose own buttons are at the bottom. in_turn is for
    keys pressed one after another rather than together."""
    a = fade(t, dur, 0.35, 0.3)
    if a <= 0:
        return
    dy = int((1 - ease_out(t / 0.45)) * 24)
    tf, sf, kf = font(BOLD, 54), font(REG, 34), font(MONO, 34)
    probe = ImageDraw.Draw(img)
    tw = probe.textlength(title, font=tf)
    kw = 0
    if keys:
        kw = sum(keycap_width(probe, k, kf) for k in keys) + (16 if in_turn else 50) * (len(keys) - 1) + 30
    sw = probe.textlength(sub, font=sf) if sub else 0
    bw = int(max(tw + kw, sw) + 96)
    bh = 150 if sub else 104
    x0 = (W - bw) // 2
    y0 = (70 if top else H - bh - 70) + dy
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle([x0, y0, x0 + bw, y0 + bh], 26, fill=(24, 24, 37, int(222 * a)),
                        outline=(255, 255, 255, int(40 * a)), width=2)
    d.rounded_rectangle([x0 + 22, y0 + 26, x0 + 28, y0 + bh - 26], 3, fill=accent + (int(255 * a),))
    tx = x0 + 48
    d.text((tx, y0 + 18), title, font=tf, fill=TEXT + (int(255 * a),))
    if keys:
        draw_keycaps(d, tx + tw + 30, y0 + 22, keys, kf, a, in_turn)
    if sub:
        d.text((tx, y0 + 90), sub, font=sf, fill=(186, 194, 222, int(255 * a)))
    img.alpha_composite(layer)


# ---------- sources ----------

class Clip:
    """Frames of a recording, as segments of (start, end, speed) in source
    seconds, scaled to fill 1920x1080 (cropping the sides), in order.
    crop_x picks which part of the width stays: 0 keeps the left edge
    (where the panel's buttons are), None the middle."""

    def __init__(self, path, segments, crop_x=None):
        parts, n = [], len(segments)
        for i, (a, b, sp) in enumerate(segments):
            parts.append(f"[0:v]trim={a}:{b},setpts=(PTS-STARTPTS)/{sp}[s{i}]")
        chain = ";".join(parts) + ";" + "".join(f"[s{i}]" for i in range(n)) + \
            f"concat=n={n}:v=1:a=0,fps={FPS},scale=-2:{H}:flags=lanczos,crop={W}:{H}" + \
            ("[out]" if crop_x is None else f":{crop_x}:0[out]")
        self.proc = subprocess.Popen(
            ["ffmpeg", "-v", "error", "-i", path, "-filter_complex", chain, "-map", "[out]",
             "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
        self.index = -1
        self.frame = None
        self.length = sum((b - a) / sp for a, b, sp in segments)

    def at(self, t):
        want = int(t * FPS)
        while self.index < want:
            raw = self.proc.stdout.read(W * H * 3)
            if len(raw) < W * H * 3:
                break
            self.frame = Image.frombytes("RGB", (W, H), raw)
            self.index += 1
        return self.frame.convert("RGBA")


# ---------- 3D: flat pictures in space, drawn with PIL's perspective transform ----------

# Units are pixels of the 1920x1080 frame: a picture W x H at the origin,
# facing the camera, fills it exactly. x is right, y down, z to the viewer.
CAMERA = 2400  # the camera's distance; closer is a stronger perspective


def turn(p, yaw, pitch):
    x, y, z = p
    x, z = x * math.cos(yaw) + z * math.sin(yaw), -x * math.sin(yaw) + z * math.cos(yaw)
    y, z = y * math.cos(pitch) - z * math.sin(pitch), y * math.sin(pitch) + z * math.cos(pitch)
    return x, y, z


def corners(w, h, center, spin=(0, 0), view=(0, 0), size=1.0, lift=0):
    """Where a w x h picture's corners land in the frame. spin turns it (yaw,
    pitch) around its own center, view the whole scene around the origin."""
    out = []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x, y, z = turn((sx * w / 2, sy * h / 2, 0), *spin)
        x, y, z = turn((x + center[0], y + center[1], z + center[2]), *view)
        k = CAMERA / max(CAMERA - z, 1) * size
        out.append((W / 2 + x * k, H / 2 + lift + y * k))
    return out


def perspective(dst, src):
    """PIL's 8 PERSPECTIVE numbers, taking each dst corner to its src one."""
    rows = []
    for (x, y), (u, v) in zip(dst, src):
        rows.append([x, y, 1, 0, 0, 0, -u * x, -u * y, u])
        rows.append([0, 0, 0, x, y, 1, -v * x, -v * y, v])
    for i in range(8):
        p = max(range(i, 8), key=lambda j: abs(rows[j][i]))
        rows[i], rows[p] = rows[p], rows[i]
        rows[i] = [a / rows[i][i] for a in rows[i]]
        for j in range(8):
            if j != i and rows[j][i]:
                f = rows[j][i]
                rows[j] = [a - f * b for a, b in zip(rows[j], rows[i])]
    return [row[8] for row in rows]


PAD = 3  # a clear margin around every picture, so slanted edges are smooth


def picture(im):
    """A picture to place in space: im with a clear margin, whose hidden
    color is the picture's own, so no dark line shows at the edges."""
    im = im.convert("RGBA")
    out = im.resize((im.width + 2 * PAD, im.height + 2 * PAD))
    out.putalpha(0)
    out.paste(im, (PAD, PAD))
    return out


def shadow(w, h):
    """A soft shadow to lay under a w x h picture; a quarter of its size."""
    m = 90
    im = Image.new("L", ((w + 2 * m) // 4, (h + 2 * m) // 4), 0)
    ImageDraw.Draw(im).rectangle([m // 4, m // 4, (w + m) // 4, (h + m) // 4], fill=190)
    im = im.filter(ImageFilter.GaussianBlur(10))
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.putalpha(im)
    return out


def place(img, im, quad, alpha=1.0, dim=0.0):
    """Draws a picture() on the frame with its corners at quad. dim darkens
    it towards the background, for what's far away."""
    x0, y0 = (max(0, math.floor(min(p[i] for p in quad)) - 2) for i in (0, 1))
    x1 = min(W, math.ceil(max(p[0] for p in quad)) + 2)
    y1 = min(H, math.ceil(max(p[1] for p in quad)) + 2)
    if x1 <= x0 or y1 <= y0 or alpha <= 0:
        return
    src = ((PAD, PAD), (im.width - PAD, PAD), (im.width - PAD, im.height - PAD), (PAD, im.height - PAD))
    part = im.transform((x1 - x0, y1 - y0), Image.PERSPECTIVE,
                        perspective([(x - x0, y - y0) for x, y in quad], src), Image.BICUBIC)
    if dim > 0:
        a = part.getchannel("A")
        part = Image.blend(part, Image.new("RGBA", part.size, VOID + (255,)), dim)
        part.putalpha(a)
    if alpha < 1:
        part.putalpha(part.getchannel("A").point(lambda v: int(v * alpha)))
    img.alpha_composite(part, (x0, y0))


class Desktop:
    """A desktop taken apart: the wallpaper and panel, and each window as a
    picture of its own, from record.sh's shots (<name>-empty.png,
    <name>-full.png and <name>.txt, a line of "x y width height" per
    window), scaled to the frame."""

    def __init__(self, name):
        full = Image.open(os.path.join(RAW, name + "-full.png")).convert("RGB")
        base = Image.open(os.path.join(RAW, name + "-empty.png")).convert("RGB")
        k = W / full.width
        size = (W, round(full.height * k))
        # The panel with the windows' buttons on it.
        base.paste(full.crop((0, 0, full.width, 40)), (0, 0))
        self.windows = []
        with open(os.path.join(RAW, name + ".txt")) as f:
            for line in f:
                x, y, w, h = map(int, line.split()[:4])
                pic = full.crop((x, y, x + w, y + h)).resize((round(w * k), round(h * k)), Image.LANCZOS)
                center = ((x + w / 2) * k - W / 2, (y + h / 2) * k - size[1] / 2)
                self.windows.append((picture(pic), pic.size, center, shadow(*pic.size)))
        self.size = size
        self.base = picture(base.resize(size, Image.LANCZOS))


def back_out(x):
    """Eases out past the end and back, for things that snap into place."""
    x = clamp(x) - 1
    return 1 + 2.2 * x ** 3 + 1.2 * x ** 2


# ---------- scenes: each takes local time t and returns an RGBA frame ----------

def scene_intro(t, dur):
    img = BACKDROP.copy().convert("RGBA")
    s = 0.6 + 0.4 * ease_out(t / 0.9)
    size = int(300 * s)
    lg = LOGO.resize((size, size), Image.LANCZOS)
    la = clamp(t / 0.5)
    if la < 1:
        lg.putalpha(lg.getchannel("A").point(lambda v: int(v * la)))
    img.alpha_composite(lg, ((W - size) // 2, 250 + (300 - size) // 2))
    text_center(img, 600, "OhMyDebn", font(BOLD, 128), TEXT, clamp((t - 0.5) / 0.5), int((1 - ease_out((t - 0.5) / 0.6)) * 30))
    text_center(img, 780, "Linux, refined.", font(REG, 60), CYAN, clamp((t - 1.1) / 0.5), int((1 - ease_out((t - 1.1) / 0.6)) * 30))
    return img


def scene_desktop(t, dur):
    """The desktop from the side, its windows floating in front of it; it
    turns to face the camera as they settle, until it fills the frame."""
    img = BACKDROP.copy().convert("RGBA")
    k = ease(t / 2.9)
    # A little life once it has settled.
    drift = 1 + 0.02 * ease((t - 2.6) / max(dur - 2.6, 0.1))
    view = (math.radians(-38) * (1 - k), math.radians(16) * (1 - k))
    size = (0.66 + 0.34 * k) * drift
    place(img, DESKTOP.base, corners(*DESKTOP.size, (0, 0, 0), view=view, size=size))
    for i, (pic, (w, h), (cx, cy), shade) in enumerate(DESKTOP.windows):
        z = (170 + 130 * i) * (1 - ease((t - 0.25 - 0.12 * i) / 2.3))
        # The shadow stays on the wallpaper, softer as the window lifts off.
        place(img, shade, corners(w + 180 + z / 3, h + 180 + z / 3, (cx + z / 9, cy + z / 7, 1), view=view, size=size),
              0.75 - z / 1100)
        place(img, pic, corners(w, h, (cx, cy, z + 2), view=view, size=size))
    caption(img, t, dur, "A debonair Linux desktop for power users",
            "Cinnamon on Debian, Linux Mint, Ubuntu and more", accent=CYAN)
    return img


# The docs' theme screenshots, on a ring; the first ends up in front.
RING = ["tokyo-night", "gruvbox", "catppuccin-latte", "kanagawa", "hackerman", "ethereal", "rose-pine",
        "everforest", "retro-82", "nord", "lupine", "last-horizon"]
RING_R = 1720
CARD_W = 820


def theme_cards():
    cards = []
    for name in RING:
        im = Image.open(os.path.join(IMG, f"ohmydebn-theme-{name}.png")).convert("RGB")
        im = im.resize((CARD_W, round(im.height * CARD_W / im.width)), Image.LANCZOS)
        # Its reflection on the floor, fading out.
        flip = im.transpose(Image.FLIP_TOP_BOTTOM).crop((0, 0, im.width, im.height // 2)).convert("RGBA")
        fall = Image.new("L", (1, flip.height))
        for y in range(flip.height):
            fall.putpixel((0, y), int(70 * (1 - y / flip.height) ** 1.6))
        flip.putalpha(fall.resize(flip.size))
        cards.append((picture(im), im.size, picture(flip), flip.size))
    return cards


def scene_themes(t, dur):
    """The themes on a turning ring, slowing down to one, which comes at
    the camera at the end."""
    img = BACKDROP.copy().convert("RGBA")
    n = len(CARDS)
    p = 1 - clamp(t / (dur - 0.6))
    spin = 2 * math.pi * 0.75 * p * p
    rush = clamp((t - (dur - 1.1)) / 1.1) ** 2
    order = []
    for i in range(n):
        a = 2 * math.pi * i / n + spin
        order.append((math.cos(a), math.sin(a), a, i))
    pitch = math.radians(-11) * (1 - rush)
    for c, s_, a, i in sorted(order):
        pic, (w, h), flip, (fw, fh) = CARDS[i]
        # The front card at the origin's distance; the ring behind it.
        x, z = RING_R * s_, RING_R * (c - 1) + (1150 * rush if i == 0 else 0)
        dim = 0.68 * (1 - c) / 2 + 0.12 * abs(s_)
        kw = {"spin": (a, 0), "view": (0, pitch), "lift": -40 * (1 - rush)}
        place(img, flip, corners(fw, fh, (x, h / 2 + 14 + fh / 2, z), **kw), 1 - rush, dim)
        place(img, pic, corners(w, h, (x, 0, z), **kw), 1.0 if i == 0 else 1 - rush, dim)
    caption(img, t, dur, "A theme for every mood", "Built in, or make your own", accent=VIOLET)
    return img


# Where each window comes from as it flies in to its tile: x, y, z, and its
# turn in degrees (yaw, pitch).
FLY_FROM = [(-1500, -500, 900, 70, -20), (1500, -650, 700, -75, 25), (-1300, 800, 1000, 60, 35), (1500, 700, 800, -65, -30)]


def scene_tiling(t, dur):
    """Windows fly in from all sides and snap into their tiles."""
    img = BACKDROP.copy().convert("RGBA")
    # The desktop leans back while they land, and settles when they have.
    lean = 1 - ease((t - 0.2) / 2.2)
    view = (math.radians(14) * lean, math.radians(12) * lean)
    size = 1 - 0.16 * lean
    place(img, TILING.base, corners(*TILING.size, (0, 0, 0), view=view, size=size))
    for i, (pic, (w, h), (cx, cy), shade) in enumerate(TILING.windows):
        k = back_out((t - 0.35 - 0.28 * i) / 0.95)
        if t < 0.35 + 0.28 * i:
            continue
        x, y, z, yaw, tilt = FLY_FROM[i % len(FLY_FROM)]
        off = 1 - k
        at = (cx + x * off, cy + y * off, max(z * off, 0) + 2)
        place(img, shade, corners(w + 180, h + 180, (at[0], at[1] + 6, 1), view=view, size=size), 0.6 * clamp(k))
        place(img, pic, corners(w, h, at, spin=(math.radians(yaw) * off, math.radians(tilt) * off), view=view, size=size),
              clamp((t - 0.35 - 0.28 * i) / 0.2))
    caption(img, t, dur, "Window tiling, hotkeys and AI", "Everything one hotkey away", accent=EMERALD)
    return img


def scene_new(t, dur):
    img = BACKDROP.copy().convert("RGBA")
    text_center(img, 330, "What's new in", font(REG, 64), CYAN, clamp(t / 0.4), int((1 - ease_out(t / 0.5)) * 24))
    text_center(img, 420, VERSION, font(BOLD, 260), TEXT, clamp((t - 0.25) / 0.4), int((1 - ease_out((t - 0.25) / 0.5)) * 36))
    return img


# Cut to the times record.sh prints, in source seconds. The cursors clip:
# five lines selected, Shift + Q, and typing on all of them (from
# CURSORS_TYPE_AT).
CURSORS_SEGS = [(0.6, 10.2, 1.0)]
CURSORS_TYPE_AT = 3.5 - 0.6
# The projects clip, without part of the wait on the list: "weather" typed
# into it, that project's files (from PROJECTS_FILES_AT) and one opened.
PROJECTS_SEGS = [(0.6, 3.0, 1.0), (3.5, 9.2, 1.0)]
PROJECTS_FILES_AT = 2.4 + (5.2 - 3.5)
# The aether clip, without the waits between clicks: Aether opening, a
# photo picked (from AETHER_PICK_AT), its colors extracted, and the
# theme named and applied (AETHER_APPLY_AT).
AETHER_SEGS = [(0.7, 2.4, 1.0), (4.5, 6.2, 1.0), (7.2, 8.8, 1.0), (9.8, 11.5, 1.0), (12.4, 20.9, 1.0)]
AETHER_PICK_AT = 1.7 + (5.1 - 4.5)
AETHER_APPLY_AT = 6.7 + (15.6 - 12.4)
# Closer, on each clip's window.
CURSORS_ZOOM = (2.2, 0.25, 0.29)
PROJECTS_ZOOM = (1.7, 0.29, 0.44)
AETHER_ZOOM = (1.38, 0.0, 0.0)


def zoom(img, z, fx=0.5, fy=0.5):
    """Crops img around (fx, fy) by z and scales it back to full size."""
    if z <= 1.001:
        return img
    cw, ch = W / z, H / z
    x = clamp(fx * W - cw / 2, 0, W - cw)
    y = clamp(fy * H - ch / 2, 0, H - ch)
    return img.resize((W, H), Image.BICUBIC, box=(x, y, x + cw, y + ch))


def ring(img, x, y, r, alpha, color=CYAN):
    """A highlight ring around a point, for pointing at a panel button."""
    if alpha <= 0:
        return
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([x - r, y - r, x + r, y + r], outline=color + (int(255 * alpha),), width=8)
    img.alpha_composite(layer)


def zoom_between(frame, target, k):
    """The whole frame at k 0, target's (zoom, x, y) at k 1."""
    z, fx, fy = target
    return zoom(frame, 1 + (z - 1) * k, 0.5 + (fx - 0.5) * k, 0.5 + (fy - 0.5) * k)


def scene_cursors(t, dur):
    img = zoom_between(CURSORS.at(t), CURSORS_ZOOM, ease((t - 0.3) / 0.9))
    if t < CURSORS_TYPE_AT:
        caption(img, t, CURSORS_TYPE_AT, "Edit in several places at once", keys=["Shift", "Q"], accent=CYAN)
    else:
        caption(img, t - CURSORS_TYPE_AT, dur - CURSORS_TYPE_AT, "Type once, and every line changes",
                "New in Neovim 0.13", accent=CYAN)
    return img


def scene_projects(t, dur):
    img = zoom_between(PROJECTS.at(t), PROJECTS_ZOOM, ease((t - 0.3) / 0.9))
    if t < PROJECTS_FILES_AT:
        caption(img, t, PROJECTS_FILES_AT, "Find a project in Neovim", keys=["Space", "F", "P"],
                accent=VIOLET, in_turn=True)
    else:
        caption(img, t - PROJECTS_FILES_AT, dur - PROJECTS_FILES_AT, "Then open one of its files",
                "Fixed: the project list didn't work", accent=EMERALD)
    return img


def scene_aether(t, dur):
    k = ease((t - 0.9) / 0.8) * (1 - ease((t - AETHER_APPLY_AT) / 0.7))
    img = zoom_between(AETHER.at(t), AETHER_ZOOM, k)
    if t < AETHER_PICK_AT:
        caption(img, t, AETHER_PICK_AT, "Build your own theme", keys=["Ctrl", "Shift", "A"], accent=VIOLET)
    elif t < AETHER_APPLY_AT:
        caption(img, t - AETHER_PICK_AT, AETHER_APPLY_AT - AETHER_PICK_AT, "Pick a photo you love",
                accent=VIOLET)
    else:
        caption(img, t - AETHER_APPLY_AT, dur - AETHER_APPLY_AT, "And your whole desktop wears its colors",
                "Fixed: Aether offered an upgrade that broke it", accent=EMERALD)
    return img


FIXES = [
    ("Updates no longer stop and wait on Debian with Docker", EMERALD),
    ("Installing Visual Studio Code also sets up its updates", EMERALD),
    ("The menu finds your apps, even if one's entry is faulty", EMERALD),
    ("An app you removed can be installed from the menu again", EMERALD),
]
UPDATED = "Neovim 0.13.0 \u00b7 cliamp 3.1.0 \u00b7 Codex 0.180.0 \u00b7 Grok Build 1.0.118 \u00b7 Oh My Pi 19.8.9 \u00b7 Pi 1.11.0"
FIXES_TITLE = "More fixes and updates"


def scene_fixes(t, dur):
    img = BACKDROP.copy().convert("RGBA")
    text_center(img, 170, FIXES_TITLE, font(BOLD, 96), TEXT, clamp(t / 0.4),
                int((1 - ease_out(t / 0.5)) * 24))
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    f = font(REG, 42)
    rows = [d.textlength(line, font=f) for line, _ in FIXES]
    x0 = (W - max(rows) - 48) / 2
    y = 380 if UPDATED else 420
    for i, (line, accent) in enumerate(FIXES):
        p = ease_out((t - 0.4 - 0.25 * i) / 0.4)
        if p > 0:
            a = int(255 * p)
            yy = y + int((1 - p) * 16)
            d.rounded_rectangle([x0, yy + 12, x0 + 12, yy + 50], 6, fill=accent + (a,))
            d.text((x0 + 48, yy), line, font=f, fill=TEXT + (a,))
        y += 92
    img.alpha_composite(layer)
    if UPDATED:
        p = clamp((t - 1.4) / 0.5)
        text_center(img, 760, "Updated", font(BOLD, 40), CYAN, p)
        text_center(img, 830, UPDATED, font(REG, 36), DIM, p)
    return img


def scene_outro(t, dur):
    img = BACKDROP.copy().convert("RGBA")
    lg = LOGO.resize((220, 220), Image.LANCZOS)
    la = clamp(t / 0.5)
    lg.putalpha(lg.getchannel("A").point(lambda v: int(v * la)))
    img.alpha_composite(lg, ((W - 220) // 2, 230))
    text_center(img, 500, f"OhMyDebn {VERSION}", font(BOLD, 110), TEXT, clamp((t - 0.3) / 0.5))
    text_center(img, 660, "ohmydebn.org", font(BOLD, 72), CYAN, clamp((t - 0.7) / 0.5))
    text_center(img, 790, "Free and open source", font(REG, 40), DIM, clamp((t - 1.1) / 0.5))
    # Fade to black at the very end.
    k = clamp((t - (dur - 0.6)) / 0.6)
    if k > 0:
        img = Image.blend(img, Image.new("RGBA", (W, H), (0, 0, 0, 255)), k)
    return img


# ---------- timeline ----------

XF = 0.5  # crossfade between scenes

if __name__ == "__main__":
    RAW = os.path.join(sys.argv[1], "raw")
    out = sys.argv[2]
    preview = None
    if len(sys.argv) > 4 and sys.argv[3] == "--preview":
        preview = [float(x) for x in sys.argv[4].split(",")]

    BACKDROP = backdrop()
    LOGO = logo(600)
    CURSORS = Clip(os.path.join(RAW, "cursors.mp4"), CURSORS_SEGS)
    PROJECTS = Clip(os.path.join(RAW, "projects.mp4"), PROJECTS_SEGS)
    AETHER = Clip(os.path.join(RAW, "aether.mp4"), AETHER_SEGS)

    DESKTOP = Desktop("desktop")
    TILING = Desktop("tiling")
    CARDS = theme_cards()

    scenes = [
        (scene_intro, 3.6),
        (scene_desktop, 4.6),
        (scene_themes, 4.4),
        (scene_tiling, 4.0),
        (scene_new, 2.2),
        (scene_cursors, CURSORS.length),
        (scene_projects, PROJECTS.length),
        (scene_aether, AETHER.length),
        (scene_fixes, 6.0),
        (scene_outro, 4.6),
    ]
    starts, s = [], 0.0
    for fn, dur in scenes:
        starts.append(s)
        s += dur - XF
    total = s + XF
    frames = int(total * FPS)
    print(f"total {total:.1f}s, {frames} frames", file=sys.stderr)

    def frame_at(t):
        layers = []
        for (fn, dur), st in zip(scenes, starts):
            if st <= t < st + dur:
                layers.append((fn(t - st, dur), st, dur))
        img = layers[0][0]
        if len(layers) > 1:
            _, st, _ = layers[1]
            k = ease((t - st) / XF)
            img = Image.blend(layers[0][0], layers[1][0], k)
        return img.convert("RGB")

    def frame_bytes(i):
        return frame_at(i / FPS).tobytes()

    if preview:
        # Clips only read forward, so in time order; they skip to where they're asked.
        for p in sorted(preview):
            frame_at(min(round(p * FPS), frames - 1) / FPS).save(f"{out}-{p:05.1f}.png")
        for clip in (CURSORS, PROJECTS, AETHER):
            clip.proc.kill()
        sys.exit(0)

    enc = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
         "-i", "-", "-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo", "-shortest",
         "-c:v", "libx264", "-preset", "slow", "-crf", "20", "-pix_fmt", "yuv420p", "-profile:v", "high",
         "-c:a", "aac", "-b:a", "64k", "-movflags", "+faststart", out], stdin=subprocess.PIPE)
    # The frames before the first clip don't depend on one another, and the 3D
    # ones are slow to draw, so they're shared out among the processors, a
    # batch at a time to keep memory in check.
    still_frames = int(starts[[fn for fn, _ in scenes].index(scene_cursors)] * FPS)
    with multiprocessing.get_context("fork").Pool() as pool:
        for i in range(0, still_frames, 60):
            for raw in pool.map(frame_bytes, range(i, min(i + 60, still_frames)), chunksize=2):
                enc.stdin.write(raw)
    for i in range(still_frames, frames):
        enc.stdin.write(frame_bytes(i))
        if i % 150 == 0:
            print(f"{i}/{frames}", file=sys.stderr)
    enc.stdin.close()
    enc.wait()
