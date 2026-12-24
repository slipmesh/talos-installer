#!/usr/bin/env bash
# tests/modules.sh <arch>: `make extra-extensions` against a registry the test runs. Every module the
# extensions carry is signed with the key of talos-kernel's kernel, the only one that kernel accepts.
# A module from siderolabs' build is signed too, with another key, so the signature marker alone
# proves nothing.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
# check <description> <want> <got>
check() {
  if [ "$2" = "$3" ]; then echo "ok   $1"
  else printf 'FAIL %s\n     want: %s\n     got:  %s\n' "$1" "$2" "$3"; fail=1; fi
}

[ -n "${TEST_REGISTRY:-}" ] || { echo "skip: no TEST_REGISTRY"; exit 0; }
arch=${1:?usage: tests/modules.sh <arch>}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# keys <image>: the signing key of each module in the image, once each.
keys() {
  local c dir
  dir=$(mktemp -d "$work/XXXXXX")
  docker pull -q --platform "linux/$arch" "$1" >/dev/null || return
  c=$(docker create --platform "linux/$arch" "$1" /none) || return
  docker export "$c" | tar -xf - -C "$dir"
  docker rm "$c" >/dev/null
  find "$dir" -name '*.ko' -exec modinfo -F sig_key {} \; | sort -u
}

kernel=$(keys "$(make -s print-config TARGET_ARCH="$arch" | sed -n 's/^kernel *: //p')")
check "talos-kernel signs with one key" "1" "$(grep -c : <<<"$kernel")"

make -s extra-extensions TARGET_ARCH="$arch" TAG=test REGISTRY="$TEST_REGISTRY" >"$work/log" 2>&1
status=$?
[ $status -eq 0 ] || tail -40 "$work/log" >&2
check "the extensions build" "0" "$status"

signed=0
for ext in $(make -s extension-names | jq -r '.[]' | grep -vxE 'amneziawg|mesh|router|firewall'); do
  got=$(keys "$TEST_REGISTRY/$ext:test-$arch") || got="no image"
  # Some extensions are for the other arch only and carry nothing here.
  [ -n "$got" ] || { echo "     $ext has no modules for $arch"; continue; }
  check "$ext is signed for talos-kernel's kernel" "$kernel" "$got"
  signed=$((signed + 1))
done
check "most extensions carry modules" "yes" "$([ $signed -ge 20 ] && echo yes || echo "no, $signed")"
exit $fail
