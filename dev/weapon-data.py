"""Convert Valve's weapon scripts and comfig.app's crosshairs to JSON for the module."""

import base64
import hashlib
import json
import re
import struct
import sys
from pathlib import Path

TOKEN = re.compile(r'//[^\n]*|"([^"]*)"|([{}])|([^\s{}"]+)')

# Scripts that the game client never reads. The client looks a weapon up by the class that
# holds its prediction data, which these weapons inherit, so it reads the parent's script.
SHARED = {
    "tf_weapon_cleaver",  # tf_weapon_jar
    "tf_weapon_jar_gas",  # tf_weapon_jar
    "tf_weapon_jar_milk",  # tf_weapon_jar
    "tf_weapon_sapper",  # tf_weapon_builder
}

# Items that comfig.app does not offer.
HIDDEN = {
    "tf_weapon_invis",
    "tf_weapon_objectselection",
    "tf_weapon_parachute",
    "tf_weapon_parachute_primary",
    "tf_weapon_parachute_secondary",
    "tf_weapon_pda_engineer_build",
    "tf_weapon_pda_engineer_destroy",
    "tf_weapon_pda_spy",
}

# Script field behind each option, and the weapons on which comfig.app does not offer it.
FIELDS = {
    "muzzleFlash": (
        "MuzzleFlashParticleEffect",
        {
            "tf_weapon_drg_pomson",
            "tf_weapon_mechanical_arm",
            "tf_weapon_minigun",
            "tf_weapon_rocketlauncher_fireball",
        },
    ),
    "shells": ("BrassModel", set()),
    "tracers": ("TracerEffect", {"tf_weapon_minigun"}),
    "explosion": (
        "ExplosionEffect",
        {
            "tf_weapon_compound_bow",
            "tf_weapon_crossbow",
            "tf_weapon_flaregun",
            "tf_weapon_flaregun_revenge",
            "tf_weapon_grapplinghook",
            "tf_weapon_particle_cannon",
            "tf_weapon_rocketlauncher_fireball",
            "tf_weapon_shotgun_building_rescue",
        },
    ),
}

SCOPED = {
    "tf_weapon_sniperrifle",
    "tf_weapon_sniperrifle_classic",
    "tf_weapon_sniperrifle_decap",
}

# Regions of Valve's own `sprites/crosshairs` sheet.
SPRITES = {
    "valve_brackets": (0, 0, 32),
    "valve_circle": (32, 32, 32),
    "valve_large_circle": (64, 64, 64),
    "valve_medic_cross": (0, 64, 32),
    "valve_sniper": (64, 0, 32),
    "valve_sniper_center_fix": (64, -1, 32),
    "valve_square_bracket": (0, 48, 24),
}


def tokens(text):
    for match in TOKEN.finditer(text):
        if match[0].startswith("//"):
            continue
        yield match[2], match[1] if match[1] is not None else match[3]


def block(stream):
    result = {}
    for brace, key in stream:
        if brace == "}":
            break
        brace, value = next(stream)
        if key in result:
            raise ValueError(f"duplicate key {key}")
        result[key] = block(stream) if brace == "{" else value
    return result


def display_names(app_source, language):
    """Read the weapon names that comfig.app shows, which it keeps in its source code."""
    source = re.sub(r"/\*.*?\*/|//[^\n]*", "", Path(app_source).read_text(encoding="utf-8"), flags=re.S)
    table = re.search(r"const classNameToName = \{(.*?)\n\};", source, re.S)[1]
    entries = re.findall(r"(tf_weapon_\w+):\s*(\[.*?\]|\"[^\"]*\")", table, re.S)
    english = dict(
        re.findall(r'^\s*"(\w+)"\s+"([^"]*)"', Path(language).read_text(encoding="utf-8"), re.M)
    )

    def localize(key):
        return english[key[1:]] if key.startswith("#") else key

    names = {name: re.findall(r'"([^"]*)"', keys) for name, keys in entries}
    return lambda name, fallback: [localize(key) for key in names.get(name, [fallback])]


def weapon(path, names):
    (script,) = block(tokens(path.read_text(encoding="utf-8"))).values()
    name = path.stem
    options = ["crosshair"]
    for option, (field, skipped) in FIELDS.items():
        if script.get(field) and name not in skipped:
            options.append(option)
    if "explosion" in options:
        options.append("playerExplosion")
    if name in SCOPED:
        options.append("scopedCrosshair")
        script["TextureData"].setdefault("zoom", None)
    return {
        "names": names(name, script["printname"]),
        "options": options,
        "script": script,
    }


def image(path):
    data = path.read_bytes()
    width, height = struct.unpack_from("<HH", data, 16)
    if data[:4] != b"VTF\0" or width != height:
        raise ValueError(f"unexpected image {path.name}")
    digest = base64.b64encode(hashlib.sha256(data).digest()).decode()
    return {"hash": f"sha256-{digest}", "size": str(width)}


def weapons(source, app_source, language):
    names = display_names(app_source, language)
    paths = sorted(Path(source).glob("tf_weapon_*.txt"))
    return {path.stem: weapon(path, names) for path in paths if path.stem not in SHARED | HIDDEN}


def crosshairs(source, revision):
    paths = sorted(Path(source).glob("*.vtf"))
    images = {path.stem: image(path) for path in paths}
    return {
        "revision": revision,
        # The game draws a region of at most 64x64, which is blank in the larger images.
        "images": {name: data for name, data in images.items() if int(data["size"]) <= 64},
        "sprites": {
            name: {"x": str(x), "y": str(y), "size": str(size)}
            for name, (x, y, size) in SPRITES.items()
        },
    }


COMMANDS = {"weapons": weapons, "crosshairs": crosshairs}
json.dump(COMMANDS[sys.argv[1]](*sys.argv[2:]), sys.stdout, indent=2, sort_keys=True)
print()
