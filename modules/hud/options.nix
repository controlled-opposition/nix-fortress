{
  config,
  lib,
  pkgs,
  ...
}:
let
  huds = lib.trivial.importJSON ./huds.json;

  fetch =
    {
      owner,
      repo,
      rev,
      hash,
      ...
    }:
    pkgs.fetchFromGitHub {
      inherit
        owner
        repo
        rev
        hash
        ;
    };
  sources = builtins.mapAttrs (_: hud: "${fetch hud}/${hud.directory}") huds;
in
{
  options.programs.tf2.hud = {
    name = lib.options.mkOption {
      type = lib.types.nullOr (lib.types.strMatching "[^/]+");
      default = null;
      example = "budhud";
      description = ''
        HUD to install, by its name in `huds.json`. A HUD that is not listed
        there also needs a `source`, and its name becomes its folder in
        `tf/custom`.
      '';
    };

    source = lib.options.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = sources.${toString config.programs.tf2.hud.name} or null;
      defaultText = lib.options.literalMD "the version listed in `huds.json`";
      example = lib.options.literalExpression "inputs.my-hud";
      description = "Folder with the HUD's files, which has `info.vdf` at its top.";
    };

    files = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      example = lib.options.literalExpression ''
        {
          "resource/ui/hudplayerhealth.res" = ./hudplayerhealth.res;
        }
      '';
      description = "Files to add to the HUD or replace in it, keyed by their path in its folder. Use the same capitals as the HUD does.";
    };
  };
}
