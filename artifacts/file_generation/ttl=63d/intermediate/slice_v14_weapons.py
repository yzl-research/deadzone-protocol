import os
from collections import deque
from PIL import Image, ImageFilter, ImageEnhance

SRC_GUNS = "/working_dir/c_39a85739b5377aef/user_uploaded_files/ttl=63d/user_uploaded/watermarked_img_12446038110820013925.jpg"
SRC_MELEE = "/working_dir/c_39a85739b5377aef/user_uploaded_files/ttl=63d/user_uploaded/watermarked_img_3393269665544978283.jpg"
OUT_DIR = "/working_dir/c_39a85739b5377aef/work/deadzone_protocol/assets/sprites/weapons"
os.makedirs(OUT_DIR, exist_ok=True)


def flood_fill_remove_bg(cell_img: Image.Image, white_thresh: int = 234) -> Image.Image:
    """Remove pure/near-white background ONLY via 4-edge BFS flood-fill, preserving internal white highlights."""
    rgba = cell_img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    visited = bytearray(w * h)
    q = deque()

    def is_bg(r, g, b):
        return r >= white_thresh and g >= white_thresh and b >= white_thresh and max(r, g, b) - min(r, g, b) <= 22

    # Seed from all 4 borders
    for x in range(w):
        for y in (0, h - 1):
            idx = y * w + x
            if not visited[idx]:
                r, g, b, _ = px[x, y]
                if is_bg(r, g, b):
                    visited[idx] = 1
                    q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            idx = y * w + x
            if not visited[idx]:
                r, g, b, _ = px[x, y]
                if is_bg(r, g, b):
                    visited[idx] = 1
                    q.append((x, y))

    while q:
        cx, cy = q.popleft()
        px[cx, cy] = (0, 0, 0, 0)
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h:
                nidx = ny * w + nx
                if not visited[nidx]:
                    r, g, b, _ = px[nx, ny]
                    if is_bg(r, g, b):
                        visited[nidx] = 1
                        q.append((nx, ny))

    # Soften 1px fringe adjacent to transparent background (anti-alias white halo)
    to_soften = []
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if r > 205 and g > 205 and b > 205 and max(r, g, b) - min(r, g, b) <= 24:
                # Check if touching transparent pixel
                if (px[x - 1, y][3] == 0 or px[x + 1, y][3] == 0 or
                        px[x, y - 1][3] == 0 or px[x, y + 1][3] == 0):
                    lum = (r + g + b) / 3.0
                    new_a = int(max(0, min(255, (245.0 - lum) * 4.5)))
                    to_soften.append((x, y, (r, g, b, new_a)))
    for x, y, col in to_soften:
        px[x, y] = col

    return rgba


def fit_to_canvas(rgba: Image.Image, target_w: int, target_h: int, pad: int = 8) -> Image.Image:
    bbox = rgba.getbbox()
    if bbox is None:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    cropped = rgba.crop(bbox)
    cw, ch = cropped.size
    avail_w = target_w - pad * 2
    avail_h = target_h - pad * 2
    scale = min(avail_w / max(1, cw), avail_h / max(1, ch))
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    ox = (target_w - nw) // 2
    oy = (target_h - nh) // 2
    canvas.paste(resized, (ox, oy), resized)
    return canvas


def add_rarity_glow(img: Image.Image, glow_rgb: tuple, strength: float = 0.45) -> Image.Image:
    """Add subtle rim energy glow for high-rarity variants without obscuring comic linework."""
    alpha = img.split()[3]
    glow_mask = alpha.filter(ImageFilter.GaussianBlur(radius=6))
    glow_layer = Image.new("RGBA", img.size, glow_rgb + (0,))
    glow_a = glow_mask.point(lambda p: int(p * strength))
    glow_layer.putalpha(glow_a)
    out = Image.alpha_composite(glow_layer, img)
    return out


def slice_grid(path: str, cols: int, rows: int) -> list:
    im = Image.open(path).convert("RGB")
    W, H = im.size
    cw = W / cols
    ch = H / rows
    cells = []
    for r in range(rows):
        for c in range(cols):
            # Slight inset to avoid touching neighboring cell borders
            x0 = int(round(c * cw)) + 6
            y0 = int(round(r * ch)) + 6
            x1 = int(round((c + 1) * cw)) - 6
            y1 = int(round((r + 1) * ch)) - 6
            cell = im.crop((x0, y0, x1, y1))
            cells.append(flood_fill_remove_bg(cell))
    return cells


def main():
    guns = slice_grid(SRC_GUNS, 3, 3)
    melees = slice_grid(SRC_MELEE, 3, 2)
    # guns[0..8]:
    # 0: 脉冲步枪, 1: 加特林轨道炮, 2: 双联导弹舱
    # 3: 高压电弧炮, 4: 铝热燃烧发射器, 5: 液氮寒霜发射器
    # 6: 电磁锯轮发射器, 7: 日珥聚变湮灭炮, 8: 永恒星核光矛
    # melees[0..5]:
    # 0: 猩红链锯剑, 1: 血狱双镰, 2: 脊骨长鞭
    # 3: 毒液喷射护手, 4: 血蛭魔爪, 5: 白骨长矛

    mapping = {
        # 12 base weapons
        "held_rifle.png": (guns[0], 256, 128, None),
        "held_rifle_super.png": (guns[1], 256, 128, (255, 212, 59)),
        "held_missile.png": (guns[2], 256, 128, None),
        "held_arc.png": (guns[3], 256, 128, None),
        "held_molotov.png": (guns[4], 256, 128, None),
        "held_frost.png": (guns[5], 256, 128, None),
        "held_saw.png": (melees[0], 256, 128, None),
        "held_blade.png": (melees[1], 256, 256, None),
        "held_bone_whip.png": (melees[2], 256, 256, None),
        "held_acid_spit.png": (melees[3], 256, 128, None),
        "held_blood_leech.png": (melees[4], 256, 128, None),
        "held_bone_spike.png": (melees[5], 256, 128, None),

        # 12 Armory Pink/Gold exclusives
        "held_armory_mech_pink.png": (guns[3], 256, 128, (255, 110, 180)),
        "held_armory_mech_gold.png": (guns[8], 256, 128, (255, 212, 59)),
        "held_armory_bio_pink.png": (melees[0], 256, 128, (255, 110, 180)),
        "held_armory_bio_gold.png": (melees[1], 256, 256, (255, 212, 59)),
        "held_armory_demo_pink.png": (guns[2], 256, 128, (255, 110, 180)),
        "held_armory_demo_gold.png": (guns[7], 256, 128, (255, 212, 59)),
        "held_armory_phantom_pink.png": (guns[5], 256, 128, (255, 110, 180)),
        "held_armory_phantom_gold.png": (guns[8], 256, 128, (255, 212, 59)),
        "held_armory_infected_pink.png": (melees[3], 256, 128, (255, 110, 180)),
        "held_armory_infected_gold.png": (melees[4], 256, 128, (255, 212, 59)),
        "held_armory_gen_pink.png": (guns[6], 256, 128, (255, 110, 180)),
        "held_armory_gen_gold.png": (guns[8], 256, 128, (255, 212, 59)),
    }

    for fname, (src_cell, tw, th, glow_col) in mapping.items():
        fitted = fit_to_canvas(src_cell, tw, th, pad=10)
        if glow_col is not None:
            fitted = add_rarity_glow(fitted, glow_col, strength=0.38)
        out_path = os.path.join(OUT_DIR, fname)
        fitted.save(out_path, "PNG")
        # Verify corner transparency
        tl_a = fitted.getpixel((0, 0))[3]
        assert tl_a == 0, f"{fname} corner not transparent: {tl_a}"
    print(f"Successfully sliced and exported {len(mapping)} comic-art HD weapon sprites.")


if __name__ == "__main__":
    main()
