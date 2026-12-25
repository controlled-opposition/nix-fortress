{ lib, ... }:
let
  settings = lib.trivial.importJSON ./settings.json;

  types = {
    boolean = _: lib.types.bool;
    integer = { min, max, ... }: lib.types.ints.between min max;
    number = { min, max, ... }: lib.types.numbers.between min max;
    choice = { choices, ... }: lib.types.enum (map lib.strings.toInt (builtins.attrNames choices));
    # The game keeps 24 characters, and a quote would end the value early.
    string = _: lib.types.strMatching ''[^"[:cntrl:]]{0,24}'';
  };

  toChoice = value: meaning: "\n- `${value}`: ${meaning}";
  toChoices = choices: lib.strings.concatStrings (lib.attrsets.mapAttrsToList toChoice choices);

  mkSetting =
    _: setting:
    lib.options.mkOption {
      type = lib.types.nullOr (types.${setting.type} setting);
      default = null;
      description = "${setting.description}\n${toChoices (setting.choices or { })}";
    };
in
{
  options.programs.tf2.settings = lib.options.mkOption {
    type = lib.types.submodule { options = builtins.mapAttrs mkSetting settings; };
    default = { };
    example = {
      cl_autoreload = true;
      viewmodel_fov = 70;
      sensitivity = 1.5;
    };
    description = ''
      Game settings to apply at every start, by the name the game's console
      gives them. Null keeps the value set in the game.
    '';
  };
}
