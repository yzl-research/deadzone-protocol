#!/usr/bin/env python3
"""Build compact <=1280px, <2MB JPG contact sheet from qa_output/*.png."""
import os, glob, math
from PIL import Image, ImageDraw, ImageFont

QA_DIR = "qa_output"
OUT_PATH = os.path.join(QA_DIR, "qa_contact_sheet.jpg")

def load_font(sz):
    for p in [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def main():
    os.makedirs(QA_DIR, exist_ok=True)
    pngs = sorted(glob.glob(os.path.join(QA_DIR, "*.png")))
    if not pngs:
        print("NO_SCREENSHOTS_FOUND")
        return 1

    cols = 3
    W = 1280
    PAD = 18
    GAP = 14
    cell_w = (W - PAD * 2 - GAP * (cols - 1)) // cols
    cell_h = int(cell_w * 1.15) + 28
    rows = math.ceil(len(pngs) / cols)
    H = 66 + rows * (cell_h + GAP) + 16

    canvas = Image.new("RGB", (W, H), (18, 16, 15))
    draw = ImageDraw.Draw(canvas)
    f_t = load_font(20)
    f_l = load_font(12)

    draw.rectangle([0, 0, W, 52], fill=(28, 23, 20))
    draw.rectangle([0, 50, W, 52], fill=(166, 98, 52))
    draw.text((PAD, 14), f"DEADZONE PROTOCOL · Auto QA Contact Sheet ({len(pngs)} screens)", fill=(242, 224, 194), font=f_t)

    for idx, path in enumerate(pngs):
        r, c = idx // cols, idx % cols
        x0 = PAD + c * (cell_w + GAP)
        y0 = 66 + r * (cell_h + GAP)
        img_h = cell_h - 28
        draw.rectangle([x0, y0, x0 + cell_w - 1, y0 + img_h - 1], fill=(26, 22, 20), outline=(82, 73, 64), width=1)
        im = Image.open(path).convert("RGB")
        orig_sz = f"{im.width}x{im.height}"
        im.thumbnail((cell_w - 6, img_h - 6), Image.Resampling.LANCZOS)
        canvas.paste(im, (x0 + (cell_w - im.width) // 2, y0 + (img_h - im.height) // 2))
        lbl = f"{os.path.basename(path)}  ({orig_sz})"
        draw.text((x0 + 2, y0 + img_h + 6), lbl, fill=(216, 204, 188), font=f_l)

    q = 86
    canvas.save(OUT_PATH, "JPEG", quality=q, optimize=True)
    while os.path.getsize(OUT_PATH) > 1950 * 1024 and q > 50:
        q -= 6
        canvas.save(OUT_PATH, "JPEG", quality=q, optimize=True)

    print(f"SAVED {OUT_PATH}: {canvas.width}x{canvas.height}, {os.path.getsize(OUT_PATH)/1024:.1f} KB (q={q})")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
