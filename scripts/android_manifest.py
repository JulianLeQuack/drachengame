"""Fix Godot 4.4.1's non-Gradle Android template before zipalign and signing.

The exporter adds Vulkan feature attributes as strings without a resource ID
for android:version. Android expects typed attributes. Keep all string indices
and resource references intact and reject unexpected template layouts.
"""
import struct
import sys
import zipfile


def fix_manifest(data):
    xml = bytearray(data)

    def word(offset):
        return struct.unpack_from("<I", xml, offset)[0]

    def put(offset, value):
        struct.pack_into("<I", xml, offset, value)

    if word(8) != 0x001C0001 or word(24) != 0:
        raise ValueError("Expected UTF-16 Android string pool")
    strings = []
    for index in range(word(16)):
        pos = 8 + word(28) + word(36 + index * 4)
        length = struct.unpack_from("<H", xml, pos)[0]
        strings.append(xml[pos + 2:pos + 2 + length * 2].decode("utf-16le"))

    resources = 8 + word(12)
    if word(resources) != 0x00080180:
        raise ValueError("Missing Android resource map")
    pos = resources + word(resources + 4)
    changed = set()
    versions = {"android.hardware.vulkan.level": 1,
                "android.hardware.vulkan.version": 0x401000}  # Vulkan 1.1
    while pos < len(xml):
        size = word(pos + 4)
        if size < 8 or pos + size > len(xml):
            raise ValueError("Invalid Android XML chunk")
        if word(pos) == 0x00100102:  # RES_XML_START_ELEMENT_TYPE
            tag = strings[word(pos + 20)]
            if word(pos + 24) != 0x00140014:
                raise ValueError("Unexpected Android attribute layout")
            attrs = {strings[word(a + 4)]: a for a in range(pos + 36, pos + size, 20)}

            def typed(key, kind, value):
                struct.pack_into("<III", xml, attrs[key] + 8, 0xffffffff, kind << 24 | 8, value)

            if tag == "uses-sdk":
                typed("minSdkVersion", 0x10, 26)
                changed.add(tag)
            if tag == "uses-feature" and "name" in attrs:
                name = strings[word(attrs["name"] + 16)]
                if name in versions:
                    typed("required", 0x12, 0xffffffff if name.endswith(".version") else 0)
                    typed("version", 0x10, versions[name])
                    changed.add(name)
        pos += size
    if changed != {"uses-sdk", *versions}:
        raise ValueError(f"Unexpected Android features: {changed}")
    # Android framework attr/version (API 24). Extend the resource ID table.
    end = resources + word(resources + 4)
    extra = resources + 8 + 4 * (strings.index("version") + 1) - end
    if extra < 4:
        raise ValueError("Template already maps android:version")
    xml[end:end] = bytes(extra)
    put(end + extra - 4, 0x01010519)
    put(resources + 4, word(resources + 4) + extra)
    put(4, len(xml))
    return xml


if __name__ == "__main__":
    with zipfile.ZipFile(sys.argv[1]) as source, zipfile.ZipFile(sys.argv[2], "w") as target:
        for entry in source.infolist():
            content = source.read(entry)
            if entry.filename == "AndroidManifest.xml":
                content = fix_manifest(content)
            target.writestr(entry, content)
