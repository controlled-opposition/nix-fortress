{ pkgs, home }:
pkgs.runCommand "module-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom"

  grep -qx 'fov_desired 90' nix-fortress/cfg/autoexec.cfg
  grep -qx 'cl_autoreload 1' nix-fortress/cfg/overrides/autoexec.cfg
  grep -qx vpk '# spaced mod.vpk'
  grep -qx scheme test-hud/resource/clientscheme.res

  test ! -L test-hud
  test ! -L test-hud/resource

  touch $out
''
