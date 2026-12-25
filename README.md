# nix-fortress

Declarative Team Fortress 2 client configuration, as a Home Manager module.

## Usage

Add the flake input:

```nix
inputs.nix-fortress.url = "github:controlled-opposition/nix-fortress";
```

Then import the module in your Home Manager configuration:

```nix
{ inputs, ... }:
{
  imports = [ inputs.nix-fortress.homeModules.default ];

  programs.tf2 = {
    enable = true;
    cfg.autoexec = ''
      fov_desired 90
    '';
    custom."hitsound.vpk" = ./hitsound.vpk;
  };
}
```

See [`modules/home.nix`](./modules/home.nix) for all options.

### Settings

```nix
programs.tf2.settings = {
  cl_autoreload = true;
  hud_combattext = true;
  viewmodel_fov = 70;
  sensitivity = 1.5;
};
```

Settings use the names from the game's console, and their values are checked when you rebuild. [`settings.json`](./modules/settings/settings.json) lists them all: most of the Advanced Options menu, plus field of view and mouse sensitivity. Settings that a mastercomfig module controls are left to that module. For anything else, use `cfg`.

The game saves settings in its own `config.cfg`, so a setting you remove from Nix keeps its last value.

### Hit and kill sounds

```nix
programs.tf2 = {
  hitSound = {
    enable = true;
    sound = ./hitsound.wav;
    volume = 0.8;
    pitch = {
      lowDamage = 100;
      highDamage = 50;
    };
  };
  killSound = {
    enable = true;
    sound = "retro";
  };
};
```

`sound` is one of the game's [own sounds](./modules/sounds/names.nix) or a 16-bit WAV file with a sample rate of 44100, 22050 or 11025 Hz. The format is not checked. To convert another file, run:

```sh
ffmpeg -i input.mp3 -ar 44100 -c:a pcm_s16le hitsound.wav
```

### HUD

```nix
programs.tf2.hud = {
  name = "budhud";
  files."resource/ui/hudplayerhealth.res" = ./hudplayerhealth.res;
};
```

[`huds.json`](./modules/hud/huds.json) lists the HUDs, at the versions in mastercomfig's [hud-db](https://github.com/mastercomfig/hud-db). HUDs that are not on GitHub or come in several variants are left out. To use one of those, or another version, set `source` to the folder that has its `info.vdf`:

```nix
programs.tf2.hud = {
  name = "flat-hud";
  source = "${inputs.flat-hud}/Flat Hud Red";
};
```

`files` adds files to the HUD or replaces its own. Use the same capitals as the HUD's file names. Some HUDs, such as budhud, have you copy files to turn on their options, which looks like this:

```nix
{ config, ... }:
let
  inherit (config.programs.tf2) hud;
in
{
  programs.tf2.hud = {
    name = "budhud";
    files."#customization/_enabled/bh_speedometer.res" =
      "${hud.source}/#customization/bh_speedometer.res";
  };
}
```

Remove any other HUD from `tf/custom` first. A few HUDs come with their own weapon scripts or hit sounds. If the HUD's folder comes before `nix-fortress` in the alphabet, the game uses those instead of the ones from this module.

### mastercomfig

```nix
programs.tf2 = {
  mastercomfig = {
    enable = true;
    preset = "high";
    addons = [ "flat-mouse" ];
    modules.gibs = "off";
  };
  cfg."overrides/autoexec" = "fov_desired 90";
};
```

Presets, addons and module levels are checked when you rebuild. Set a module to `custom` to stop mastercomfig from changing its settings. Your own `autoexec` and class configs need the `overrides/` prefix. Options such as `settings` run after `overrides/autoexec`, so they win if both set the same thing. See [`modules/mastercomfig/options.nix`](./modules/mastercomfig/options.nix) for all options.

### Weapons and crosshairs

```nix
programs.tf2.mastercomfig = {
  weapons = {
    default = {
      crosshair = "crosshair5";
      tracers = false;
    };
    tf_weapon_sniperrifle.scopedCrosshair = "cpma_1";
  };
  crosshair = {
    default.scale = 32;
    sniper.scale = 24;
  };
};
```

Shapes and effects are set per weapon, and every weapon follows `weapons.default` unless you set it. TF2 only has one crosshair color, opacity and scale at a time, so `crosshair` sets those per class.

[`weapons.json`](./modules/mastercomfig/weapons/weapons.json) lists the in-game `names` behind each option. One option can cover several weapons, because the game reads the same script for all of them: `tf_weapon_jar` covers Jarate, Mad Milk, the Flying Guillotine and the Gas Passer, and `tf_weapon_builder` covers the Sapper.

[`crosshairs.json`](./modules/mastercomfig/weapons/crosshairs.json) lists the shapes, which you can preview on [comfig.app](https://comfig.app/app). See the [weapon](./modules/mastercomfig/weapons/options.nix) and [crosshair](./modules/mastercomfig/crosshair/options.nix) options.

### Binds

```nix
programs.tf2.mastercomfig.binds = {
  default = {
    MOUSE4 = "voicemenu 0 0";
    SPACE = [
      "+jump"
      "+duck"
    ];
    F10 = null;
    q = "lastinv";
  };
  engineer.q = "cmd build 2 0";
};
```

A list runs its commands in order, and `null` unbinds the key. A key that a class binds also needs an entry in `default`, which the other classes go back to.

[`keys.json`](./modules/mastercomfig/binds/keys.json) lists the key names, for keyboard and mouse. For anything else, such as controllers or commands with quotes, use `cfg."overrides/autoexec"`. The `null-canceling-movement` addon needs your movement keys bound to `+mf`, `+mb`, `+ml` and `+mr`.

The game saves binds in its own `config.cfg`, so a key you remove from Nix stays bound. Set it to `null` or bind it to something else instead.

### Moving from comfig.app

Move `tf/custom/comfig-custom` out of `tf/custom` once its settings are in Nix. The game loads it first, so its files hide the ones from this module.

## Development

The root flake has no inputs. Development dependencies live in [`dev/`](./dev/flake.nix):

```sh
nix develop ./dev
just
```

`just` lists the available tasks from the [`justfile`](./justfile). [nib](https://github.com/manic-systems/nib) runs with every rule and unsafe fixes enabled in [`.nib.toml`](./.nib.toml), so review the diff after `just fix`. The ast-grep rules in [`rules/`](./rules/) keep the code flat, and [`AGENTS.md`](./AGENTS.md) covers exceptions.
