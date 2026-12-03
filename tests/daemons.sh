#!/usr/bin/env bash
# `make extension-<name>` for every extension that installs a daemon's service spec, against a
# registry the test runs: a pin and the pkg.yaml that copies from it are built together before a
# release builds them. Each extension carries its daemon's spec under its own name, and the
# entrypoint that spec runs.
set -uo pipefail
cd "$(dirname "$0")/.." || exit

fail=0
# check <description> <want> <got>
check() {
  if [ "$2" = "$3" ]; then echo "ok   $1"
  else printf 'FAIL %s\n     want: %s\n     got:  %s\n' "$1" "$2" "$3"; fail=1; fi
}

[ -n "${TEST_REGISTRY:-}" ] || { echo "skip: no TEST_REGISTRY"; exit 0; }
daemons=$(grep -l 'etc/containers/' extensions/*/pkg.yaml | sed 's|^extensions/\(.*\)/pkg.yaml$|\1|')
[ -n "$daemons" ] || { echo "FAIL no extension installs a service spec"; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for name in $daemons; do
  make -s "extension-$name" TARGET_ARCH=amd64 TAG=test REGISTRY="$TEST_REGISTRY" >"$work/log" 2>&1
  status=$?
  [ $status -eq 0 ] || tail -30 "$work/log" >&2
  check "$name builds" "0" "$status"
  [ $status -eq 0 ] || continue

  mkdir "$work/$name"
  docker pull -q --platform linux/amd64 "$TEST_REGISTRY/$name:test-amd64" >/dev/null
  c=$(docker create --platform linux/amd64 "$TEST_REGISTRY/$name:test-amd64" /none)
  docker export "$c" | tar -xf - -C "$work/$name"
  docker rm "$c" >/dev/null

  rootfs=$work/$name/rootfs/usr/local
  spec=$rootfs/etc/containers/$name.yaml
  check "$name carries the spec of service $name" "$name" "$(sed -n 's/^name: //p' "$spec" 2>/dev/null)"
  entrypoint=$(sed -n 's|^  entrypoint: \./||p' "$spec" 2>/dev/null)
  check "$name carries its entrypoint" "yes" \
    "$([ -n "$entrypoint" ] && [ -x "$rootfs/lib/containers/$name/$entrypoint" ] && echo yes || echo no)"
done
exit $fail
