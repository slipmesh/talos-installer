#!/usr/bin/env bash
# `make nft` from a stand-in nftables-pkg in TEST_REGISTRY: the image holds /nft and the notices in
# /licenses, and a package without the notices fails the build.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

registry=${TEST_REGISTRY:?set TEST_REGISTRY to a registry buildx can push to, such as localhost:5000}
arch=$(docker version --format '{{.Server.Arch}}')

fail=0
# check <description> <want> <got>
check() {
  if [ "$2" = "$3" ]; then echo "ok   $1"
  else printf 'FAIL %s\n     want: %s\n     got:  %s\n' "$1" "$2" "$3"; fail=1; fi
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# standin <tag> <with notices: yes|no>: push a package laid out as nftables-pkg's.
standin() {
  rm -rf "$work/pkg" && mkdir -p "$work/pkg/usr/bin" "$work/pkg/usr/local/share/licenses/nftables"
  echo nft > "$work/pkg/usr/bin/nft"
  [ "$2" = yes ] && echo text > "$work/pkg/usr/local/share/licenses/nftables/nftables.LICENSE"
  [ "$2" = no ] && rmdir "$work/pkg/usr/local/share/licenses/nftables"
  printf 'FROM scratch\nCOPY usr /usr\n' | docker buildx build -q --platform="linux/$arch" \
    --tag="$registry/nftables-pkg:$1-$arch" --push -f - "$work/pkg" >/dev/null
}

# nft <tag>: exit status of `make nft` over the stand-in of that tag.
nft() {
  make -s nft -o nftables-pkg TARGET_ARCH="$arch" REGISTRY="$registry" TAG="$1" >"$work/log" 2>&1
  local status=$?
  [ $status -eq 0 ] || tail -15 "$work/log" >&2
  echo $status
}

standin sha-test yes
check "builds" "0" "$(nft sha-test)"
image="$registry/talos-installer/nft:sha-test-$arch"
docker pull -q "$image" >/dev/null
container=$(docker create "$image" /nft)
check "holds /nft and the notices" "licenses/nftables.LICENSE nft" \
  "$(docker export "$container" | tar -t | grep -E '^(nft|licenses/.+)$' | sort | tr '\n' ' ' | sed 's/ $//')"
docker rm -f "$container" >/dev/null

standin sha-bare no
check "a package without the notices fails" "1" "$( [ "$(nft sha-bare 2>/dev/null)" = 0 ] && echo 0 || echo 1)"
exit $fail
