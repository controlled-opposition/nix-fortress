{ lib }:
binds:
let
  # The game only does this itself when a key is bound to nothing but the command.
  pressCommands = {
    "+attack" = "+attack;spec_next;cmd boo";
    "+attack2" = "+attack2;spec_prev";
    "+jump" = "+jump;spec_mode";
    "+taunt" = "cmd stop_taunt;+taunt";
  };

  toPress = lib.strings.concatMapStringsSep ";" (command: pressCommands.${command} or command);
  releaseCommand = command: "-${lib.strings.removePrefix "+" command}";
  toRelease =
    commands:
    lib.strings.concatMapStringsSep ";" releaseCommand (
      builtins.filter (lib.strings.hasPrefix "+") commands
    );

  # The game splits commands at an apostrophe, so it cannot be part of an alias.
  toAlias = key: "@${builtins.replaceStrings [ "'" ] [ "APOSTROPHE" ] key}";

  toLine = key: commands: ''bind "${key}" "${builtins.head commands}"'';
  toAliasLines = key: commands: ''
    alias "+${toAlias key}" "${toPress commands}"
    alias "-${toAlias key}" "${toRelease commands}"
    bind "${key}" "+${toAlias key}"'';

  bound = lib.attrsets.filterAttrs (_: commands: commands != null) binds;
  single = lib.attrsets.filterAttrs (_: commands: builtins.length commands == 1) bound;

  unboundKeys = lib.lists.subtractLists (builtins.attrNames bound) (builtins.attrNames binds);
  combined = builtins.removeAttrs bound (builtins.attrNames single);
in
lib.strings.concatLines (
  map (key: ''unbind "${key}"'') unboundKeys
  ++ lib.attrsets.mapAttrsToList toLine single
  ++ lib.attrsets.mapAttrsToList toAliasLines combined
)
