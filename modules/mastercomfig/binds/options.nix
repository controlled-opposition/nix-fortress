{ lib, ... }:
let
  # A quote or semicolon would end the command early once it is inside a bind.
  commandType = lib.types.strMatching ''[^";[:space:]][^";[:cntrl:]]*'';
  commandsType = lib.types.coercedTo commandType lib.lists.singleton (
    lib.types.nonEmptyListOf commandType
  );

  mkBinds =
    class: _:
    lib.options.mkOption {
      type = lib.types.attrsOf (lib.types.nullOr commandsType);
      default = { };
      example = {
        MOUSE4 = "voicemenu 0 0";
        SPACE = [
          "+jump"
          "+duck"
        ];
        F10 = null;
      };
      description = ''
        Key binds for `${class}`, keyed by the name the game gives the key. A
        list runs its commands in order, and null unbinds the key. A command
        cannot contain quotes or semicolons. Binds in `default` apply to every
        class that does not bind the same key.
      '';
    };
in
{
  options.programs.tf2.mastercomfig.binds = builtins.mapAttrs mkBinds (import ../class-files.nix);
}
