{ config, lib, ... }:
let
  toCfg = import ../cvars.nix { inherit config lib; };
in
{
  imports = [ ./options.nix ];

  config.programs.tf2.cfg = toCfg config.programs.tf2.settings;
}
