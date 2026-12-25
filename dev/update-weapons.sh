target=$(git rev-parse --show-toplevel)/modules/mastercomfig/weapons
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

scripts=Content/tf/tf2_misc_dir/scripts
language=Content/tf/resource/tf_english.txt
crosshairs=public/assets/app/crosshairs
names=src/utils/game.ts

fetch() {
  git clone --quiet --depth 1 --filter blob:none --sparse "https://github.com/$1" "$work/$2"
  git -C "$work/$2" sparse-checkout set --no-cone "${@:3}"
}

fetch ReplayCoding/gametracking-tf2 game "$scripts/tf_weapon_*" "$language"
fetch mastercomfig/comfig-app app "$crosshairs" "$names"

python3 -I "$WEAPON_DATA" weapons "$work/game/$scripts" "$work/app/$names" "$work/game/$language" >"$work/weapons.json"
python3 -I "$WEAPON_DATA" crosshairs "$work/app/$crosshairs" "$(git -C "$work/app" rev-parse HEAD)" >"$work/crosshairs.json"

jq -e '.tf_weapon_scattergun.script.TextureData.crosshair' "$work/weapons.json" >/dev/null
jq -e '.images.crosshair5.hash' "$work/crosshairs.json" >/dev/null
mv "$work/weapons.json" "$work/crosshairs.json" "$target"
