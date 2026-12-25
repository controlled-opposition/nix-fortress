# Sets console variables when the game starts, leaving out the ones that are null.
{ config, lib }:
cvars:
let
  # mastercomfig ships its own `autoexec`, which runs `app/autoexec` last.
  directory = lib.strings.optionalString config.programs.tf2.mastercomfig.enable "app/";

  booleans = {
    true = "1";
    false = "0";
  };
  toValue = value: booleans.${builtins.toJSON value} or (toString value);
  toLine = name: value: ''${name} "${toValue value}"'';

  used = lib.attrsets.filterAttrs (_: value: value != null) cvars;
  files."${directory}autoexec" = lib.strings.concatLines (lib.attrsets.mapAttrsToList toLine used);
in
# Comes first, so that commands written by hand in the same file win.
builtins.mapAttrs (_: lib.modules.mkBefore) (lib.attrsets.filterAttrs (_: text: text != "") files)
