#!/usr/bin/env bash
# tests/modules.sh <extension>: `make extension-<extension>` against a registry the test runs. Every
# module the extension carries is the one in talos-kernel's image, byte for byte, so it loads under
# that kernel's signing key. A module from siderolabs' build would carry a signature this kernel
# refuses, so the signature marker alone proves nothing.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
# check <description> <want> <got>
check() {
  if [ "$2" = "$3" ]; then echo "ok   $1"
  else printf 'FAIL %s\n     want: %s\n     got:  %s\n' "$1" "$2" "$3"; fail=1; fi
}

[ -n "${TEST_REGISTRY:-}" ] || { echo "skip: no TEST_REGISTRY"; exit 0; }
ext=${1:?usage: tests/modules.sh <extension>}
case $ext in
  amdgpu) source=kernel modules="amdgpu.ko amdxcp.ko" ;;
  zfs) source=zfs-pkg modules="spl.ko zfs.ko" ;;
  nvidia-open-gpu-kernel-modules-lts) source=nvidia-pkg modules="nvidia.ko nvidia-uvm.ko" ;;
  *) echo "FAIL no modules listed for extension $ext"; exit 1 ;;
esac
image=$(make -s print-config TARGET_ARCH=amd64 | sed -n "s/^$source *: //p")

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# rootfs <image> <dir>: the image's files.
rootfs() {
  local c
  c=$(docker create --platform linux/amd64 "$1" /none) && docker export "$c" | tar -xf - -C "$2"
  docker rm "$c" >/dev/null
}

make -s "extension-$ext" TARGET_ARCH=amd64 TAG=test REGISTRY="$TEST_REGISTRY" >"$work/log" 2>&1
status=$?
[ $status -eq 0 ] || tail -30 "$work/log" >&2
check "builds" "0" "$status"

mkdir "$work/ext" "$work/source"
docker pull -q --platform linux/amd64 "$TEST_REGISTRY/$ext:test-amd64" >/dev/null 2>&1
rootfs "$TEST_REGISTRY/$ext:test-amd64" "$work/ext" 2>/dev/null
docker pull -q --platform linux/amd64 "$image" >/dev/null
rootfs "$image" "$work/source"

carried=$(cd "$work/ext/rootfs" 2>/dev/null && find usr/lib/modules -name '*.ko')
for m in $modules; do
  check "carries $m" "1" "$(grep -c "/$m\$" <<<"$carried")"
done
for m in $carried; do
  check "$(basename "$m") is talos-kernel's own" \
    "$(sha256sum < "$work/source/$m")" "$(sha256sum < "$work/ext/rootfs/$m")"
done
[ "$ext" != amdgpu ] || check "carries the amdgpu firmware" "yes" \
  "$([ -n "$(ls "$work/ext/rootfs/usr/lib/firmware/amdgpu" 2>/dev/null)" ] && echo yes || echo no)"
check "names itself $ext" "$ext" "$(sed -n 's/^  name: //p' "$work/ext/manifest.yaml" 2>/dev/null)"
exit $fail
