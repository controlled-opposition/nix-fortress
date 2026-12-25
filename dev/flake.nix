{
  description = "Development environment for nix-fortress";

  inputs = {
    nix-fortress.url = "path:..";
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nib = {
      url = "github:manic-systems/nib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nib,
      nix-fortress,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      formatter = pkgs.nixfmt-tree;
      nibPackage = nib.packages.${system}.default;
      tools = import ./tools.nix {
        inherit pkgs;
        nib = nibPackage;
      };
      mkHome =
        module:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            nix-fortress.homeModules.default
            module
          ];
        };
      mkTest = test: home: import test { inherit pkgs home; };
      homeConfigurations = {
        test = mkHome ./test-home.nix;
        mastercomfig = mkHome ./mastercomfig-home.nix;
        weapons = mkHome ./weapons-home.nix;
        binds = mkHome ./binds-home.nix;
        settings = mkHome ./settings-home.nix;
        hud = mkHome ./hud-home.nix;
      };
    in
    {
      inherit homeConfigurations;

      formatter.${system} = formatter;

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = builtins.attrValues tools ++ [
          formatter
          nibPackage
          pkgs.ast-grep
          pkgs.just
          pkgs.nixfmt
        ];
      };

      checks.${system} = {
        module = mkTest ./module-test.nix homeConfigurations.test;
        mastercomfig = mkTest ./mastercomfig-test.nix homeConfigurations.mastercomfig;
        weapons = mkTest ./weapons-test.nix homeConfigurations.weapons;
        binds = mkTest ./binds-test.nix homeConfigurations.binds;
        settings = mkTest ./settings-test.nix homeConfigurations.settings;
        hud = mkTest ./hud-test.nix homeConfigurations.hud;

        lint = pkgs.runCommand "check-lint" { nativeBuildInputs = [ tools.strict-nib ]; } ''
          cd ${nix-fortress}
          NIB_EVAL=0 strict-nib --config .nib.toml .
          touch $out
        '';

        flatness = pkgs.runCommand "check-flatness" { nativeBuildInputs = [ tools.flatness ]; } ''
          cd ${nix-fortress}
          flatness
          touch $out
        '';

        formatting = pkgs.runCommand "check-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
          find ${nix-fortress} -name '*.nix' -exec nixfmt --check {} +
          touch $out
        '';
      };
    };
}
