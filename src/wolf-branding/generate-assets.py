#!/usr/bin/env python3
"""Generate every WOLF visual asset from logo/wolf-os-white.svg.

Run from the repository root:  python3 src/wolf-branding/generate-assets.py
Requires: cairosvg, Pillow, ImageMagick (only for optional video frames).
"""
import io
import math
import os
import shutil
import subprocess
from pathlib import Path

import cairosvg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
IN = ROOT / "build/config/includes.chroot/usr/share"
ICO = IN / "icons"
WHITE_SVG = ROOT / "logo/wolf-os-white.svg"
BLACK_SVG = ROOT / "logo/wolf-os.svg"

INK = (8, 9, 10)
MATTE = (14, 15, 17)
WHITE = (244, 246, 248)
SILVER = (185, 194, 204)
STEEL = (121, 130, 140)
ACCENT = (215, 222, 230)
AMBER = (227, 166, 75)

VERSION = "1.0.1"


def svg_path(svg_file):
    text = svg_file.read_text(encoding="utf-8")
    i = text.find(' d="')
    j = text.find('"', i + 4)
    return text[i + 4:j]


WOLF_D = svg_path(WHITE_SVG)


def font(size, style="Regular"):
    candidates = [
        f"/usr/share/fonts/truetype/noto/NotoSans-{style}.ttf",
        f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if style == 'Bold' else ''}.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    for c in candidates:
        if os.path.exists(c):
            try:
                return ImageFont.truetype(c, size)
            except Exception:
                pass
    return ImageFont.load_default()


def vertical_gradient(w, h, top, bottom):
    img = Image.new("RGB", (w, h), top)
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        px_row = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = px_row
    return img


def radial_glow(w, h, center, radius, color, strength=255):
    layer = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(layer)
    cx, cy = center
    steps = 40
    for i in range(steps, 0, -1):
        r = int(radius * i / steps)
        a = int(strength * (1 - i / steps) ** 1.6)
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=a)
    layer = layer.filter(ImageFilter.GaussianBlur(radius * 0.18))
    tint = Image.new("RGB", (w, h), color)
    return tint, layer


def add_glow(img, center, radius, color, strength=120):
    tint, mask = radial_glow(img.width, img.height, center, radius, color, strength)
    return Image.composite(tint, img, mask.point(lambda v: int(v * 0.85)))


def render_wolf(width, color_fill=None):
    svg = WHITE_SVG.read_text(encoding="utf-8")
    if color_fill:
        svg = svg.replace('fill="#FFFFFF"', f'fill="{color_fill}"')
    png = cairosvg.svg2png(bytestring=svg.encode(), output_width=width)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def paste_alpha(base, overlay, xy, alpha=1.0, blur=0):
    if blur:
        overlay = overlay.filter(ImageFilter.GaussianBlur(blur))
    if alpha < 1.0:
        a = overlay.getchannel("A").point(lambda v: int(v * alpha))
        overlay.putalpha(a)
    base.alpha_composite(overlay, xy)


def draw_tracked(draw, xy, text, fnt, fill, tracking):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + tracking
    return x


def tracked_width(draw, text, fnt, tracking):
    return sum(draw.textlength(ch, font=fnt) for ch in text) + tracking * (len(text) - 1)


def wallpaper(light=False, with_text=True, size=(1920, 1080)):
    w, h = size
    if light:
        base = vertical_gradient(w, h, (250, 251, 252), (222, 227, 232))
        mark = render_wolf(int(h * 0.78), "#121417")
        text_col = (16, 18, 20)
        sub_col = (78, 86, 94)
        line_col = (120, 130, 140)
        ring_col = (0, 0, 0, 26)
        glow_col = (255, 255, 255)
    else:
        base = vertical_gradient(w, h, (19, 21, 24), (4, 5, 6))
        mark = render_wolf(int(h * 0.86), "#FFFFFF")
        text_col = WHITE
        sub_col = STEEL
        line_col = SILVER
        ring_col = (255, 255, 255, 22)
        glow_col = (40, 47, 56)

    base = add_glow(base, (int(w * 0.66), int(h * 0.42)), int(h * 0.62), glow_col, 110 if not light else 160)
    img = base.convert("RGBA")

    # giant watermark mark, right side
    mw = int(h * 0.98)
    mark = mark.resize((mw, int(mark.height * mw / mark.width)), Image.LANCZOS)
    mx = int(w * 0.56)
    my = int(h * 0.50 - mark.height / 2)
    paste_alpha(img, mark, (mx, my), 0.16 if not light else 0.12, blur=1)

    d = ImageDraw.Draw(img)
    # concentric roar rings
    cx, cy, r0 = int(w * 0.72), int(h * 0.45), int(h * 0.20)
    for i, rr in enumerate((r0, int(r0 * 1.28), int(r0 * 1.62))):
        d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline=ring_col, width=2 if i == 0 else 1)

    if with_text:
        x = int(w * 0.075)
        y = int(h * 0.66)
        f_word = font(int(h * 0.115), "Regular")
        f_sub = font(int(h * 0.016), "Regular")
        f_ver = font(int(h * 0.013), "Regular")
        draw_tracked(d, (x, y), "WOLF", f_word, text_col, int(h * 0.012))
        lw = int(w * 0.13)
        d.rectangle((x, y + int(h * 0.145), x + lw, y + int(h * 0.145) + 2), fill=line_col)
        draw_tracked(d, (x + lw + 24, y + int(h * 0.136)), "PRIVATE BY DESIGN", f_sub, sub_col, int(h * 0.006))
        draw_tracked(d, (x, y + int(h * 0.176)), "VERSION " + VERSION, f_ver, sub_col, int(h * 0.005))

    # vignette
    vig = Image.new("L", (w, h), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse((-int(w * 0.15), -int(h * 0.20), int(w * 1.15), int(h * 1.20)), fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(int(w * 0.04)))
    dark = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    img = Image.composite(img, dark, vig)
    return img.convert("RGB")


def centered_rings_frames(outdir, frames=36, size=720):
    outdir.mkdir(parents=True, exist_ok=True)
    for old in outdir.glob("ring-*.png"):
        old.unlink()
    scale = 2
    s = size * scale
    for i in range(frames):
        im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        r = int(s * 0.41)
        cx = cy = s // 2
        d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(255, 255, 255, 42), width=2 * scale)
        for t in range(0, 360, 30):
            a = math.radians(t)
            x1, y1 = cx + (r - 5 * scale) * math.cos(a), cy + (r - 5 * scale) * math.sin(a)
            x2, y2 = cx + (r + 5 * scale) * math.cos(a), cy + (r + 5 * scale) * math.sin(a)
            d.line((x1, y1, x2, y2), fill=(255, 255, 255, 34), width=1 * scale)
        start = i * (360 / frames)
        arc = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ad = ImageDraw.Draw(arc)
        ad.arc((cx - r, cy - r, cx + r, cy + r), start=start, end=start + 86,
               fill=(255, 255, 255, 235), width=4 * scale)
        glow = arc.filter(ImageFilter.GaussianBlur(7 * scale))
        im = Image.alpha_composite(im, glow)
        im = Image.alpha_composite(im, arc)
        im = im.resize((size, size), Image.LANCZOS)
        im.save(outdir / f"ring-{i:02d}.png")
    # static ring for QML rotation
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    r = int(s * 0.41)
    cx = cy = s // 2
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(255, 255, 255, 46), width=2 * scale)
    for t in range(0, 360, 30):
        a = math.radians(t)
        d.line((cx + (r - 4 * scale) * math.cos(a), cy + (r - 4 * scale) * math.sin(a),
                cx + (r + 4 * scale) * math.cos(a), cy + (r + 4 * scale) * math.sin(a)),
               fill=(255, 255, 255, 38), width=1 * scale)
    d.arc((cx - r, cy - r, cx + r, cy + r), start=20, end=110, fill=(255, 255, 255, 240), width=4 * scale)
    ring = im.resize((size, size), Image.LANCZOS)
    ring.save(outdir / "ring.png")
    return ring


def icon_svg(body, size=512):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" '
            f'width="{size}" height="{size}">' + body + "</svg>")


def wolf_group(x, y, w, h, fill="#F4F6F8", opacity=1.0):
    return (f'<g transform="translate({x},{y}) scale({w/1024:.6f},{h/768:.6f})" '
            f'opacity="{opacity}"><path fill="{fill}" d="{WOLF_D}"/></g>')


def app_tile_svg(inner, size=512):
    body = ('<rect x="16" y="16" width="480" height="480" rx="112" fill="#0B0C0E"/>'
            '<rect x="24" y="24" width="464" height="464" rx="104" fill="none" stroke="#FFFFFF" stroke-opacity="0.10" stroke-width="2"/>'
            + inner)
    return icon_svg(body, size)


def folder_icon_svg(open_folder=False):
    if open_folder:
        shape = ('<path d="M56 176 v-38 a30 30 0 0 1 30 -30 h138 l46 48 h176 a26 26 0 0 1 26 26 v34 H56 z" fill="#181A1E" stroke="#3B424B" stroke-width="3"/>'
                 '<path d="M84 216 h404 l-42 196 a30 30 0 0 1 -30 24 H64 a30 30 0 0 1 -30 -30 V236 a20 20 0 0 1 20 -20 z" fill="#101215" stroke="#3B424B" stroke-width="3"/>')
    else:
        shape = ('<path d="M56 168 a30 30 0 0 1 30 -30 h138 l46 48 h186 a30 30 0 0 1 30 30 v236 a30 30 0 0 1 -30 30 H86 a30 30 0 0 1 -30 -30 z" fill="#17191D" stroke="#3B424B" stroke-width="3"/>'
                 '<path d="M56 216 h400" stroke="#2B3138" stroke-width="2"/>')
    return icon_svg(shape + wolf_group(150, 205, 212, 159, "#F4F6F8", 0.95))


def terminal_icon_svg():
    body = ('<rect x="40" y="66" width="432" height="380" rx="34" fill="#0C0D0F" stroke="#3B424B" stroke-width="3"/>'
            '<path d="M40 100 a34 34 0 0 1 34 -34 h364 a34 34 0 0 1 34 34 v30 H40 z" fill="#16181C"/>'
            '<circle cx="84" cy="98" r="7" fill="#E06C75"/><circle cx="110" cy="98" r="7" fill="#E3A64B"/><circle cx="136" cy="98" r="7" fill="#8FA6A0"/>'
            '<rect x="76" y="322" width="86" height="7" rx="3.5" fill="#F4F6F8"/>'
            '<rect x="76" y="342" width="140" height="7" rx="3.5" fill="#7B858F"/>'
            + wolf_group(266, 178, 156, 117, "#F4F6F8", 0.96))
    return icon_svg(body)


def settings_icon_svg():
    teeth = []
    for i in range(12):
        teeth.append(f'<rect x="244" y="42" width="24" height="44" rx="8" fill="#3A424B" transform="rotate({i*30} 256 256)"/>')
    body = (''.join(teeth) +
            '<circle cx="256" cy="256" r="142" fill="#20252B"/>'
            '<circle cx="256" cy="256" r="112" fill="#0E1013"/>'
            + wolf_group(150, 186, 212, 159, "#F4F6F8", 0.97))
    return icon_svg(body)


def start_icon_svg():
    body = ('<circle cx="256" cy="256" r="228" fill="#0B0C0E" stroke="#FFFFFF" stroke-opacity="0.12" stroke-width="3"/>'
            '<circle cx="256" cy="256" r="196" fill="none" stroke="#FFFFFF" stroke-opacity="0.18" stroke-width="1"/>'
            + wolf_group(126, 156, 260, 195, "#F4F6F8", 1.0))
    return icon_svg(body)


def square_mark_png(size, dark_bg=True):
    if dark_bg:
        svg = app_tile_svg(wolf_group(86, 130, 340, 255))
    else:
        svg = icon_svg(wolf_group(40, 100, 432, 324))
    png = cairosvg.svg2png(bytestring=svg.encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def write_icons():
    hicolor = ICO / "hicolor"
    for s in (16, 24, 32, 48, 64, 128, 256, 512):
        d = hicolor / str(s) / "apps"
        d.mkdir(parents=True, exist_ok=True)
        square_mark_png(s, dark_bg=True).save(d / "wolf-os.png")
        square_mark_png(s, dark_bg=False).save(d / "wolf-os-white.png")

    theme = ICO / "Wolf"
    apps = theme / "scalable" / "apps"
    places = theme / "scalable" / "places"
    apps.mkdir(parents=True, exist_ok=True)
    places.mkdir(parents=True, exist_ok=True)
    (theme / "index.theme").write_text("""[Icon Theme]
Name=Wolf
Comment=Monochrome WOLF icon theme
Inherits=breeze-dark
Directories=scalable/apps,scalable/places

[scalable/apps]
Size=512
Type=Scalable
MinSize=16
MaxSize=512
Context=Applications

[scalable/places]
Size=512
Type=Scalable
MinSize=16
MaxSize=512
Context=Places
""", encoding="utf-8")

    icons = {
        "wolf-os.svg": start_icon_svg(),
        "start-here-kde.svg": start_icon_svg(),
        "start-here.svg": start_icon_svg(),
        "system-file-manager.svg": folder_icon_svg(),
        "org.kde.dolphin.svg": folder_icon_svg(),
        "wolf-files.svg": folder_icon_svg(),
        "utilities-terminal.svg": terminal_icon_svg(),
        "org.kde.konsole.svg": terminal_icon_svg(),
        "wolf-terminal.svg": terminal_icon_svg(),
        "preferences-system.svg": settings_icon_svg(),
        "org.kde.systemsettings.svg": settings_icon_svg(),
        "wolf-settings.svg": settings_icon_svg(),
        "distributor-logo-wolf.svg": start_icon_svg(),
        "applications-system.svg": settings_icon_svg(),
    }
    for name, svg in icons.items():
        (apps / name).write_text(svg, encoding="utf-8")
    for name in ("folder.svg", "folder-open.svg", "user-home.svg", "inode-directory.svg"):
        (places / name).write_text(folder_icon_svg(open_folder=name == "folder-open.svg"), encoding="utf-8")


def write_splash_assets():
    wp = wallpaper(False, True)
    IN.joinpath("wallpapers/wolf-dark/contents/images").mkdir(parents=True, exist_ok=True)
    IN.joinpath("wallpapers/wolf-light/contents/images").mkdir(parents=True, exist_ok=True)
    wp.save(IN / "wallpapers/wolf-dark/contents/images/1920x1080.png")
    wp.resize((640, 360), Image.LANCZOS).save(IN / "wallpapers/wolf-dark/contents/screenshot.png")
    wp.resize((640, 360), Image.LANCZOS).save(IN / "wallpapers/wolf-dark/contents/screenshot.png")
    wpl = wallpaper(True, True)
    wpl.save(IN / "wallpapers/wolf-light/contents/images/1920x1080.png")
    wpl.resize((640, 360), Image.LANCZOS).save(IN / "wallpapers/wolf-light/contents/screenshot.png")
    wp.save(IN / "backgrounds/wolf-dark.png")
    wpl.save(IN / "backgrounds/wolf-light.png")

    # look-and-feel splash assets
    lf = IN / "plasma/look-and-feel/org.wolf.desktop/contents"
    (lf / "splash/images").mkdir(parents=True, exist_ok=True)
    (lf / "previews").mkdir(parents=True, exist_ok=True)
    wp.save(lf / "splash/images/background.jpg", quality=92)
    wp.resize((1080, 608), Image.LANCZOS).save(lf / "previews/preview.png")
    mark = render_wolf(520)
    mark.save(lf / "splash/images/logo.png")
    ring = Image.open(IN / "plymouth/themes/wolf/ring.png") if (IN / "plymouth/themes/wolf/ring.png").exists() else None
    if ring is None:
        ring = centered_rings_frames(IN / "plymouth/themes/wolf", size=720)
    ring.save(lf / "splash/images/ring.png")

    # SDDM
    sddm = IN / "sddm/themes/wolf"
    sddm.mkdir(parents=True, exist_ok=True)
    sddm_wp = wallpaper(False, False)
    sddm_wp.save(sddm / "background.jpg", quality=93)
    big = render_wolf(760)
    big.save(sddm / "logo-mark.png")
    ring.save(sddm / "ring.png")
    avatar = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    ad = ImageDraw.Draw(avatar)
    ad.ellipse((8, 8, 248, 248), fill=(18, 20, 24, 255), outline=(255, 255, 255, 40), width=3)
    av = render_wolf(196)
    avatar.alpha_composite(av, (30, 42))
    avatar.save(sddm / "avatar.png")

    # Plymouth
    ply = IN / "plymouth/themes/wolf"
    ply.mkdir(parents=True, exist_ok=True)
    ply_bg = wallpaper(False, False).filter(ImageFilter.GaussianBlur(2))
    ply_bg.save(ply / "bg.png")
    render_wolf(512).save(ply / "logo.png")
    wordmark_image().save(ply / "wordmark.png")
    centered_rings_frames(ply, frames=36, size=720)

    # GRUB
    grub = IN / "grub/themes/wolf"
    grub.mkdir(parents=True, exist_ok=True)
    wallpaper(False, False).save(grub / "bg.png")
    render_wolf(384).save(grub / "logo.png")

    # Calamares
    cal = IN / "wolf/calamares/branding/wolf"
    cal.mkdir(parents=True, exist_ok=True)
    render_wolf(420).save(cal / "logo.png")
    cal_bg = wallpaper(False, False)
    cal_bg.resize((900, 560), Image.LANCZOS).save(cal / "welcome.png")
    slide = cal_bg.resize((1120, 630), Image.LANCZOS)
    for n, (cx, cy) in ((1, (0.70, 0.38)), (2, (0.30, 0.55))):
        s = slide.copy()
        s.save(cal / f"slide{n}.png")

    # Firefox home logo
    fh = IN / "wolf/firefox-home"
    if fh.is_dir():
        (fh / "logo.svg").write_text(WHITE_SVG.read_text(encoding="utf-8").replace("WOLF", "WOLF"), encoding="utf-8")


def wordmark_image(w=960, h=220):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f_word = font(104, "Regular")
    f_sub = font(15, "Regular")
    tw = tracked_width(d, "WOLF", f_word, 24)
    draw_tracked(d, ((w - tw) / 2, 18), "WOLF", f_word, WHITE, 24)
    line_w = 84
    d.rectangle(((w - line_w) / 2, 150, (w + line_w) / 2, 152), fill=SILVER)
    sub = "PRIVATE BY DESIGN   ·   1.0.1"
    sw = tracked_width(d, sub, f_sub, 6)
    draw_tracked(d, ((w - sw) / 2, 168), sub, f_sub, STEEL, 6)
    return img


def write_branding_sources():
    dst = IN / "wolf/branding"
    dst.mkdir(parents=True, exist_ok=True)
    (dst / "wolf-mark-white.svg").write_text(WHITE_SVG.read_text(encoding="utf-8"), encoding="utf-8")
    (dst / "wolf-mark-black.svg").write_text(BLACK_SVG.read_text(encoding="utf-8"), encoding="utf-8")
    palette = """WOLF palette
ink      #08090A
matte    #0E0F11
panel    #141518
white    #F4F6F8
silver   #B9C2CC
steel    #79828C
amber    #E3A64B
danger   #E06C75
"""
    (dst / "palette.txt").write_text(palette, encoding="utf-8")


def main():
    write_branding_sources()
    write_icons()
    write_splash_assets()
    # wallpaper QML base image
    qml = IN / "plasma/wallpapers/org.wolf.roaring/contents/ui/images"
    qml.mkdir(parents=True, exist_ok=True)
    wallpaper(False, False).save(qml / "backdrop.png")
    render_wolf(760).save(qml / "wolf.png")
    print("WOLF assets generated.")


if __name__ == "__main__":
    main()
