target=$(git rev-parse --show-toplevel)/modules/hud/huds.json
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git clone --quiet --depth 1 https://github.com/mastercomfig/hud-db "$work/db"

jq -n '[
  inputs
  | select(.repo | startswith("https://github.com/"))
  | { id: (input_filename | split("/")[-1] | rtrimstr(".json")), path: (.repo | split("/")), rev: .hash }
  | { (.id): { owner: .path[3], repo: (.path[4] | rtrimstr(".git")), rev } }
] | add' "$work"/db/hud-data/*.json >"$work/wanted.json"

# Only downloads the HUDs that changed.
jq -r --slurpfile old "$target" '
  to_entries[]
  | select(.value.rev != $old[0][.key].rev)
  | "\(.key) \(.value.owner) \(.value.repo) \(.value.rev)"
' "$work/wanted.json" >"$work/changed"
xargs -r -P 12 -L 1 hash-hud <"$work/changed" >"$work/new.json"

jq -S -n --slurpfile old "$target" --slurpfile wanted "$work/wanted.json" '
  reduce inputs as $hud ($old[0]; . + $hud)
  | with_entries(select(.key | in($wanted[0])))
' "$work/new.json" >"$work/huds.json"

jq -e '.budhud.hash' "$work/huds.json" >/dev/null
mv "$work/huds.json" "$target"
