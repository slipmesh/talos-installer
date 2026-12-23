# talos-installer

Builds the slipmesh Talos system extensions and bakes them, with a signed kernel, into a Talos
installer image that nodes upgrade to:

| extension | carries | docs |
| --- | --- | --- |
| `amneziawg` | the AmneziaWG kernel module, signed in talos-kernel | [mesh.md](docs/mesh.md) |
| `mesh` | `ext-mesh`, which brings up the AmneziaWG interfaces | [mesh.md](docs/mesh.md) |
| `router` | `ext-router` with a static BIRD and bird_exporter | [router.md](docs/router.md) |
| `firewall` | the nftables ruleset service with a static `nft` | [firewall.md](docs/firewall.md) |

A release also publishes extensions for hardware the installer does not drive, which it does not
bake in:

| extension | carries | for |
| --- | --- | --- |
| `amdgpu` | the amdgpu and amdxcp modules from talos-kernel's kernel, and the amdgpu firmware of the Talos release's linux-firmware | hosts with an AMD GPU, integrated ones included |
| `zfs` | the zfs and spl modules of talos-kernel's `zfs-pkg`, the ZFS utilities and the service that imports the pools | hosts with ZFS pools |
| `nvidia-open-gpu-kernel-modules-lts` | NVIDIA's open modules of the LTS driver, from talos-kernel, `nvidia-uvm` for CUDA included | hosts with an NVIDIA GPU, Turing or newer |

The NVIDIA modules need the driver's userspace of the same version, which siderolabs publishes as
`ghcr.io/siderolabs/nvidia-container-toolkit-lts:<driver version>`. Which modules to load and how to
run CUDA is in the READMEs of upstream's
[zfs](https://github.com/siderolabs/extensions/tree/main/storage/zfs) and
[nvidia-container-toolkit](https://github.com/siderolabs/extensions/tree/main/nvidia-gpu/nvidia-container-toolkit).

Every extension of a release is published for both arches as
`ghcr.io/slipmesh/talos-installer/extensions/<name>:<release tag, + as ->`. A host that needs one
takes an installer baked from the release with it, see "An installer with more extensions" below.

The inputs come by pin from two other repositories, built there and never rebuilt here:

- [talos-kernel](https://github.com/slipmesh/talos-kernel): the signed kernel and the
  `amneziawg-pkg` module package, named by `KERNEL_RELEASE`. See
  [kernel-signing.md](docs/kernel-signing.md) for how both reach the installer untouched.
- [talos-extensions](https://github.com/slipmesh/talos-extensions): the `mesh`, `router` and
  `firewall` daemons with their extension-service specs, in the image `DAEMONS_IMAGE` pins by
  digest.

The extensions are built with siderolabs/extensions' own bldr pipeline, at the tag of the Talos
release `KERNEL_RELEASE` names; the installer is baked by the stock siderolabs imager of that
release. Talos' own initramfs, with machined, is built from that release's source, so that a
node reports the release as its version (see [RELEASING.md](docs/RELEASING.md)). A fix Talos does
not carry yet goes in as `talos/<name>.patch`, applied to that source.

## Layout

```text
versions.env        every pin: kernel release, daemons image, pkgs, nftables, BIRD, registry
extensions/<name>/  overlaid onto the siderolabs/extensions checkout; router-bird and
                    router-bird-exporter are build stages of router
pkgs/nftables-pkg/  overlaid onto the siderolabs/pkgs checkout, builds the static nft
nft/Dockerfile      the static nft and its notices alone, for other images
talos/*.patch       applied to the siderolabs/talos checkout the initramfs is built from, if any
imager/Dockerfile   the stock imager with this release's kernels, for first-install disk images
extensions/{drm/amdgpu,storage/zfs,nvidia-gpu/nvidia-modules/lts}/
                    upstream's extensions with talos-kernel's modules
tests/              the imager image, the Talos build's tag, the module and daemon extensions and
                    the nft image; CI runs them, daemons.sh only on a pull request that changes
                    the packaging
docs/               per extension, and how the signed kernel gets in
build/              (gitignored) the checkouts and the imager output
```

## Building

Needs Docker with `docker buildx`. Builds work on one `TARGET_ARCH` at a time; on a host of the
other arch, buildx emulates it under QEMU.

```sh
make print-config TARGET_ARCH=amd64   # resolved pins and image names
make check-pins                       # pins agree with KERNEL_RELEASE and its Talos release
make extensions TARGET_ARCH=amd64     # build and push the extensions, the extra ones too
make installer push TARGET_ARCH=amd64 # bake and push this arch's installer
make nft TARGET_ARCH=amd64            # build and push the image of the static nft
make manifest                         # combine both arches into the tags nodes pull
make imager                           # publish the imager with both arches' kernels from
                                      # build/kernels (vmlinuz-<arch>, initramfs-<arch>.xz)
tests/imager.sh                       # check make imager with stand-in kernels
TEST_REGISTRY=localhost:5000 tests/modules.sh zfs # build an extension of modules, compare them
TEST_REGISTRY=localhost:5000 tests/nft.sh # build the nft image from a stand-in package
TEST_REGISTRY=localhost:5000 tests/daemons.sh # build the extensions of DAEMONS_IMAGE's daemons
```

Images go to `REGISTRY` (default `ghcr.io/slipmesh`) and are tagged `TAG`, by default
`sha-<HEAD commit>`, per arch as `<TAG>-<arch>`. The imager pulls the extensions without the
host's registry credentials, so they must be pullable anonymously from `REGISTRY`. A local
registry works:

```sh
docker run -d -p 5000:5000 registry:3
make extensions installer push TARGET_ARCH=amd64 REGISTRY=localhost:5000
```

`make publish PUBLISH_REGISTRY=...` copies one arch's extensions, installer and nft from
`REGISTRY` to another registry, the extensions under `talos-installer/extensions/`.

## An installer with more extensions

`make release-installer` bakes the installer of a published release with more of its extensions,
from a checkout of that release's tag. It boots the release's kernel and initramfs, taken from the
release's imager, and pulls every extension from ghcr.io, so it builds nothing else:

```sh
git checkout <release tag>
make release-installer push TARGET_ARCH=amd64 VERSION=<release tag> EXTRA=amdgpu \
  INSTALLER_IMAGE=registry.example/talos-installer/amdgpu:<release tag, + as ->
```

`EXTRA` names the extensions on top of the installer's own, `EXTRA_IMAGES` ones from elsewhere by
image, such as the NVIDIA userspace, and `INSTALLER_IMAGE` the result.

## CI and releases

Pull requests and pushes check the pins and run `tests/` but `tests/daemons.sh`. That one, which
builds the extensions of the daemons without publishing them, runs only on a pull request that
changes `extensions/`, `pkgs/`, `versions.env` or the `Makefile`. Nothing else is built until the
push of a merged release PR, which builds the extensions and the installer for both arches, each
on a runner of its own arch, against a registry local to the job, publishes them to ghcr.io as
`sha-<commit>`, merges each into a multi-arch `ghcr.io/slipmesh/talos-installer:sha-<commit>` and
`ghcr.io/slipmesh/talos-installer/extensions/<name>:sha-<commit>`,
publishes the imager with both arches' kernels as `ghcr.io/slipmesh/imager:sha-<commit>` and the
static nft as `ghcr.io/slipmesh/talos-installer/nft:sha-<commit>` ([docs/firewall.md](docs/firewall.md)),
then retags them all as the release and tags the commit. See
[RELEASING.md](docs/RELEASING.md). Then, per node:

```sh
talosctl -n <node> upgrade --image ghcr.io/slipmesh/talos-installer:<release tag, + as ->
```

## Bumping

Renovate opens the pull requests for BIRD, `bird_exporter` and the images they are built in, and for
a new version of nftables, libnftnl or libmnl, whose hashes are set by hand.

- **Talos patch:** release talos-kernel for it, then set `KERNEL_RELEASE` to that release. `AWG_REF`
  and `PKGS` follow: `make check-pins` names the values it expects. Every `talos/*.patch` has to
  apply to the new release, `make checkout-talos` fails otherwise; drop a patch once the release
  carries the fix.
- **Daemons:** set `DAEMONS_IMAGE` to a newer `ghcr.io/slipmesh/talos-extensions` tag with its
  digest, from `docker buildx imagetools inspect <image>:<tag>`.
- **nftables, libnftnl, libmnl:** set the version, run `make hashes`, paste the values back.
- **musl:** follows the tools image `PKGS` selects: set `MUSL_VERSION` and replace
  `pkgs/nftables-pkg/musl.COPYRIGHT` with that release's `COPYRIGHT`.
- **BIRD:** set `BIRD_REV` and `BIRD_COMMIT`, the commit that tag names upstream.

## Verifying a build

Every extension's bldr test runs siderolabs' `extensions-validator` on it, and the amneziawg,
nftables-pkg and router-bird stages test their own output: module signatures, a static `nft`
with its license texts, BIRD's own `make check`. Before building Talos, `installer` runs
`make check-talos-build`: the talos Makefile must build with the release as `TAG` and siderolabs'
registry, which it bakes into machined. A build that completes has passed them all.

On a node, after `talosctl upgrade`, see the checks in
[kernel-signing.md](docs/kernel-signing.md#verifying-on-a-node) and each extension's doc.

## License

This repository's own code is MIT or Apache-2.0. The images it builds also distribute the
third-party software listed in each extension's doc, with its license texts inside the image.
