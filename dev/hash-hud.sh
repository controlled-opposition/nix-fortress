# Usage: hash-hud ID OWNER REPO REV. Prints the HUD's entry for `huds.json`.
id=$1 owner=$2 repo=$3 rev=$4
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if ! curl -fsSL --retry 3 "https://github.com/$owner/$repo/archive/$rev.tar.gz" | tar xz --strip-components=1 -C "$work"; then
  echo "$id: download failed, so its entry was not updated" >&2
  exit
fi

# A HUD folder has `info.vdf` at its top. Several at the same level are variants to choose from.
depth=$(find "$work" -name info.vdf -printf '%d\n' | sort -n | sed -n 1p)
mapfile -t found < <(find "$work" -mindepth "${depth:-1}" -maxdepth "${depth:-1}" -name info.vdf -printf '%P\n')
if [[ ${#found[@]} -ne 1 ]]; then
  echo "$id: left out, because it has ${#found[@]} variants" >&2
  exit
fi

# Some HUDs only work in a folder with a certain name, because they load their own files by full path.
# `custom/resource` and `custom/scripts` are not such names, but folders inside a HUD.
folder=$({ grep -rhoIE '#base[[:space:]]+"?(\.\./)+custom/[A-Za-z0-9_-]+/' "$work" || true; } |
  sed -E 's|.*custom/(.*)/|\1|; /^(resource|scripts)$/d' | sort | uniq -c | sort -rn | awk 'NR == 1 { print $2 }')

jq -n \
  --arg id "$id" \
  --arg owner "$owner" \
  --arg repo "$repo" \
  --arg rev "$rev" \
  --arg hash "$(nix hash path "$work")" \
  --arg directory "$(dirname "${found[0]}")" \
  --arg folder "${folder:-$id}" \
  '{ ($id): { $owner, $repo, $rev, $hash, $directory, $folder } }'
