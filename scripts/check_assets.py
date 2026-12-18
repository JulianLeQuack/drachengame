"""A29/A32: check sources before Godot can reuse its import cache."""
import json
from pathlib import Path
import struct
import sys


def check_model(path):
    if path.stat().st_size > 10_000_000:
        raise ValueError("GLB größer als 10 MB")
    data = path.read_bytes()
    magic, version, size, length, kind = struct.unpack_from("<4sIII4s", data)
    if (magic, version, size, kind) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError("defekter GLB-Header")
    model = json.loads(data[20:20 + length])
    binary_size, kind = struct.unpack_from("<I4s", data, 20 + length)
    if kind != b"BIN\0" or binary_size + length + 28 != size:
        raise ValueError("defekter GLB-Binärblock")
    if model["buffers"][0]["byteLength"] > binary_size:
        raise ValueError("unvollständige Geometriedaten")
    # These three meshes use vertex colors only (A11).
    if model.get("images") or model.get("textures"):
        raise ValueError("Textur in einem texturfreien Vertexfarben-Modell (A11)")
    count = 0
    for mesh in model["meshes"]:
        for primitive in mesh["primitives"]:
            index = primitive.get("indices", primitive["attributes"]["POSITION"])
            vertices = model["accessors"][index]["count"]
            if primitive.get("mode", 4) != 4 or vertices % 3:
                raise ValueError("ungültige Dreiecksgeometrie")
            count += vertices // 3
    limit = 15000 if path.parent.name == "character" else 100000
    if not 0 < count <= limit:
        raise ValueError(f"{count} Dreiecke, erlaubt 1 bis {limit}")


root = Path("assets")
licenses = {}
for row in (root / "LICENSES.md").read_text().splitlines():
    fields = [cell.strip() for cell in row.strip("|").split("|")]
    if len(fields) == 4 and fields[1] and fields[2] in ("CC0", "CC-BY") and "https://" in fields[3]:
        licenses[fields[0]] = fields[2]

required = {"character/Resident.glb", "world/Cottage.glb", "world/Tiles.glb"}
files = {p.relative_to(root).as_posix() for p in root.rglob("*")
         if p.is_file() and p.name != "LICENSES.md" and p.suffix != ".import"}
for name in sorted(required | files | licenses.keys()):
    path = root / name
    if name not in files:
        sys.exit(f"A32: {path} fehlt")
    if name not in licenses:
        sys.exit(f"A29: {path} ohne vollständigen Lizenznachweis")
    if path.suffix == ".glb":
        try:
            check_model(path)
        except (ValueError, KeyError, TypeError, IndexError, struct.error) as error:
            sys.exit(f"A32: {path}: {error}")
    print(f"PASS A29/A32: {path} ({licenses[name]})")
