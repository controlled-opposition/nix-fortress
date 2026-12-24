{
  description = "Declarative Team Fortress 2 configuration for Home Manager";

  outputs =
    _:
    let
      nix-fortress = ./modules/home.nix;
    in
    {
      homeModules = {
        inherit nix-fortress;
        default = nix-fortress;
      };
    };
}
