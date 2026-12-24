{ pkgs, nib }:
{
  strict-nib = pkgs.writeShellApplication {
    name = "strict-nib";
    runtimeInputs = [ nib ];
    text = builtins.readFile ./strict-nib.sh;
  };

  flatness = pkgs.writeShellApplication {
    name = "flatness";
    runtimeInputs = [
      pkgs.ast-grep
      pkgs.findutils
      pkgs.gawk
    ];
    text = builtins.readFile ./flatness.sh;
  };
}
