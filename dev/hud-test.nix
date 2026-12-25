{ pkgs, home }:
pkgs.runCommand "hud-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom/rebel-hud"

  test -s info.vdf
  test -s resource/ClientScheme.res
  test ! -L resource/ui

  for expected in $(cd ${./hud-expected} && find . -type f); do
    diff "$expected" "${./hud-expected}/$expected"
  done

  touch $out
''
