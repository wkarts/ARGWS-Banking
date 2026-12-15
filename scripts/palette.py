"""Generate the Delphi design resources. Maintainers only: Python, Pillow and Inkscape."""
from io import BytesIO
from pathlib import Path
import struct
import subprocess

from PIL import Image

# Both drawings use a 32-unit grid. Keep the 16 px silhouettes legible.
BANK = """
<path d="M2 9L16 2L30 9V12H2Z" fill="#2381db" stroke="#134d96" stroke-width="1.5" stroke-linejoin="round"/>
<circle cx="16" cy="8" r="2" fill="#fff"/>
<path d="M4 14H8V24H4ZM14 14H18V24H14ZM24 14H28V24H24Z" fill="#268aed"/>
<path d="M4 24H28V26H4Z" fill="#134d96"/>
<rect x="2" y="26" width="28" height="4" rx="1.5" fill="#18af9a" stroke="#087a71" stroke-width="1"/>
"""
MANAGER = """
<rect x="2" y="3" width="24" height="16" rx="3" fill="#ffba43" stroke="#b8630e" stroke-width="1.5"/>
<rect x="5" y="8" width="23" height="16" rx="3" fill="#2789e8" stroke="#134d96" stroke-width="1.5"/>
<rect x="8" y="13" width="22" height="16" rx="3" fill="#0faa94" stroke="#076c68" stroke-width="1.5"/>
<path d="M12 19H26M12 24H20" fill="none" stroke="#fff" stroke-width="2.5" stroke-linecap="round"/>
"""


def render(drawing, size):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="{size}" height="{size}">{drawing}</svg>'
    data = subprocess.check_output(["inkscape", "--pipe", "--export-type=png", "--export-filename=-"],
                                   input=svg.encode())
    image = Image.open(BytesIO(data)).convert("RGBA")
    assert image.size == (size, size)
    png = BytesIO()
    image.save(png, "PNG")
    # The legacy IDE takes its transparency key from the lower left pixel.
    bmp = Image.new("RGB", image.size, (255, 0, 255))
    bmp.paste(image.convert("RGB"), mask=image.getchannel("A").point(lambda a: 255 if a >= 110 else 0))
    result = BytesIO()
    bmp.save(result, "BMP")
    return result.getvalue()[14:], png.getvalue()


def aligned(data):
    return data + b"\0" * (-len(data) % 4)


def resource(kind, name, data):
    key = (name + "\0").encode("utf-16le") if name else struct.pack("<HH", 0xffff, 0)
    identifiers = aligned(struct.pack("<HH", 0xffff, kind) + key)
    return (struct.pack("<II", len(data), 24 + len(identifiers)) + identifiers
            + struct.pack("<IHHII", 0, 0x1030 if name else 0, 0, 0, 0) + aligned(data))


if __name__ == "__main__":
    out = resource(0, "", b"")
    for component, art in (("TARGWSBANKING", BANK), ("TARGWSBANKINGMANAGER", MANAGER)):
        for size in (16, 24, 32, 128):
            bmp, png = render(art, size)
            name = component + (str(size) if size != 24 else "")
            if size != 128:
                out += resource(2, name, bmp)
            out += resource(10, name + "_PNG", png)
    (Path(__file__).resolve().parents[1] / "delphi/ArgwsPalette.dcr").write_bytes(out)
