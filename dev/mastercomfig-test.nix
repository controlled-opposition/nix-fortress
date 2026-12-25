{ pkgs, home }:
pkgs.runCommand "mastercomfig-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom"

  test -s mastercomfig-base.vpk
  test -s mastercomfig-addon-flat-mouse.vpk
  test -s mastercomfig-addon-no-tutorial.vpk
  test ! -e mastercomfig-addon-lowmem.vpk

  test "$(ls nix-fortress)" = cfg
  test ! -e nix-fortress/cfg/app/autoexec.cfg
  test ! -e nix-fortress/cfg/app/game_overrides.cfg

  cd nix-fortress/cfg
  diff overrides/setup_hook.cfg <(printf 'preset=high')
  diff overrides/modules.cfg <(printf 'fpscap=1000\ngibs=off\nalias ragdolls\nsnapshot_buffer=custom\n')
  diff app/addons.cfg <(printf 'exec addons/flat-mouse.cfg\nexec addons/no-tutorial.cfg\n')
  diff overrides/autoexec.cfg <(printf 'fov_desired 90')

  touch $out
''
