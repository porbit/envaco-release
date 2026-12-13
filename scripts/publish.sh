#!/usr/bin/env bash
set -euo pipefail
# Publish from the Envaco source checkout to the adjacent release checkout.
release_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
source_dir="${ENVACO_SOURCE:-$(dirname "$release_dir")/envaco}"
key="${UIM_RELEASE_KEY:-/Volumes/Demo/dev/app-config/envaco/uim-signing/production.secret}"
base="https://raw.githubusercontent.com/porbit/envaco-release/main"
if [[ $# -gt 1 ]]; then echo "Usage: $0 [module-id]" >&2; exit 2; fi
[[ -f "$source_dir/uim-app.json" && -f "$source_dir/keys/production.pub" && -f "$key" ]] || { echo 'Missing Envaco source, public key, or production signer; see README.' >&2; exit 1; }
[[ "$(git -C "$release_dir" remote get-url origin)" == *github.com/porbit/envaco-release* ]] || { echo 'Unexpected release remote.' >&2; exit 1; }
[[ "$(git -C "$release_dir" branch --show-current)" == main ]] || { echo 'Release checkout must be on main.' >&2; exit 1; }
[[ -z "$(git -C "$release_dir" status --porcelain --untracked-files=normal)" ]] || { echo 'Release checkout has uncommitted changes; preserve and resolve them before publishing.' >&2; exit 1; }
git -C "$release_dir" fetch origin main
git -C "$release_dir" merge --ff-only origin/main
args=(app release --key "$key" --pubkey "$source_dir/keys/production.pub" --base-url "$base" --out "$release_dir" --expires-in-days 365)
if [[ $# == 1 ]]; then args+=(--module "$1"); fi
(cd "$source_dir" && uim "${args[@]}" --dry-run && uim "${args[@]}")
# Stage only release artifacts, never arbitrary files or credentials.
git -C "$release_dir" add -- .sequence-production apps.json index-production.json entries/ ':(glob)*.uim'
if git -C "$release_dir" diff --cached --quiet; then echo 'No release changes.'; exit 0; fi
git -C "$release_dir" diff --cached --stat
git -C "$release_dir" commit -m 'Publish Envaco modules'
git -C "$release_dir" push origin main
echo 'Published. Verify the raw HTTPS index after the push.'
