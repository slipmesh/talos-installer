# Releasing

## Lines and versions

A release is named after the Talos release it builds for, plus a revision: `v1.14.5+sm.1`. The
Talos release is the one `KERNEL_RELEASE` names. The revision starts at 1 for every Talos patch and
counts releases against it. The image carries the same tag with `+` as `-`, since OCI tags cannot
hold a `+`.

The release is also the Talos build's own version, so a node reports it: `talosctl version` and the
node's OS image in `kubectl get node -o wide` show `v1.14.5+sm.1`. Talos compares only the release
before the `+` against the kubelet image and the extensions' constraints. A build without a
`VERSION` reports the Talos release alone.

Stable releases come only from `release-1.X` branches, one per Talos minor; `main` follows the next
minor and releases only its pre-releases, named after the Talos pre-release they build for, such as
`v1.15.0-alpha.2+sm.1`. A change lands on `main` first and is cherry-picked to the release branches
it applies to (`git cherry-pick -x`, then a pull request into `release-1.X`). A line is supported
while upstream ships patches for it.

| Talos line | branch | status |
| --- | --- | --- |
| 1.16 | `main` | pre-releases only |
| 1.15 | `release-1.15` | supported |
| 1.14 | `release-1.14` | supported |

## Cutting a release

1. For a new Talos patch, release talos-kernel for it first, then set `KERNEL_RELEASE` and `PKGS`
   on the release branch through a pull request (see the README, "Bumping").
2. Run Actions, then Release PR, on the release branch with the version, such as `v1.14.5+sm.1`.
   It refuses a version that does not name the Talos release of `KERNEL_RELEASE`.
3. The pull request it opens changes only `CHANGELOG.md`. The push of the merge checks the pins
   again, so it does not wait on this pull request's. Merge it.
4. Only this push builds: the extensions and the installer for both arches, pushed as
   `talos-installer:sha-<commit>` and `talos-installer/extensions/<name>:sha-<commit>`, the imager with
   both arches' kernels as `imager:sha-<commit>`, and the static nft as
   `talos-installer/nft:sha-<commit>`. Once the build succeeds, each is retagged as
   `<version>` by digest, the commit is tagged, and the GitHub Release is created, marked latest
   when it is the newest stable release, and pre-release for an alpha or beta. A failed build leaves
   no tag, so the same version can be released again after the fix. If a later step fails, Re-run
   failed jobs finishes the release while the run's artifacts last, 14 days; a push whose release
   commit is already tagged builds nothing.
5. The first release that publishes an image creates its ghcr package private: set it public in the
   package's settings. Each `talos-installer/extensions/<name>` before a disk image or
   `make release-installer` pulls it; `talos-installer/nft` before an image built elsewhere copies
   from it.

Every other pull request and push checks the pins and runs `tests/` but `tests/daemons.sh`, which
builds the extensions of the daemons without publishing them, and runs only on a pull request that
changes `extensions/`, `pkgs/`, `versions.env` or the `Makefile`.

## Branching a new line

Before the first release for a new Talos minor, branch `release-1.X` from `main` and add it to the
table above. Then tag the branch point on `main` as the next minor's `alpha.0`, for `release-1.15`:

```sh
git tag -a v1.16.0-alpha.0 -m v1.16.0-alpha.0 <branch point>
git push origin v1.16.0-alpha.0
```

The `release-1.X` tags are not reachable from `main`, so without it git-cliff would list everything
that line releases again in `main`'s next section. The tag releases nothing: CI runs on branch
pushes, not tags.

## Withdrawing a broken release

A published release stays: its image is pinned by digest elsewhere, and a deleted tag would be
reused by the next run of the same version.

1. Put a warning at the top of its GitHub Release notes naming the release that replaces it.
2. Fix forward: the fix lands like any other change and is released as the next `+sm.N`.
3. A replacement that `sort -V` ranks below the broken release, such as a return to an older Talos
   patch, does not become latest by itself. Mark it latest with `gh release edit <tag> --latest`.
