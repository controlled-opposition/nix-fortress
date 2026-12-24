repo=mastercomfig/mastercomfig
target=$(git rev-parse --show-toplevel)/modules/mastercomfig
work=$(mktemp -d)
trap 'rm -r "$work"' EXIT

curl -fsSL "https://api.github.com/repos/$repo/releases/latest" -o "$work/release.json"
version=$(jq -er .tag_name "$work/release.json")
source=https://raw.githubusercontent.com/$repo/$version/config/mastercomfig/cfg/comfig

jq -r '.assets[] | select(.name | endswith(".vpk")) | .name | ltrimstr("mastercomfig-") | rtrimstr(".vpk")' "$work/release.json" >"$work/names"
jq -r '.assets[] | select(.name | endswith(".vpk")) | .digest | ltrimstr("sha256:")' "$work/release.json" |
  xargs nix hash convert --hash-algo sha256 --to sri >"$work/hashes"
paste "$work/names" "$work/hashes" |
  jq -Rn --arg version "$version" '{ $version, hashes: [inputs | split("\t") | { (.[0]): .[1] }] | add }' >"$work/pins.json"

curl -fsSL "$source/define_presets.cfg" "$source/comfig.cfg" |
  grep -oP '^alias \K[a-z0-9_]+=[A-Za-z0-9_.]+' |
  jq -Rn 'reduce (inputs | split("=")) as [$name, $level] ({}; .[$name] += [$level])' >"$work/levels.json"

jq -e '.hashes.base' "$work/pins.json" >/dev/null
jq -e '.preset and .texture_quality' "$work/levels.json" >/dev/null
mv "$work/pins.json" "$target/release.json"
mv "$work/levels.json" "$target/levels.json"
