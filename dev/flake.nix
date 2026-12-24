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
      lintTools = import ./lint-tools.nix {
        inherit pkgs;
        nib = nibPackage;
      };
      home = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          nix-fortress.homeModules.default
          ./test-home.nix
        ];
      };
    in
    {
      homeConfigurations.test = home;

      formatter.${system} = formatter;

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [
          formatter
          lintTools.flatness
          lintTools.strict-nib
          nibPackage
          pkgs.ast-grep
          pkgs.just
          pkgs.nixfmt
        ];
      };

      checks.${system} = {
        module = import ./module-test.nix { inherit pkgs home; };

        lint = pkgs.runCommand "check-lint" { nativeBuildInputs = [ lintTools.strict-nib ]; } ''
          cd ${nix-fortress}
          NIB_EVAL=0 strict-nib --config .nib.toml .
          touch $out
        '';

        flatness = pkgs.runCommand "check-flatness" { nativeBuildInputs = [ lintTools.flatness ]; } ''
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
