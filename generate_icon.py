from PIL import Image, ImageDraw, ImageFont
import os
import sys

SIZE = 256
CORNER_RADIUS = 48
BG_COLOR = (0, 188, 212)  # #00BCD4 cyan
TEXT_COLOR = (255, 255, 255)
TEXT = "Dict"
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets")
os.makedirs(OUT_DIR, exist_ok=True)


def create_rounded_rect_mask(size, radius):
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return mask


def get_font(draw, text, max_width, max_height, font_path=None):
    for sz in range(200, 20, -2):
        try:
            f = ImageFont.truetype(font_path or "arialbd.ttf", sz)
        except OSError:
            try:
                f = ImageFont.truetype("segoeuib.ttf", sz)
            except OSError:
                try:
                    f = ImageFont.truetype("seguiemj.ttf", sz)
                except OSError:
                    f = ImageFont.load_default()
        bbox = draw.textbbox((0, 0), text, font=f)
        tw = bbox[2] - bbox[0]
        th = bbox[3] - bbox[1]
        if tw <= max_width and th <= max_height:
            return f
    return ImageFont.load_default()


def make_icon(size):
    radii = int(CORNER_RADIUS * size / SIZE)
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    mask = create_rounded_rect_mask(size, radii)
    bg = Image.new("RGBA", (size, size), BG_COLOR + (255,))
    img = Image.composite(bg, img, mask)
    draw = ImageDraw.Draw(img)
    font = get_font(draw, TEXT, size * 0.75, size * 0.55)
    bbox = draw.textbbox((0, 0), TEXT, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    x = (size - tw) / 2 - bbox[0]
    y = (size - th) / 2 - bbox[1]
    draw.text((x, y), TEXT, fill=TEXT_COLOR, font=font)
    return img


def generate():
    img = make_icon(SIZE)
    png_path = os.path.join(OUT_DIR, "icon.png")
    img.save(png_path, "PNG")
    print(f"Icon saved to {png_path}")

    ico_sizes = [16, 24, 32, 48, 64, 128, 256]
    ico_images = [make_icon(s) for s in ico_sizes]
    ico_path = os.path.join(OUT_DIR, "icon.ico")
    ico_images[0].save(ico_path, format="ICO",
                       sizes=[(s, s) for s in ico_sizes],
                       append_images=ico_images[1:])
    print(f"Icon saved to {ico_path}")


if __name__ == "__main__":
    generate()
