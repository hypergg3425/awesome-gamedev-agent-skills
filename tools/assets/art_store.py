"""Store graphics: feature graphic 1024x500 (menu key art + logo mark) and 512 icon copy. Screenshots are taken from the real game
by tests/ui_shots.tscn (see tools/assets/make_store_shots.sh). No text is rendered into any image."""
from PIL import Image, ImageDraw, ImageFilter
from art_kit import ROOT, PAL, save_png

A = ROOT / "assets"
OUT = A / "store"


def feature():
    bg = Image.open(A / "backgrounds" / "menu_twilight.png").convert("RGB")
    w, h = 1024, 500
    sc = max(w / bg.width, h / bg.height)
    bg = bg.resize((int(bg.width * sc), int(bg.height * sc)), Image.LANCZOS)
    x0, y0 = (bg.width - w) // 2, int((bg.height - h) * 0.55)
    im = bg.crop((x0, y0, x0 + w, y0 + h))
    shade = Image.new("L", (w, h))
    px = shade.load()
    for x in range(w):
        for y in range(h):
            px[x, y] = int(max(0, 215 - x * 0.28))
    navy = Image.new("RGB", (w, h), PAL["navy_deep"])
    im = Image.composite(navy, im, shade)
    logo = Image.open(A / "ui" / "logo_mark.png").convert("RGBA").resize((380, 380), Image.LANCZOS)
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sh.paste((0, 0, 0, 150), (70, 62, 70 + 380, 62 + 380), logo.split()[3])
    sh = sh.filter(ImageFilter.GaussianBlur(10))
    im = Image.alpha_composite(im.convert("RGBA"), sh)
    im.alpha_composite(logo, (60, 55))
    d = ImageDraw.Draw(im)
    d.rectangle((6, 6, w - 7, h - 7), outline=PAL["gold"], width=2)
    d.rectangle((12, 12, w - 13, h - 13), outline=PAL["gold_dark"], width=1)
    save_png(im.convert("RGB"), OUT / "feature_graphic_1024x500.png")
    save_png(im.convert("RGB"), A / "store_feature_graphic.png")


def icon():
    Image.open(A / "icon_512.png").convert("RGBA").save(OUT / "icon_512.png")


if __name__ == "__main__":
    feature()
    icon()
