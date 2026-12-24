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

## Development

The root flake has no inputs. Development dependencies live in [`dev/`](./dev/flake.nix):

```sh
nix develop ./dev
just
```

`just` lists the available tasks from the [`justfile`](./justfile). [nib](https://github.com/manic-systems/nib) runs with every rule and unsafe fixes enabled in [`.nib.toml`](./.nib.toml), so review the diff after `just fix`. The ast-grep rules in [`rules/`](./rules/) keep the code flat, and [`AGENTS.md`](./AGENTS.md) covers exceptions.
