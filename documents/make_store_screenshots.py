#!/usr/bin/env python3
"""
Beautiful App Store screenshots: dark stadium gradient bg + phone mockup + bold headline.
Output: 1290×2796 PNG per screen.
"""

import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SRC = "/Users/evgenij/Desktop/13akk/ScreensForStore"
OUT = "/Users/evgenij/Desktop/13akk/ScreensForStore"

W, H = 1290, 2796

# ─── Screen definitions ────────────────────────────────────────────────────────

SCREENS = [
    {
        "raw": "real_01_home.png",
        "out": "screen_01.png",
        "tag": "FOOTBALL CAREER RPG",
        "headline": ["Build Your", "Football Legacy"],
        "bg_stops": [(8, 16, 36), (10, 30, 18), (6, 44, 10)],
        "glow": (22, 163, 74),
    },
    {
        "raw": "real_02_game.png",
        "out": "screen_02.png",
        "tag": "SWIPE TO DECIDE",
        "headline": ["Every Swipe", "Shapes Your Career"],
        "bg_stops": [(8, 16, 36), (10, 30, 18), (6, 44, 10)],
        "glow": (22, 163, 74),
    },
    {
        "raw": "real_04_rewards.png",
        "out": "screen_03.png",
        "tag": "50+ ACHIEVEMENTS",
        "headline": ["Unlock Your", "Football Legacy"],
        "bg_stops": [(30, 20, 4), (50, 30, 4), (30, 20, 4)],
        "glow": (245, 158, 11),
    },
    {
        "raw": "real_05_daily.png",
        "out": "screen_04.png",
        "tag": "DAILY CHALLENGE",
        "headline": ["New Challenge", "Every Day"],
        "bg_stops": [(36, 8, 8), (60, 10, 10), (36, 8, 8)],
        "glow": (239, 68, 68),
    },
    {
        "raw": "real_05_settings.png",
        "out": "screen_05.png",
        "tag": "YOUR GAME YOUR RULES",
        "headline": ["Sound, Haptics", "& More"],
        "bg_stops": [(8, 16, 36), (10, 30, 18), (6, 44, 10)],
        "glow": (22, 163, 74),
    },
]

# ─── Font loading ─────────────────────────────────────────────────────────────

def font(size, bold=False):
    paths = [
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/Library/Fonts/Arial Bold.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ] if bold else [
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ]
    for p in paths:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()

# ─── Background gradient ──────────────────────────────────────────────────────

def make_bg(stops):
    bg = Image.new("RGB", (W, H))
    draw = ImageDraw.Draw(bg)
    n = len(stops)
    for y in range(H):
        t = y / (H - 1)
        seg = t * (n - 1)
        lo, hi = int(seg), min(int(seg) + 1, n - 1)
        f = seg - lo
        r = int(stops[lo][0] + f * (stops[hi][0] - stops[lo][0]))
        g = int(stops[lo][1] + f * (stops[hi][1] - stops[lo][1]))
        b = int(stops[lo][2] + f * (stops[hi][2] - stops[lo][2]))
        draw.line([(0, y), (W - 1, y)], fill=(r, g, b))
    return bg

# ─── Glow circle helper ───────────────────────────────────────────────────────

def add_glow(canvas, cx, cy, radius, color, alpha=60):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([(cx - radius, cy - radius), (cx + radius, cy + radius)],
              fill=(*color, alpha))
    blurred = layer.filter(ImageFilter.GaussianBlur(radius // 2))
    canvas.alpha_composite(blurred)

# ─── Phone mockup ─────────────────────────────────────────────────────────────

PHONE_W = 820          # phone outer width
PHONE_H = 1780         # phone outer height (≈ iPhone 16 Plus ratio)
PHONE_CORNER = 58      # corner radius
BEZEL_X = 22           # left/right bezel
BEZEL_TOP = 50         # top bezel
BEZEL_BOT = 38         # bottom bezel
PHONE_X = (W - PHONE_W) // 2
PHONE_Y = H - PHONE_H - 60   # 60px gap from bottom

SCREEN_X = PHONE_X + BEZEL_X
SCREEN_Y = PHONE_Y + BEZEL_TOP
SCREEN_W = PHONE_W - BEZEL_X * 2
SCREEN_H = PHONE_H - BEZEL_TOP - BEZEL_BOT


def draw_phone(canvas_rgba, screenshot_img):
    # Drop shadow
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [(PHONE_X + 12, PHONE_Y + 24), (PHONE_X + PHONE_W + 12, PHONE_Y + PHONE_H + 24)],
        radius=PHONE_CORNER + 4, fill=(0, 0, 0, 160))
    shadow = shadow.filter(ImageFilter.GaussianBlur(28))
    canvas_rgba.alpha_composite(shadow)

    # Phone body (dark titanium)
    body = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    bd.rounded_rectangle(
        [(PHONE_X, PHONE_Y), (PHONE_X + PHONE_W, PHONE_Y + PHONE_H)],
        radius=PHONE_CORNER, fill=(22, 24, 28, 255))
    canvas_rgba.alpha_composite(body)

    # Screen background (black)
    scr_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    scr_d = ImageDraw.Draw(scr_layer)
    scr_d.rectangle(
        [(SCREEN_X, SCREEN_Y), (SCREEN_X + SCREEN_W, SCREEN_Y + SCREEN_H)],
        fill=(0, 0, 0, 255))
    canvas_rgba.alpha_composite(scr_layer)

    # Paste screenshot scaled to screen
    shot = screenshot_img.convert("RGBA").resize((SCREEN_W, SCREEN_H), Image.LANCZOS)
    canvas_rgba.alpha_composite(shot, (SCREEN_X, SCREEN_Y))

    # Thin highlight border on phone body
    hl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    hd.rounded_rectangle(
        [(PHONE_X, PHONE_Y), (PHONE_X + PHONE_W, PHONE_Y + PHONE_H)],
        radius=PHONE_CORNER, outline=(255, 255, 255, 45), width=3)
    canvas_rgba.alpha_composite(hl)

    # Side button (right edge, power button)
    btn = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    btd = ImageDraw.Draw(btn)
    bx = PHONE_X + PHONE_W
    btd.rounded_rectangle([(bx - 4, PHONE_Y + 240), (bx + 8, PHONE_Y + 340)],
                           radius=4, fill=(40, 42, 46, 255))
    canvas_rgba.alpha_composite(btn)


# ─── Decorative dots ──────────────────────────────────────────────────────────

def add_dots(canvas_rgba, glow_color):
    dot = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(dot)
    positions = [
        (120, 260, 8), (180, 410, 5), (90, 520, 6),
        (1170, 300, 7), (1210, 480, 5), (1140, 600, 9),
        (200, 680, 4), (1100, 650, 4),
    ]
    for x, y, r in positions:
        d.ellipse([(x - r, y - r), (x + r, y + r)],
                  fill=(*glow_color, 120))
    canvas_rgba.alpha_composite(dot)


# ─── Main ─────────────────────────────────────────────────────────────────────

f_tag = font(44, bold=True)
f_h1 = font(118, bold=True)
f_h2 = font(118, bold=True)

for s in SCREENS:
    raw_path = os.path.join(SRC, s["raw"])
    if not os.path.exists(raw_path):
        # fall back to screen_XX raw name pattern
        alt = raw_path.replace("real_04_rewards", "real_04_rewards")
        if not os.path.exists(alt):
            print(f"  SKIP: {raw_path}")
            continue

    screenshot = Image.open(raw_path)

    # Background
    bg = make_bg(s["bg_stops"]).convert("RGBA")

    # Atmospheric glow blobs
    add_glow(bg, W // 2, 460, 420, s["glow"], alpha=55)          # top center glow
    add_glow(bg, PHONE_X + PHONE_W // 2, PHONE_Y + PHONE_H, 380, s["glow"], alpha=70)  # under phone
    add_glow(bg, 60, 350, 260, s["glow"], alpha=30)               # top-left
    add_glow(bg, W - 60, 400, 200, s["glow"], alpha=25)           # top-right

    # Decorative dots
    add_dots(bg, s["glow"])

    # Phone mockup
    draw_phone(bg, screenshot)

    draw = ImageDraw.Draw(bg)

    # ── Tag pill ────────────────────────────────────────────────────────
    tag_text = s["tag"]
    tb = draw.textbbox((0, 0), tag_text, font=f_tag)
    tw, th = tb[2] - tb[0], tb[3] - tb[1]
    px, py = 40, 22
    pill_w, pill_h = tw + px * 2, th + py * 2
    pill_x = (W - pill_w) // 2
    pill_y = 148

    pill_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pill_layer)
    pd.rounded_rectangle(
        [(pill_x, pill_y), (pill_x + pill_w, pill_y + pill_h)],
        radius=pill_h // 2, fill=(*s["glow"], 255))
    bg.alpha_composite(pill_layer)
    draw = ImageDraw.Draw(bg)
    draw.text((pill_x + px - tb[0], pill_y + py - tb[1]),
              tag_text, font=f_tag, fill=(255, 255, 255, 255))

    # ── Headline ────────────────────────────────────────────────────────
    lines = s["headline"]
    line_h = 132   # line height px
    total_text_h = len(lines) * line_h
    text_y_start = pill_y + pill_h + 40

    for i, line in enumerate(lines):
        lb = draw.textbbox((0, 0), line, font=f_h1)
        lw = lb[2] - lb[0]
        lx = (W - lw) // 2 - lb[0]
        ly = text_y_start + i * line_h - lb[1]
        # Soft white shadow
        draw.text((lx + 3, ly + 4), line, font=f_h1, fill=(0, 0, 0, 80))
        draw.text((lx, ly), line, font=f_h1, fill=(255, 255, 255, 255))

    # Save
    final = bg.convert("RGB")
    out_path = os.path.join(OUT, s["out"])
    final.save(out_path, "PNG")
    print(f"  ✓ {s['out']}  ({os.path.getsize(out_path) // 1024} KB)")

print("\nDone →", OUT)
