{ pkgs, home }:
pkgs.runCommand "module-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom"

  test "$(cat nix-fortress/cfg/autoexec.cfg)" = $'fov_desired "80"\n\nfov_desired 90'
  grep -qx 'cl_autoreload 1' nix-fortress/cfg/overrides/autoexec.cfg
  grep -qx vpk '# spaced mod.vpk'
  grep -qx scheme test-hud/resource/clientscheme.res

  grep -qx unlisted 'unlisted hud/info.vdf'

  test ! -L test-hud
  test ! -L test-hud/resource

  touch $out
''
