{ pkgs, home }:
pkgs.runCommand "weapons-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom/nix-fortress"

  for expected in $(cd ${./weapons-expected} && find . -type f); do
    diff "$expected" "${./weapons-expected}/$expected"
  done

  cd scripts
  test ! -e tf_weapon_wrench.txt
  test "$(ls | wc -l)" = 65

  cd ../materials/vgui/replay/thumbnails
  test "$(echo *)" = 'cpma_1.vmt cpma_1.vtf crosshair5ol.vmt crosshair5ol.vtf'

  touch $out
''
