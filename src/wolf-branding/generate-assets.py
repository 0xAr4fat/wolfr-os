#!/usr/bin/env python3
"""Generate every WOLF visual asset from the WOLF master mark.

logo/wolf-os.svg carries the black mark, logo/wolf-os-white.svg the white one.
Both use the same solid wolf geometry on a 1024 x 768 artboard.

Run from the repository root:  python3 src/wolf-branding/generate-assets.py
Requires: cairosvg, Pillow, potrace (python bindings).
"""
import io
import json
import math
import re
from pathlib import Path

import cairosvg
import numpy as np
import potrace
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
CHROOT = ROOT / "build/config/includes.chroot"
IN = CHROOT / "usr/share"
ICO = IN / "icons"
BOOT = ROOT / "build/config/bootloaders"

BLACK_SVG = ROOT / "logo/wolf-os.svg"
WHITE_SVG = ROOT / "logo/wolf-os-white.svg"

BLACK = (0, 0, 0)
WHITE = (255, 255, 255)
VERSION = "1.0.1"

ART_W, ART_H = 1024.0, 768.0
MARK_ASPECT = ART_W / ART_H


def svg_mark_geometry():
    text = BLACK_SVG.read_text(encoding="utf-8")
    paths = re.findall(r"<path\b[^>]*>", text, re.S)
    if not paths:
        raise SystemExit("no <path> in %s" % BLACK_SVG)
    d = " ".join(re.search(r'd="(.*?)"', p, re.S).group(1) for p in paths)
    rule = re.search(r'fill-rule="(\w+)"', paths[0])
    return d, (rule.group(1) if rule else "nonzero")


ART_D, ART_RULE = svg_mark_geometry()


def mark_svg(fill, width, height=None, extra=""):
    if not isinstance(fill, str):
        fill = hexcolor(fill)
    height = height or int(round(width / MARK_ASPECT))
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" '
        'viewBox="0 0 %d %d" preserveAspectRatio="xMidYMid meet">%s'
        '<path fill="%s" fill-rule="%s" stroke="none" d="%s"/></svg>'
        % (width, height, ART_W, ART_H, extra, fill, ART_RULE, ART_D)
    )


def render_mark(width, fill=BLACK):
    png = cairosvg.svg2png(bytestring=mark_svg(fill, width).encode(), output_width=width)
    im = Image.open(io.BytesIO(png)).convert("RGBA")
    box = im.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    return im.crop(box or (0, 0, im.width, im.height))


def mark_group(x, y, w, h, fill="#000000", opacity=1.0):
    return (
        '<g transform="translate(%.3f,%.3f) scale(%.6f,%.6f)" opacity="%s">'
        '<path fill="%s" fill-rule="%s" d="%s"/></g>'
        % (x, y, w / ART_W, h / ART_H, opacity, fill, ART_RULE, ART_D)
    )


def hexcolor(rgb):
    return "#%02X%02X%02X" % tuple(rgb[:3])


def font(size, style="Regular"):
    for cand in (
        "/usr/share/fonts/noto/NotoSans-%s.ttf" % style,
        "/usr/share/fonts/truetype/noto/NotoSans-%s.ttf" % style,
        "/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if style == "Bold" else ""),
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/dejavu/DejaVuSans.ttf",
    ):
        if Path(cand).exists():
            try:
                return ImageFont.truetype(cand, size)
            except Exception:
                pass
    return ImageFont.load_default()


def draw_tracked(draw, xy, text, fnt, fill, tracking):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + tracking
    return x


def tracked_width(draw, text, fnt, tracking):
    return sum(draw.textlength(ch, font=fnt) for ch in text) + tracking * (len(text) - 1)


def paste_alpha(base, overlay, xy, alpha=1.0):
    if alpha >= 1.0:
        base.alpha_composite(overlay, xy)
        return
    faded = overlay.copy()
    faded.putalpha(faded.getchannel("A").point(lambda v: int(v * alpha)))
    base.alpha_composite(faded, xy)


def paper(size, colour):
    """Flat paint field; branding is always drawn once, on its own layer."""
    return Image.new("RGBA", size, colour + (255,)).convert("RGB")


def hero(height, fill):
    art = render_mark(int(height * MARK_ASPECT), fill)
    return art.resize((max(1, int(art.width * height / art.height)), height), Image.LANCZOS)



# ---------------------------------------------------------------- wallpapers
def wallpaper(dark=True, with_text=True, size=(1920, 1080)):
    """One flat paint field with the master mark as the hero image.

    dark=True  -> black paint, white mark
    dark=False -> white paint, black mark
    """
    w, h = size
    paint = BLACK if dark else WHITE
    mark_rgb = WHITE if dark else BLACK
    text_col = WHITE if dark else BLACK
    ghost_alpha = 0.06 if dark else 0.08

    img = Image.new("RGBA", (w, h), paint + (255,))
    if not with_text:
        big = hero(int(h * 0.78), mark_rgb)
        paste_alpha(img, big, (int(w / 2 - big.width / 2), int(h / 2 - big.height / 2)), 0.97)
        return img.convert("RGB")

    ghost = hero(int(h * 1.45), mark_rgb)
    paste_alpha(img, ghost, (max(0, w - int(ghost.width * 0.55)), int(h / 2 - ghost.height / 2)), ghost_alpha)

    big = hero(int(h * 0.62), mark_rgb)
    paste_alpha(img, big, (int(w * 0.085), int(h / 2 - big.height / 2)), 0.98)

    d = ImageDraw.Draw(img)
    x = int(w * 0.085)
    y = int(h * 0.5 + big.height / 2 + h * 0.055)
    f_word = font(int(h * 0.068), "Regular")
    f_ver = font(int(h * 0.012), "Regular")
    draw_tracked(d, (x, y), "WOLF", f_word, text_col, int(h * 0.009))
    lw = int(w * 0.085)
    ly = y + int(h * 0.082)
    d.rectangle((x, ly, x + lw, ly + 2), fill=text_col)
    draw_tracked(d, (x, ly + int(h * 0.020)), "VERSION " + VERSION, f_ver, text_col, int(h * 0.004))
    return img.convert("RGB")


def word_only(width, height, colour=WHITE):
    """The WOLF wordmark alone: the animated wallpaper stacks its own rule."""
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f_word = font(int(height * 0.62), "Regular")
    tw = tracked_width(d, "WOLF", f_word, int(height * 0.14))
    draw_tracked(d, ((width - tw) / 2, 0), "WOLF", f_word, colour, int(height * 0.14))
    return img


def backdrop_image(size=(1920, 1080)):
    """Black paint with a soft centre lift. No mark: the mark is drawn live."""
    w, h = size
    img = Image.new("RGB", (w, h), BLACK)
    px = img.load()
    cx, cy = w / 2.0, h * 0.48
    far = math.hypot(w / 2.0, h / 2.0)
    for y in range(h):
        for x in range(w):
            t = min(1.0, math.hypot(x - cx, y - cy) / far)
            v = int(round(9 * (1.0 - t) ** 2.4))
            px[x, y] = (v, v, v + 1)
    return img


def sheen_image(w=1200, h=1000):
    """A soft white band the animated wallpaper slides across the screen."""
    column = Image.new("L", (w, 1))
    for x in range(w):
        t = x / float(w - 1)
        column.putpixel((x, 0), int(round(255 * math.exp(-((t - 0.5) ** 2) / (2 * 0.16 ** 2)))))
    alpha = column.resize((w, h), Image.BILINEAR)
    img = Image.new("RGBA", (w, h), WHITE + (255,))
    img.putalpha(alpha)
    return img


def write_roaring_ui():
    """Frames the Plasma wallpaper animates over: mark, wordmark, sheen."""
    qml = IN / "plasma/wallpapers/org.wolf.roaring/contents/ui/images"
    qml.mkdir(parents=True, exist_ok=True)
    for stale in list(qml.glob("*.png")) + list(qml.glob("wolf-path.json")):
        stale.unlink()
    render_mark(1300, WHITE).save(qml / "mark.png")
    word_only(900, 220, WHITE).save(qml / "wordmark.png")
    backdrop_image().save(qml / "backdrop.png")
    sheen_image().save(qml / "sheen.png")


def paint_canvas(size, paint, mark_rgb, scale=0.82):
    w, h = size
    img = Image.new("RGBA", (w, h), paint + (255,))
    art = hero(int(h * scale), mark_rgb)
    paste_alpha(img, art, (int(w / 2 - art.width / 2), int(h / 2 - art.height / 2)), 1.0)
    return img.convert("RGB")


# ------------------------------------------------------------- vector paths
def flatten_curves(curves):
    """Flatten potrace curves into closed polylines of (x, y) tuples."""
    polys = []
    for curve in curves:
        pts = [(curve.start_point.x, curve.start_point.y)]
        p = curve.start_point
        for seg in curve:
            if seg.is_corner:
                pts.append((seg.c.x, seg.c.y))
                pts.append((seg.end_point.x, seg.end_point.y))
            else:
                c1, c2, e = seg.c1, seg.c2, seg.end_point
                for i in range(1, 9):
                    t = i / 8.0
                    mt = 1 - t
                    pts.append((
                        mt ** 3 * p.x + 3 * mt * mt * t * c1.x + 3 * mt * t * t * c2.x + t ** 3 * e.x,
                        mt ** 3 * p.y + 3 * mt * mt * t * c1.y + 3 * mt * t * t * c2.y + t ** 3 * e.y,
                    ))
            p = seg.end_point
        if len(pts) > 2:
            polys.append(pts)
    return polys


def drop_frame(polys, w, h):
    """potrace always emits a border contour; the mark never touches the edge."""
    keep = []
    for poly in polys:
        xs = [pt[0] for pt in poly]
        ys = [pt[1] for pt in poly]
        if min(xs) <= 1 and min(ys) <= 1 and max(xs) >= w - 1 and max(ys) >= h - 1:
            continue
        keep.append(poly)
    return keep


def mark_contours(resolution=1024):
    """Outline of the master mark, normalised to the 1024 x 768 artboard.

    The mark is drawn onto a full artboard first, so the extracted polygons
    use the same coordinates as logo/wolf-os.svg.
    """
    art = render_mark(resolution, BLACK)
    w, h = resolution, int(round(resolution / MARK_ASPECT))
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    canvas.alpha_composite(art, ((w - art.width) // 2, (h - art.height) // 2))
    mask = np.array(canvas)[:, :, 3] > 128
    curves = potrace.Bitmap(mask).trace(turdsize=8, alphamax=1.0, opttolerance=0.5)
    scale = ART_W / resolution
    return [[[round(x * scale, 2), round(y * scale, 2)] for x, y in poly]
            for poly in drop_frame(flatten_curves(curves), w, h)]


def path_to_contours(d, resolution=1024):
    """Contours of an arbitrary path (the outer ring) via a render + trace."""
    w, h = resolution, resolution
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">'
           '<path fill="#000000" fill-rule="evenodd" d="%s"/></svg>' % (w, h, w, h, d))
    png = cairosvg.svg2png(bytestring=svg.encode(), output_width=w, output_height=h)
    mask = np.array(Image.open(io.BytesIO(png)).convert("RGBA"))[:, :, 3] > 128
    curves = potrace.Bitmap(mask).trace(turdsize=8, alphamax=1.0, opttolerance=0.5)
    scale = float(resolution) / w
    return [[[round(x * scale, 2), round(y * scale, 2)] for x, y in poly]
            for poly in drop_frame(flatten_curves(curves), w, h)]


def circle_path(cx, cy, r, segments=180):
    pts = []
    for i in range(segments):
        a = 2 * math.pi * i / segments
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return "M" + "L".join("%.1f %.1f" % (x, y) for x, y in pts) + "Z"


def polyline_length(points, closed=True):
    total = 0.0
    for i in range(1, len(points)):
        total += math.dist(points[i - 1], points[i])
    if closed and len(points) > 1:
        total += math.dist(points[-1], points[0])
    return total


def draw_progress_mask(contours, w, h, progress, stroke, width_units, closed=True):
    """Outline stroked up to a fraction of its total length."""
    ss = 2
    im = Image.new("RGBA", (w * ss, h * ss), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lengths = [polyline_length(c) for c in contours]
    total = sum(lengths) or 1.0
    budget = total * max(0.0, min(1.0, progress))
    sx, sy = (w * ss) / ART_W, (h * ss) / ART_H
    for poly, seg_len in zip(contours, lengths):
        if budget <= 0:
            break
        pts = [(x * sx, y * sy) for x, y in poly]
        if closed:
            pts.append(pts[0])
        take = min(1.0, budget / seg_len) if seg_len else 1.0
        budget -= seg_len
        upto = max(2, int(len(pts) * take))
        d.line(pts[:upto], fill=stroke, width=int(width_units * ss), joint="curve")
    return im.resize((w, h), Image.LANCZOS)


def mask_contours(mask, w, h):
    """Contours of an alpha/ink mask expressed in the 1024 x 768 artboard."""
    curves = potrace.Bitmap(mask).trace(turdsize=8, alphamax=1.0, opttolerance=0.5)
    sx, sy = ART_W / w, ART_H / h
    return [[[x * sx, y * sy] for x, y in poly] for poly in drop_frame(flatten_curves(curves), w, h)]


def offset_polygon(poly, dx, dy):
    return [[round(x + dx, 2), round(y + dy, 2)] for x, y in poly]


def dilate_outline(contours, steps, spread):
    """Copy the contour outwards in `steps` rings so the line thickens."""
    wide = []
    for i in range(steps):
        if steps == 1:
            dx = dy = 0.0
        else:
            a = 2 * math.pi * i / steps
            dx = spread * math.cos(a)
            dy = spread * math.sin(a)
        wide.extend(offset_polygon(poly, dx, dy) for poly in contours)
    return wide


def write_boot_frames(outdir, contours, frames=48, size=720, fill=BLACK):
    """Draw the outline stroke by stroke, close it, then flood it with paint."""
    outdir.mkdir(parents=True, exist_ok=True)
    for old in outdir.glob("draw-*.png"):
        old.unlink()
    w, h = size, int(round(size / MARK_ASPECT))
    stroke_w = max(3, int(size * 0.007))
    art = render_mark(size, fill)
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    canvas.alpha_composite(art, ((w - art.width) // 2, (h - art.height) // 2))
    solid = np.array(canvas)[:, :, 3] > 128
    body = Image.new("RGBA", (w, h), fill + (0,))
    body.putalpha(Image.fromarray((solid * 255).astype(np.uint8)))

    draw_end = 0.62   # the outline is drawn stroke by stroke
    # 0.62 -> 0.88 the line thickens until it has closed over the artwork
    # 0.88 -> 1.00 the mark is painted solid
    for i in range(frames):
        t = (i + 1) / float(frames)
        frame = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        if t <= draw_end:
            outline = draw_progress_mask(contours, w, h, t / draw_end, fill + (255,), stroke_w)
        else:
            grow = min(1.0, (t - draw_end) / 0.26)
            steps = 1 + int(round(grow * 11))
            wide = dilate_outline(contours, steps, spread=stroke_w * 0.9)
            outline = draw_progress_mask(wide, w, h, 1.0, fill + (255,), stroke_w)
        frame.alpha_composite(outline)
        if t > draw_end:
            paint = min(1.0, (t - draw_end) / 0.13 + 1e-6)
            faded = body.copy()
            faded.putalpha(faded.getchannel("A").point(lambda v: int(v * paint)))
            frame.alpha_composite(faded)
        frame.save(outdir / ("draw-%02d.png" % i))
    return w, h


def write_contour_json(path, contours):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps({"width": ART_W, "height": ART_H, "contours": contours},
                               separators=(",", ":")), encoding="utf-8")


def ring_polygon(size=720, radius=0.40, segments=180):
    """Rotating ring outline used by the splash, lock screen and boot."""
    s = size * 2
    cx = cy = s / 2
    r = s * radius
    pts = []
    for i in range(segments):
        a = 2 * math.pi * i / segments
        pts.append([round(cx + r * math.cos(a), 2), round(cy + r * math.sin(a), 2)])
    return pts


def ring_paths(outdir, size=720):
    """Ring of the mark's own outline, exported as a path for QML outlines."""
    outdir.mkdir(parents=True, exist_ok=True)
    outlines = path_to_contours(circle_path(size / 2, size / 2, size * 0.40), resolution=size)
    path = "".join("M" + "L".join("%.1f %.1f" % (x, y) for x, y in (poly + [poly[0]])) + "Z"
                   for poly in outlines)
    (outdir / "ring-path.json").write_text(json.dumps({"width": size, "height": size, "path": path}),
                                           encoding="utf-8")
    halo = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    r0 = size * 0.40
    c0 = size / 2
    hd.ellipse((c0 - r0, c0 - r0, c0 + r0, c0 + r0), outline=(0, 0, 0, 42), width=max(2, size // 200))
    for t in range(0, 360, 30):
        a = math.radians(t)
        hd.line((c0 + (r0 - 12) * math.cos(a), c0 + (r0 - 12) * math.sin(a),
                 c0 + (r0 + 12) * math.cos(a), c0 + (r0 + 12) * math.sin(a)),
                fill=(0, 0, 0, 34), width=max(1, size // 360))
    head = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(head).arc((c0 - r0, c0 - r0, c0 + r0, c0 + r0), start=20, end=110,
                             fill=(0, 0, 0, 220), width=max(3, size // 100))
    halo.alpha_composite(head.filter(ImageFilter.GaussianBlur(size / 120)))
    halo.alpha_composite(head)
    halo.save(outdir / "ring.png")
    for old in outdir.glob("ring-[0-9][0-9].png"):
        old.unlink()
    ss = 2
    for i in range(36):
        im = Image.new("RGBA", (size * ss, size * ss), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        r = size * ss * 0.40
        c = size * ss / 2
        d.ellipse((c - r, c - r, c + r, c + r), outline=(0, 0, 0, 60), width=5)
        for t in range(0, 360, 30):
            a = math.radians(t)
            d.line((c + (r - 12) * math.cos(a), c + (r - 12) * math.sin(a),
                    c + (r + 12) * math.cos(a), c + (r + 12) * math.sin(a)),
                   fill=(0, 0, 0, 45), width=3)
        head = Image.new("RGBA", im.size, (0, 0, 0, 0))
        hd = ImageDraw.Draw(head)
        start = i * 10
        hd.arc((c - r, c - r, c + r, c + r), start=start, end=start + 78, fill=(0, 0, 0, 235), width=10)
        im.alpha_composite(head.filter(ImageFilter.GaussianBlur(8)))
        im.alpha_composite(head)
        im.resize((size, size), Image.LANCZOS).save(outdir / ("ring-%02d.png" % i))
    return path

# ------------------------------------------------------------------- assets
def write_wallpapers():
    for name, dark in (("wolf-dark", True), ("wolf-light", False)):
        base = IN / "wallpapers" / name
        (base / "contents/images").mkdir(parents=True, exist_ok=True)
        wp = wallpaper(dark=dark, with_text=True)
        wp.save(base / "contents/images/1920x1080.png")
        wp.resize((640, 360), Image.LANCZOS).save(base / "contents/screenshot.png")
        wp.save(IN / "backgrounds" / (name + ".png"))
    return wallpaper(dark=True, with_text=True), wallpaper(dark=False, with_text=True)


def write_look_and_feel(dark_wp, light_wp):
    lf = IN / "plasma/look-and-feel/org.wolf.desktop/contents"
    (lf / "splash/images").mkdir(parents=True, exist_ok=True)
    (lf / "previews").mkdir(parents=True, exist_ok=True)
    paper((1920, 1080), WHITE).save(lf / "splash/images/background.jpg", quality=94)
    dark_wp.resize((1080, 608), Image.LANCZOS).save(lf / "previews/preview.png")
    light_wp.resize((1080, 608), Image.LANCZOS).save(lf / "previews/preview-light.png")
    render_mark(560, BLACK).save(lf / "splash/images/logo.png")
    # The splash draws its mark straight from these bitmaps: a Canvas sweep is
    # the only thing that ever left the boot splash blank.
    render_mark(460, BLACK).save(lf / "splash/images/mark.png")
    word_only(420, 110, BLACK).save(lf / "splash/images/wordmark.png")
    for stale in list((lf / "splash/images").glob("ring-*.png")) + list((lf / "splash/images").glob("*.json")):
        stale.unlink()


def write_sddm():
    sddm = IN / "sddm/themes/wolf"
    sddm.mkdir(parents=True, exist_ok=True)
    paper((1920, 1080), BLACK).save(sddm / "background.jpg", quality=94)
    render_mark(720, WHITE).save(sddm / "logo-mark.png")
    # A neutral account silhouette. The wolf mark appears once per screen, in
    # the brand block, so the user chip must not repeat it.
    avatar = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(avatar)
    d.ellipse((4, 4, 252, 252), fill=(0, 0, 0, 255), outline=(255, 255, 255, 64), width=3)
    body = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    bd.ellipse((92, 58, 164, 130), fill=(255, 255, 255, 235))
    bd.ellipse((60, 146, 196, 282), fill=(255, 255, 255, 235))
    mask = Image.new("L", (256, 256), 0)
    ImageDraw.Draw(mask).ellipse((14, 14, 242, 242), fill=255)
    body.putalpha(Image.composite(body.getchannel("A"), Image.new("L", (256, 256), 0), mask))
    avatar.alpha_composite(body)
    avatar.save(sddm / "avatar.png")
    for stale in sddm.glob("ring-*.png"):
        stale.unlink()


def wordmark_image(w=960, h=180, colour=BLACK):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f_word = font(104, "Regular")
    tw = tracked_width(d, "WOLF", f_word, 24)
    draw_tracked(d, ((w - tw) / 2, 12), "WOLF", f_word, colour, 24)
    d.rectangle(((w - 84) / 2, 148, (w + 84) / 2, 150), fill=colour)
    return img


def write_plymouth(contours):
    # The splash is one static mark: no frame sequences, no per-boot scaling
    # of dozens of bitmaps. That keeps the first visible frame instant and the
    # logo sharp at every resolution.
    ply = IN / "plymouth/themes/wolf"
    ply.mkdir(parents=True, exist_ok=True)
    for stale in list(ply.glob("draw-*.png")) + list(ply.glob("ring-*.png")):
        stale.unlink()
    paper((1920, 1080), WHITE).save(ply / "bg.png")
    render_mark(512, BLACK).save(ply / "mark.png")
    render_mark(512, BLACK).save(ply / "logo.png")
    wordmark_image(colour=BLACK).save(ply / "wordmark.png")


def write_grub():
    grub = IN / "grub/themes/wolf"
    grub.mkdir(parents=True, exist_ok=True)
    paper((1920, 1080), WHITE).save(grub / "bg.png")
    render_mark(512, BLACK).save(grub / "logo.png")
    render_mark(512, BLACK).save(BOOT / "grub-pc/logo.png")
    paper((640, 480), WHITE).save(BOOT / "grub-pc/splash.png")
    paper((640, 480), WHITE).save(BOOT / "syslinux_common/splash.png")


def write_calamares():
    cal = IN / "wolf/calamares/branding/wolf"
    cal.mkdir(parents=True, exist_ok=True)
    render_mark(420, BLACK).save(cal / "logo.png")
    paint_canvas((1920, 1080), WHITE, BLACK, 0.72).resize((900, 506), Image.LANCZOS).save(cal / "welcome.png")
    for n in (1, 2):
        paint_canvas((1920, 1080), WHITE, BLACK, 0.66).resize((1120, 630), Image.LANCZOS).save(cal / ("slide%d.png" % n))


# --------------------------------------------------------------------- icons
def icon_svg(body, size=512):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" '
            'width="%d" height="%d">' % (size, size)) + body + "</svg>"


def app_icon_svg(inner):
    body = ('<rect x="0" y="0" width="512" height="512" rx="112" fill="#000000"/>'
            '<rect x="10" y="10" width="492" height="492" rx="102" fill="none" stroke="#FFFFFF" stroke-opacity="0.10" stroke-width="2"/>'
            + inner)
    return icon_svg(body)


def folder_icon_svg(open_folder=False):
    if open_folder:
        shape = ('<path d="M56 176 v-38 a30 30 0 0 1 30 -30 h138 l46 48 h176 a26 26 0 0 1 26 26 v34 H56 z" fill="#1A1A1A"/>'
                 '<path d="M84 216 h404 l-42 196 a30 30 0 0 1 -30 24 H64 a30 30 0 0 1 -30 -30 V236 a20 20 0 0 1 20 -20 z" fill="#000000"/>')
    else:
        shape = ('<path d="M56 168 a30 30 0 0 1 30 -30 h138 l46 48 h186 a30 30 0 0 1 30 30 v236 a30 30 0 0 1 -30 30 H86 a30 30 0 0 1 -30 -30 z" fill="#000000"/>'
                 '<path d="M56 216 h400" stroke="#FFFFFF" stroke-opacity="0.10" stroke-width="2"/>')
    return icon_svg(shape + mark_group(136, 214, 240, 180, "#FFFFFF", 0.96))


def terminal_icon_svg():
    body = ('<rect x="40" y="66" width="432" height="380" rx="34" fill="#000000" stroke="#3B424B" stroke-width="3"/>'
            '<path d="M40 100 a34 34 0 0 1 34 -34 h364 a34 34 0 0 1 34 34 v30 H40 z" fill="#121212"/>'
            '<circle cx="84" cy="98" r="7" fill="#E06C75"/><circle cx="110" cy="98" r="7" fill="#E3A64B"/><circle cx="136" cy="98" r="7" fill="#8FA6A0"/>'
            '<rect x="76" y="322" width="86" height="7" rx="3.5" fill="#FFFFFF"/>'
            '<rect x="76" y="342" width="140" height="7" rx="3.5" fill="#7B858F"/>'
            + mark_group(240, 176, 200, 150, "#FFFFFF", 0.98))
    return icon_svg(body)


def settings_icon_svg():
    teeth = []
    for i in range(12):
        teeth.append('<rect x="244" y="42" width="24" height="44" rx="8" fill="#3A424B" transform="rotate(%d 256 256)"/>' % (i * 30))
    body = ("".join(teeth)
            + '<circle cx="256" cy="256" r="142" fill="#0A0A0A"/>'
            + '<circle cx="256" cy="256" r="112" fill="#000000"/>'
            + mark_group(136, 196, 240, 180, "#FFFFFF", 0.98))
    return icon_svg(body)


def menu_icon_svg():
    """The black mark on a white disc: application menu, start button."""
    return icon_svg('<circle cx="256" cy="256" r="236" fill="#FFFFFF"/>'
                    + mark_group(101, 186, 310, 232, "#000000", 1.0))


def write_icons():
    hicolor = ICO / "hicolor"
    tile = app_icon_svg(mark_group(64, 104, 384, 288, "#FFFFFF"))
    bare = icon_svg(mark_group(0, 0, 512, 384, "#FFFFFF"))
    for s in (16, 24, 32, 48, 64, 128, 256, 512):
        d = hicolor / str(s) / "apps"
        d.mkdir(parents=True, exist_ok=True)
        for name, svg in (("wolf-os.png", tile), ("wolf-os-white.png", bare)):
            png = cairosvg.svg2png(bytestring=svg.encode(), output_width=s, output_height=s)
            Image.open(io.BytesIO(png)).convert("RGBA").save(d / name)

    theme = ICO / "Wolf"
    apps = theme / "scalable" / "apps"
    places = theme / "scalable" / "places"
    apps.mkdir(parents=True, exist_ok=True)
    places.mkdir(parents=True, exist_ok=True)
    (theme / "index.theme").write_text(
        "[Icon Theme]\nName=Wolf\nComment=Monochrome WOLF icon theme\n"
        "Inherits=breeze-dark\nDirectories=scalable/apps,scalable/places\n\n"
        "[scalable/apps]\nSize=512\nType=Scalable\nMinSize=16\nMaxSize=512\nContext=Applications\n\n"
        "[scalable/places]\nSize=512\nType=Scalable\nMinSize=16\nMaxSize=512\nContext=Places\n",
        encoding="utf-8")

    icons = {
        "wolf-os.svg": menu_icon_svg(),
        "start-here-kde.svg": menu_icon_svg(),
        "start-here.svg": menu_icon_svg(),
        "distributor-logo-wolf.svg": menu_icon_svg(),
        "system-file-manager.svg": folder_icon_svg(),
        "org.kde.dolphin.svg": folder_icon_svg(),
        "wolf-files.svg": folder_icon_svg(),
        "utilities-terminal.svg": terminal_icon_svg(),
        "org.kde.konsole.svg": terminal_icon_svg(),
        "wolf-terminal.svg": terminal_icon_svg(),
        "preferences-system.svg": settings_icon_svg(),
        "org.kde.systemsettings.svg": settings_icon_svg(),
        "wolf-settings.svg": settings_icon_svg(),
        "applications-system.svg": settings_icon_svg(),
    }
    for name, svg in icons.items():
        (apps / name).write_text(svg, encoding="utf-8")
    for name in ("folder.svg", "folder-open.svg", "user-home.svg", "inode-directory.svg"):
        (places / name).write_text(folder_icon_svg(open_folder=(name == "folder-open.svg")), encoding="utf-8")

    # Menu and panel art. The top bar's menu button is the WOLF tile that
    # every other surface installs as its icon theme, so the menu, the task bar
    # and the launcher all show exactly one WOLF mark.
    (apps / "wolf-menu.svg").write_text(menu_icon_svg(), encoding="utf-8")
    (apps / "wolf-mark.svg").write_text(icon_svg(mark_group(0, 0, 512, 384, "#FFFFFF")), encoding="utf-8")





def write_user_face():
    """The account avatar the greeter, Kickoff and every user list pick up.

    Breeze reads ~/.face (and ~/.face.icon) from the home directory, and
    AccountsService reads /var/lib/AccountsService/icons/<user>; both are
    written for the live user and shipped in /etc/skel for new accounts.
    The face is the WOLF mark cut from logo/wolf-os.svg on black paint."""
    face = render_mark(480, WHITE)
    side = 512
    img = Image.new("RGBA", (side, side), BLACK + (255,))
    img.alpha_composite(face, ((side - face.width) // 2, (side - face.height) // 2))
    rgb = img.convert("RGB")

    for rel in ("etc/skel", "home/wolf"):
        home = CHROOT / rel
        home.mkdir(parents=True, exist_ok=True)
        rgb.save(home / ".face", "PNG")
        rgb.save(home / ".face.icon", "PNG")
    icons = CHROOT / "var/lib/AccountsService/icons"
    icons.mkdir(parents=True, exist_ok=True)
    rgb.save(icons / "wolf", "PNG")
    # gemini: the greeter's account list loads this straight from the theme
    rgb.save(ICO / "Wolf/avatar.png", "PNG")


def write_fastfetch():
    """Block art of the same wolf: white ink on the black terminal."""
    dst = IN / "wolf/fastfetch/wolf.txt"
    dst.parent.mkdir(parents=True, exist_ok=True)
    cols = 30
    rows = max(8, int(round(cols / MARK_ASPECT * 0.50)))
    art = render_mark(cols * 8, WHITE)
    alpha = art.getchannel("A").resize((cols, rows), Image.LANCZOS)
    ramp = " .:-=+*#%@"
    lines = []
    for y in range(rows):
        row = []
        for x in range(cols):
            v = alpha.getpixel((x, y)) / 255.0
            row.append(ramp[min(len(ramp) - 1, int(v * (len(ramp) - 1) + 0.5))])
        lines.append("".join(row).rstrip())
    while lines and not lines[0]:
        lines.pop(0)
    while lines and not lines[-1]:
        lines.pop()
    dst.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return lines


def write_branding_sources():
    dst = IN / "wolf/branding"
    dst.mkdir(parents=True, exist_ok=True)
    (dst / "wolf-mark-white.svg").write_text(WHITE_SVG.read_text(encoding="utf-8"), encoding="utf-8")
    (dst / "wolf-mark-black.svg").write_text(BLACK_SVG.read_text(encoding="utf-8"), encoding="utf-8")
    (dst / "palette.txt").write_text("WOLF palette\nblack #000000\nwhite #FFFFFF\n", encoding="utf-8")


def main():
    dark_wp, light_wp = write_wallpapers()
    write_look_and_feel(dark_wp, light_wp)
    write_sddm()
    contours = mark_contours()
    write_plymouth(contours)
    write_grub()
    write_calamares()
    write_icons()
    write_fastfetch()
    write_branding_sources()

    write_roaring_ui()
    write_user_face()

    splash = IN / "plasma/look-and-feel/org.wolf.desktop/contents/splash"
    write_contour_json(splash / "wolf-path.json", contours)

    fh = IN / "wolf/firefox-home"
    if fh.is_dir():
        (fh / "logo.svg").write_text(BLACK_SVG.read_text(encoding="utf-8"), encoding="utf-8")

    print("WOLF assets generated from", BLACK_SVG.name, "-", len(contours), "contours")


if __name__ == "__main__":
    main()

