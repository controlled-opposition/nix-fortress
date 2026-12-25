{ pkgs, home }:
pkgs.runCommand "settings-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom/nix-fortress"

  test "$(find sound -type f -o -type l)" = sound/ui/hitsound.wav

  for expected in $(cd ${./settings-expected} && find . -type f); do
    diff "$expected" "${./settings-expected}/$expected"
  done

  touch $out
''
