#!/usr/bin/env bash
set -euo pipefail
# Publish signed Envaco modules from the source checkout to this release repository.
#   ./scripts/publish.sh                      every module
#   ./scripts/publish.sh <module-id>          one module
# Installed apps (1.1.0+) download only com.porbit.envaco.course.* modules; others are
# published for the record and reach devices with a new App Store version.
release_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
source_dir="${ENVACO_SOURCE:-$(dirname "$release_dir")/envaco}"
key="${UIM_RELEASE_KEY:-/Volumes/Demo/dev/app-config/envaco/uim-signing/production.secret}"
base="https://porbit.github.io/envaco-release"
if [[ $# -gt 1 ]]; then echo "Usage: $0 [module-id]" >&2; exit 2; fi
[[ -f "$source_dir/uim-app.json" && -f "$source_dir/keys/production.pub" && -f "$key" ]] || { echo 'Missing Envaco source, public key, or production signer; see README.' >&2; exit 1; }
[[ "$(git -C "$release_dir" remote get-url origin)" == *github.com/porbit/envaco-release* ]] || { echo 'Unexpected release remote.' >&2; exit 1; }
[[ "$(git -C "$release_dir" branch --show-current)" == main ]] || { echo 'Release checkout must be on main.' >&2; exit 1; }
[[ -z "$(git -C "$release_dir" status --porcelain --untracked-files=normal)" ]] || { echo 'Release checkout has uncommitted changes; preserve and resolve them before publishing.' >&2; exit 1; }
git -C "$release_dir" fetch origin main
git -C "$release_dir" merge --ff-only origin/main
# Released artifacts are immutable: remember their digests and refuse any change.
before="$(cd "$release_dir" && shasum -a 256 ./*.uim 2>/dev/null | sort || true)"
args=(app release --key "$key" --pubkey "$source_dir/keys/production.pub" --base-url "$base" --out "$release_dir" --expires-in-days 365)
if [[ $# == 1 ]]; then args+=(--module "$1"); fi
(cd "$source_dir" && uim "${args[@]}" --dry-run && uim "${args[@]}")
after="$(cd "$release_dir" && shasum -a 256 ./*.uim | sort)"
changed="$(comm -23 <(echo "$before") <(echo "$after") | grep -v '^$' || true)"
[[ -z "$changed" ]] || { echo "Released artifact changed, aborting (restore with git checkout): $changed" >&2; exit 1; }
uim index verify --pubkey "$source_dir/keys/production.pub" "$release_dir/index-production.json" >/dev/null
python3 "$release_dir/scripts/render_listing.py" "$release_dir"
git -C "$release_dir" add -- .sequence-production apps.json index-production.json index.html entries/ ':(glob)*.uim'
if git -C "$release_dir" diff --cached --quiet; then echo 'No release changes.'; exit 0; fi
git -C "$release_dir" diff --cached --stat
git -C "$release_dir" commit -m 'Publish Envaco modules'
git -C "$release_dir" push origin main
echo "Published. Apps read $base/index-production.json (GitHub Pages updates within a few minutes)."
