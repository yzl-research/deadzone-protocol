import math
import os
from PIL import Image, ImageDraw, ImageFilter

OUT_DIR = "/working_dir/c_39a85739b5377aef/work/deadzone_protocol/assets/sprites/weapons"
os.makedirs(OUT_DIR, exist_ok=True)


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def lerp_col(c1, c2, t):
    t = max(0.0, min(1.0, t))
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(len(c1)))


def draw_metal_rect(draw, box, c_top, c_bot, radius=6, outline=(14, 18, 26, 255), outline_w=3):
    x0, y0, x1, y1 = box
    # Base rounded rect
    draw.rounded_rectangle([x0, y0, x1, y1], radius=radius, fill=c_bot)
    # Top metallic highlight band
    mid_y = y0 + (y1 - y0) * 0.48
    draw.rounded_rectangle([x0 + 2, y0 + 2, x1 - 2, mid_y], radius=max(2, radius - 2), fill=c_top)
    # Specular bevel strip
    draw.line([(x0 + radius, y0 + 4), (x1 - radius, y0 + 4)], fill=(255, 255, 255, 110), width=2)
    # Crisp dark outline
    draw.rounded_rectangle([x0, y0, x1, y1], radius=radius, outline=outline, width=outline_w)


def draw_glow_node(base_img, cx, cy, r, core_col, glow_col):
    glow = Image.new("RGBA", base_img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([cx - r * 2.2, cy - r * 2.2, cx + r * 2.2, cy + r * 2.2], fill=glow_col + (85,))
    gd.ellipse([cx - r * 1.4, cy - r * 1.4, cx + r * 1.4, cy + r * 1.4], fill=glow_col + (155,))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=max(2, r * 0.45)))
    base_img.alpha_composite(glow)
    d = ImageDraw.Draw(base_img)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=core_col + (255,), outline=(255, 255, 255, 220), width=2)


def draw_energy_bar(base_img, x0, y0, x1, y1, col, glow_alpha=110):
    glow = Image.new("RGBA", base_img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle([x0 - 4, y0 - 4, x1 + 4, y1 + 4], radius=5, fill=col + (glow_alpha,))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=3))
    base_img.alpha_composite(glow)
    d = ImageDraw.Draw(base_img)
    d.rounded_rectangle([x0, y0, x1, y1], radius=3, fill=col + (255,))
    d.line([(x0 + 2, (y0 + y1) * 0.5), (x1 - 2, (y0 + y1) * 0.5)], fill=(255, 255, 255, 200), width=2)


def make_canvas(w=128, h=64, ss=2):
    return Image.new("RGBA", (w * ss, h * ss), (0, 0, 0, 0)), w, h, ss


def finalize(img, w, h, name):
    out = img.resize((w, h), Image.Resampling.LANCZOS)
    path = os.path.join(OUT_DIR, name)
    out.save(path, "PNG")
    return path


def build_rifle(name, accent_hex="#29e3ff", is_super=False, barrel_col="#4a5a72"):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    body_top = hex_rgba("#64748b")
    body_bot = hex_rgba("#334155")
    b_top = hex_rgba(barrel_col)
    b_bot = hex_rgba("#1e293b")

    # Stock & grip
    d.polygon([(20, 74), (66, 66), (70, 92), (16, 98)], fill=body_bot, outline=dark)
    d.polygon([(82, 74), (104, 74), (96, 114), (74, 112)], fill=body_bot, outline=dark)
    # Magazine
    d.polygon([(122, 76), (144, 76), (150, 114), (128, 114)], fill=hex_rgba("#273449"), outline=dark)
    # Main receiver
    draw_metal_rect(d, (54, 44, 168, 78), body_top, body_bot, radius=8)
    # Barrel / Rail shroud
    if is_super:
        draw_metal_rect(d, (156, 36, 238, 54), b_top, b_bot, radius=5)
        draw_metal_rect(d, (156, 58, 244, 76), b_top, b_bot, radius=5)
        draw_energy_bar(img, 162, 52, 236, 60, ac, 150)
        # Rotary vents
        for vx in range(166, 224, 14):
            d.line([(vx, 40), (vx, 50)], fill=dark, width=3)
            d.line([(vx, 62), (vx, 72)], fill=dark, width=3)
    else:
        draw_metal_rect(d, (160, 48, 236, 68), b_top, b_bot, radius=5)
        draw_energy_bar(img, 166, 55, 226, 61, ac, 120)

    # Optic / Scope
    draw_metal_rect(d, (88, 26, 142, 44), hex_rgba("#475569"), hex_rgba("#1e293b"), radius=5)
    draw_energy_bar(img, 76, 54, 148, 63, ac, 130)
    draw_glow_node(img, 134, 35, 5, ac, ac)
    # Muzzle tip highlight
    draw_glow_node(img, 240 if is_super else 234, 58, 6, (255, 255, 255), ac)
    return finalize(img, w, h, name)


def build_missile(name, accent_hex="#ff9f43", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    # Shoulder tube
    draw_metal_rect(d, (22, 34, 212, 86), hex_rgba("#526075"), hex_rgba("#243044"), radius=10)
    # Front heavy collar
    draw_metal_rect(d, (186, 28, 226, 92), hex_rgba("#7c8ba1"), hex_rgba("#38465c"), radius=8)
    # Rear exhaust
    draw_metal_rect(d, (14, 40, 38, 80), hex_rgba("#334155"), hex_rgba("#0f172a"), radius=6)
    # Grip
    d.polygon([(92, 84), (114, 84), (108, 118), (86, 116)], fill=hex_rgba("#1e293b"), outline=dark)
    # Hazard stripes & energy core
    for sx in range(56, 166, 24):
        d.polygon([(sx, 40), (sx + 12, 40), (sx + 4, 80), (sx - 8, 80)], fill=ac + (210,))
    draw_energy_bar(img, 64, 54, 176, 66, ac, 140)
    if is_super:
        draw_metal_rect(d, (96, 18, 176, 36), hex_rgba("#64748b"), hex_rgba("#1e293b"), radius=6)
        draw_glow_node(img, 136, 27, 6, (255, 255, 255), ac)
    # Warhead peeking out
    d.polygon([(224, 42), (246, 60), (224, 78)], fill=ac + (255,), outline=dark)
    return finalize(img, w, h, name)


def build_saw(name, accent_hex="#ff4757", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    # Handle & motor housing
    draw_metal_rect(d, (18, 42, 118, 88), hex_rgba("#64748b"), hex_rgba("#273449"), radius=10)
    d.rounded_rectangle([24, 52, 54, 78], radius=6, fill=(14, 18, 26, 255))
    # Saw disc
    cx, cy, r = 178, 64, 46
    for i in range(14):
        ang = i * (math.tau / 14.0)
        ang2 = ang + 0.22
        p1 = (cx + math.cos(ang) * (r - 6), cy + math.sin(ang) * (r - 6))
        p2 = (cx + math.cos(ang + 0.11) * (r + 12), cy + math.sin(ang + 0.11) * (r + 12))
        p3 = (cx + math.cos(ang2) * (r - 6), cy + math.sin(ang2) * (r - 6))
        d.polygon([p1, p2, p3], fill=hex_rgba("#cbd5e1"), outline=dark)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=hex_rgba("#475569"), outline=dark, width=4)
    d.ellipse([cx - r + 10, cy - r + 10, cx + r - 10, cy + r - 10], fill=hex_rgba("#1e293b"), outline=ac + (230,), width=4)
    draw_glow_node(img, cx, cy, 12 if is_super else 9, (255, 255, 255), ac)
    draw_energy_bar(img, 64, 58, 134, 70, ac, 130)
    return finalize(img, w, h, name)


def build_arc(name, accent_hex="#70f0ff", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    draw_metal_rect(d, (24, 42, 138, 86), hex_rgba("#52647d"), hex_rgba("#1e293b"), radius=10)
    d.polygon([(60, 84), (84, 84), (76, 116), (54, 114)], fill=hex_rgba("#1e293b"), outline=dark)
    # Tesla coils
    for cx in [148, 174, 200]:
        draw_metal_rect(d, (cx - 8, 34, cx + 8, 94), hex_rgba("#94a3b8"), hex_rgba("#334155"), radius=4)
        draw_energy_bar(img, cx - 5, 42, cx + 5, 86, ac, 140)
    # Emitter forks
    d.polygon([(206, 36), (242, 44), (242, 54), (206, 52)], fill=hex_rgba("#cbd5e1"), outline=dark)
    d.polygon([(206, 76), (242, 74), (242, 84), (206, 92)], fill=hex_rgba("#cbd5e1"), outline=dark)
    draw_glow_node(img, 236 if is_super else 228, 64, 10 if is_super else 8, (255, 255, 255), ac)
    draw_energy_bar(img, 42, 56, 122, 70, ac, 140)
    return finalize(img, w, h, name)


def build_molotov(name, accent_hex="#ff7f2a", is_super=False):
    img, w, h, ss = make_canvas(128, 128, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    # Bottle / Fusion canister
    if is_super:
        draw_metal_rect(d, (66, 72, 190, 212), hex_rgba("#64748b"), hex_rgba("#1e293b"), radius=22)
        draw_metal_rect(d, (96, 40, 160, 78), hex_rgba("#94a3b8"), hex_rgba("#334155"), radius=8)
        draw_energy_bar(img, 82, 104, 174, 184, ac, 160)
        draw_glow_node(img, 128, 144, 18, (255, 255, 255), ac)
    else:
        draw_metal_rect(d, (72, 84, 184, 214), hex_rgba("#fb923c"), hex_rgba("#9a3412"), radius=24)
        draw_metal_rect(d, (104, 46, 152, 88), hex_rgba("#fdba74"), hex_rgba("#7c2d12"), radius=8)
        draw_energy_bar(img, 86, 134, 170, 194, ac, 140)
        # Wick flame
        d.polygon([(128, 14), (150, 44), (128, 56), (106, 44)], fill=(255, 220, 80, 255), outline=dark)
        draw_glow_node(img, 128, 32, 12, (255, 255, 255), ac)
    return finalize(img, w, h, name)


def build_frost(name, accent_hex="#8ce8ff", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    draw_metal_rect(d, (24, 44, 154, 86), hex_rgba("#64748b"), hex_rgba("#1e293b"), radius=10)
    # Cryo tank
    draw_metal_rect(d, (54, 24, 136, 48), hex_rgba("#bae6fd"), hex_rgba("#0284c7"), radius=8)
    draw_energy_bar(img, 62, 30, 128, 42, ac, 140)
    # Crystal nozzle
    d.polygon([(152, 42), (234, 54), (244, 64), (234, 74), (152, 86)], fill=hex_rgba("#7dd3fc"), outline=dark)
    draw_glow_node(img, 232, 64, 10 if is_super else 7, (255, 255, 255), ac)
    return finalize(img, w, h, name)


def build_blade(name, accent_hex="#ff3b5c", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (14, 18, 26, 255)
    # Hilt
    draw_metal_rect(d, (16, 52, 86, 76), hex_rgba("#64748b"), hex_rgba("#1e293b"), radius=6)
    draw_metal_rect(d, (78, 34, 98, 94), hex_rgba("#94a3b8"), hex_rgba("#334155"), radius=6)
    # Sweeping scythe / crescent blade
    d.polygon([(94, 44), (218, 26), (246, 56), (192, 74), (94, 76)], fill=hex_rgba("#e2e8f0"), outline=dark)
    d.polygon([(108, 52), (214, 36), (234, 54), (186, 64), (108, 66)], fill=ac + (220,))
    if is_super:
        d.polygon([(94, 78), (214, 96), (242, 74), (182, 66)], fill=hex_rgba("#cbd5e1"), outline=dark)
    draw_glow_node(img, 88, 64, 9, (255, 255, 255), ac)
    return finalize(img, w, h, name)


def build_mutant(name, kind="whip", accent_hex="#ff1e56", is_super=False):
    img, w, h, ss = make_canvas(128, 64, 2)
    d = ImageDraw.Draw(img)
    ac = hex_rgba(accent_hex)[:3]
    dark = (18, 10, 18, 255)
    bone_hi = hex_rgba("#f1e4d1")
    bone_lo = hex_rgba("#9f8678")
    if kind == "whip":
        draw_metal_rect(d, (18, 48, 86, 80), hex_rgba("#6e1028"), hex_rgba("#3b0716"), radius=10, outline=dark)
        pts = [(82, 64), (126, 46), (170, 74), (214, 46), (244, 62)]
        d.line(pts, fill=dark, width=18)
        d.line(pts, fill=bone_lo, width=12)
        d.line(pts, fill=ac, width=5)
        for px, py in pts[1:]:
            draw_glow_node(img, px, py, 5, bone_hi[:3], ac)
    elif kind == "acid":
        draw_metal_rect(d, (26, 36, 178, 92), hex_rgba("#4d7c0f"), hex_rgba("#1a2e05"), radius=18, outline=dark)
        draw_glow_node(img, 96, 64, 16, (220, 255, 180), ac)
        d.polygon([(174, 44), (238, 56), (238, 72), (174, 84)], fill=ac + (230,), outline=dark)
    elif kind == "leech":
        draw_metal_rect(d, (28, 40, 164, 88), hex_rgba("#881337"), hex_rgba("#3b0718"), radius=16, outline=dark)
        d.polygon([(160, 40), (238, 64), (160, 88)], fill=ac + (240,), outline=dark)
        draw_glow_node(img, 106, 64, 14, (255, 200, 215), ac)
    else:  # spike
        draw_metal_rect(d, (20, 44, 124, 84), hex_rgba("#7f1d1d"), hex_rgba("#2d0a12"), radius=10, outline=dark)
        d.polygon([(120, 38), (244, 64), (120, 90)], fill=bone_hi, outline=dark)
        draw_energy_bar(img, 130, 58, 216, 70, ac, 150)
    if is_super:
        draw_glow_node(img, 232, 64, 10, (255, 255, 255), ac)
    return finalize(img, w, h, name)


def build_armory_specials():
    # Base 12 HD replacements
    build_rifle("held_rifle.png", "#29e3ff", False)
    build_rifle("held_rifle_super.png", "#ffd43b", True, "#64748b")
    build_missile("held_missile.png", "#ff9f43", False)
    build_saw("held_saw.png", "#ff4757", False)
    build_arc("held_arc.png", "#70f0ff", False)
    build_molotov("held_molotov.png", "#ff7f2a", False)
    build_frost("held_frost.png", "#8ce8ff", False)
    build_blade("held_blade.png", "#ff3b5c", False)
    build_mutant("held_bone_whip.png", "whip", "#ff1e56", False)
    build_mutant("held_acid_spit.png", "acid", "#7dff4a", False)
    build_mutant("held_blood_leech.png", "leech", "#ff1e56", False)
    build_mutant("held_bone_spike.png", "spike", "#ff5e78", False)

    # V12 Armory High-Rarity Exclusives (Pink & Gold)
    build_arc("held_armory_mech_pink.png", "#ff6eb4", False)
    build_arc("held_armory_mech_gold.png", "#ffd43b", True)
    build_blade("held_armory_bio_pink.png", "#ff6eb4", False)
    build_blade("held_armory_bio_gold.png", "#ffd43b", True)
    build_missile("held_armory_demo_pink.png", "#ff6eb4", True)
    build_molotov("held_armory_demo_gold.png", "#ffd43b", True)
    build_frost("held_armory_phantom_pink.png", "#ff6eb4", True)
    build_rifle("held_armory_phantom_gold.png", "#ffd43b", True, "#94a3b8")
    build_mutant("held_armory_infected_pink.png", "acid", "#ff6eb4", True)
    build_mutant("held_armory_infected_gold.png", "whip", "#ffd43b", True)
    build_saw("held_armory_gen_pink.png", "#ff6eb4", True)
    build_rifle("held_armory_gen_gold.png", "#ffd43b", True, "#cbd5e1")
    print("Generated 24 HD weapon sprites successfully.")


if __name__ == "__main__":
    build_armory_specials()
