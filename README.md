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

Presets, addons and module levels are checked when you rebuild. Set a module to `custom` to stop mastercomfig from changing its settings. Your own `autoexec` and class configs need the `overrides/` prefix. If you have a `tf/custom/comfig-custom` folder from the mastercomfig app, delete its `cfg/app/addons.cfg`, which would take priority over `addons`. See [`modules/mastercomfig/options.nix`](./modules/mastercomfig/options.nix) for all options.

## Development

The root flake has no inputs. Development dependencies live in [`dev/`](./dev/flake.nix):

```sh
nix develop ./dev
just
```

`just` lists the available tasks from the [`justfile`](./justfile). [nib](https://github.com/manic-systems/nib) runs with every rule and unsafe fixes enabled in [`.nib.toml`](./.nib.toml), so review the diff after `just fix`. The ast-grep rules in [`rules/`](./rules/) keep the code flat, and [`AGENTS.md`](./AGENTS.md) covers exceptions.
