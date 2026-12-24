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
