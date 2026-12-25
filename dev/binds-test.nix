{ pkgs, home }:
pkgs.runCommand "binds-test" { } ''
  cd "${home.activationPackage}/home-files/.local/share/Steam/steamapps/common/Team Fortress 2/tf/custom/nix-fortress"

  test "$(echo cfg/app/*)" = 'cfg/app/addons.cfg cfg/app/autoexec.cfg cfg/app/engineer.cfg cfg/app/game_overrides.cfg cfg/app/spy.cfg'

  for expected in $(cd ${./binds-expected} && find . -type f); do
    diff "$expected" "${./binds-expected}/$expected"
  done

  touch $out
''
