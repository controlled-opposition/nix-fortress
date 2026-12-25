"""Convert the options in Valve's Advanced Options menu to JSON for the module."""

import json
import re
import sys
from pathlib import Path

ENTRY = re.compile(r'^\t"(\w+)"\s*\{(.*?)^\t\}', re.S | re.M)
KIND = re.compile(r"\{\s*([A-Z]+)([^{}]*)\}")
PAIR = re.compile(r'"#([^"]+)"\s+"(\d+)"')
PHRASE = re.compile(r'^\s*"([^"]+)"\s+"((?:[^"\\]|\\.)*)"', re.M)

# Settings that another option manages, so that no setting has two options.
MANAGED = {
    # programs.tf2.hitSound and programs.tf2.killSound
    "tf_dingaling_lasthit_pitchmaxdmg",
    "tf_dingaling_lasthit_pitchmindmg",
    "tf_dingaling_lasthit_volume",
    "tf_dingaling_pitchmaxdmg",
    "tf_dingaling_pitchmindmg",
    "tf_dingaling_volume",
    "tf_dingalingaling",
    "tf_dingalingaling_effect",
    "tf_dingalingaling_last_effect",
    "tf_dingalingaling_lasthit",
    # programs.tf2.mastercomfig.modules
    "cl_disablehtmlmotd",
    "cl_enable_text_chat",
    "cl_hud_playerclass_use_playermodel",
    "cl_spraydisable",
    "glow_outline_effect_enable",
    "mp_decals",
    "pyro_dof",
    "pyro_vignette",
    "pyro_vignette_distortion",
    "tf_contract_competitive_show",
    "tf_contract_progress_show",
    "tf_delete_temp_files",
    "tf_enable_glows_after_respawn",
    "tf_hide_custom_decals",
    "tf_hud_target_id_alpha",
    "tf_particles_disable_weather",
    "tf_romevision_opt_in",
    "tf_use_match_hud",
    "voice_modenable",
}

# Settings for trading, uploads and Steam Cloud, which are not about how the game plays.
UNRELATED = {
    "cl_cloud_settings",
    "cl_notifications_show_ingame",
    "cl_promotional_codes_button_show",
    "cl_show_market_data_on_items",
    "cl_trading_show_requests_from",
    "youtube_http_proxy",
}

COLOR = {"type": "integer", "min": 0, "max": 255}

# Settings whose values the menu describes differently from the game's code.
CORRECTIONS = {
    "hud_combattext_blue": COLOR,
    "hud_combattext_green": COLOR,
    "hud_combattext_red": COLOR,
    "tf_scoreboard_mouse_mode": {
        "type": "choice",
        "choices": {"0": "Never", "1": "Always", "2": "After a click"},
    },
    "viewmodel_fov": {"type": "number", "min": 0.1, "max": 179.9},
}

# Settings that this menu lacks. The game limits all of them except `zoom_sensitivity_ratio`.
EXTRA = {
    "fov_desired": {
        "type": "number",
        "min": 20,
        "max": 90,
        "description": "Field of view.",
    },
    "m_rawinput": {
        "type": "boolean",
        "description": "Read the mouse directly, which ignores the system's mouse settings.",
    },
    "sensitivity": {
        "type": "number",
        "min": 0.0001,
        "max": 10000000,
        "description": "Mouse sensitivity.",
    },
    "zoom_sensitivity_ratio": {
        "type": "number",
        "min": 0,
        "max": 100,
        "description": "Mouse sensitivity while zoomed in, as a multiple of `sensitivity`.",
    },
}


def phrases(paths):
    found = {}
    for path in paths:
        text = Path(path).read_text(encoding="utf-8-sig")
        found.update((key.lower(), value) for key, value in PHRASE.findall(text))
    return found


def clean(text):
    text = text.replace("\\n", " ").replace('\\"', '"')
    return " ".join(text.split()).rstrip(":.") + "."


def value_type(kind, arguments, localize):
    if kind == "BOOL":
        return {"type": "boolean"}
    if kind == "STRING":
        return {"type": "string"}
    if kind == "LIST":
        choices = {value: localize(key) for key, value in PAIR.findall(arguments)}
        return {"type": "choice", "choices": choices}
    low, high = map(int, arguments.split())
    return {"type": {"NUMBER": "integer", "SLIDER": "number"}[kind], "min": low, "max": high}


def setting(name, body, english):
    kind = KIND.search(body)
    labels = re.findall(r'"#([^"]+)"', body[: kind.start()])
    known = [clean(english[label.lower()]) for label in labels if label.lower() in english]
    if not known:
        raise ValueError(f"no description for {name}")
    value = value_type(kind[1], kind[2], lambda key: english[key.lower()])
    return {**value, "description": " ".join(known), **CORRECTIONS.get(name, {})}


def settings(menu, *languages):
    english = phrases(languages)
    source = Path(menu).read_text(encoding="latin1").replace("\r", "")
    entries = {
        name: body for name, body in ENTRY.findall(source) if KIND.search(body)[1] not in {"BUTTON", "CATEGORY"}
    }
    missing = (MANAGED | UNRELATED | CORRECTIONS.keys()) - entries.keys()
    if missing:
        raise ValueError(f"settings no longer in the menu: {sorted(missing)}")
    kept = entries.keys() - MANAGED - UNRELATED
    return EXTRA | {name: setting(name, entries[name], english) for name in kept}


json.dump(settings(*sys.argv[1:]), sys.stdout, ensure_ascii=False, indent=2, sort_keys=True)
print()
