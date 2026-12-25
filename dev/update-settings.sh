target=$(git rev-parse --show-toplevel)/modules/settings
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

menu=Content/tf/tf2_misc_dir/cfg/user_default.scr
languages=(Content/hl2/resource/gameui_english.txt Content/tf/resource/tf_english.txt)

git clone --quiet --depth 1 --filter blob:none --sparse https://github.com/ReplayCoding/gametracking-tf2 "$work/game"
git -C "$work/game" sparse-checkout set --no-cone "/$menu" "${languages[@]/#//}"

cd "$work/game"
python3 -I "$SETTINGS_DATA" "$menu" "${languages[@]}" >"$work/settings.json"

jq -e '.cl_autoreload.type == "boolean"' "$work/settings.json" >/dev/null
mv "$work/settings.json" "$target"
