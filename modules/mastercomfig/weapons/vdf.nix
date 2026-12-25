let
  render = {
    null = _: _: "";
    string = name: value: ''
      "${name}" "${value}"
    '';
    set = name: value: ''
      "${name}"
      {
      ${toVDF value}}
    '';
  };

  toVDF =
    attrs:
    builtins.concatStringsSep "" (
      builtins.attrValues (
        builtins.mapAttrs (name: value: render.${builtins.typeOf value} name value) attrs
      )
    );
in
toVDF
