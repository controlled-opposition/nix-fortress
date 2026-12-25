{ config, lib, ... }:
let
  cfg = config.programs.tf2;
  customDir = "${cfg.gameDir}/tf/custom";

  cfgFiles = lib.attrsets.mapAttrs' (
    name: text: lib.attrsets.nameValuePair "${customDir}/nix-fortress/cfg/${name}.cfg" { inherit text; }
  ) cfg.cfg;

  customFiles = lib.attrsets.mapAttrs' (
    name: source:
    lib.attrsets.nameValuePair "${customDir}/${name}" {
      inherit source;
      recursive = true;
    }
  ) cfg.custom;
in
{
  imports = [
    ./hud
    ./mastercomfig
    ./settings
    ./sounds
  ];

  options.programs.tf2 = {
    enable = lib.options.mkEnableOption "declarative Team Fortress 2 configuration";

    gameDir = lib.options.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/Team Fortress 2";
      defaultText = lib.options.literalExpression ''"''${config.home.homeDirectory}/.local/share/Steam/steamapps/common/Team Fortress 2"'';
      description = ''
        Team Fortress 2 installation directory. It must be inside the home
        directory, because Home Manager does not manage files outside it.
      '';
    };

    cfg = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      example = lib.options.literalExpression ''
        {
          autoexec = "fov_desired 90";
          scout = "cl_autoreload 1";
          "overrides/autoexec" = "fov_desired 90";
        }
      '';
      description = ''
        Config files to generate, keyed by path relative to `cfg/` without the
        `.cfg` extension. They are installed in `tf/custom/nix-fortress/cfg`,
        so nothing in `tf/cfg` is modified. mastercomfig reads user configs
        from `overrides/`.
      '';
    };

    custom = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      example = lib.options.literalExpression ''
        {
          my-hud = inputs.my-hud;
          "hitsound.vpk" = ./hitsound.vpk;
        }
      '';
      description = ''
        HUDs, VPKs and other mods to install, keyed by their name in
        `tf/custom`. VPK names must include the `.vpk` extension. The game
        loads entries in alphabetical order, and the first match wins.
      '';
    };
  };

  config = lib.modules.mkIf cfg.enable {
    home.file = lib.modules.mkMerge [
      cfgFiles
      customFiles
    ];
  };
}
