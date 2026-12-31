# Changelog

All notable changes to this project will be documented in this file.

This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and follows [Semantic Versioning](https://semver.org/).

## [1.15.0+sm.3] - 2026-12-31

### Fixed 🐛

- Take the kernel with the fixes for CVE-2026-157840 (#132)

## [1.15.0+sm.2] - 2026-12-25

### Added ✨

- Publish every siderolabs extension of kernel modules (#126)

### Build system 🛠️

- Update docker.io/library/ubuntu:26.04 docker digest to a8417de (release-1.15) (#124)

### CI/CD ⚙️

- Pin actions/checkout by commit (#118)

## [1.15.0+sm.1] - 2026-12-23

### Added ✨

- Publish the zfs and NVIDIA open modules as extensions (#115)

### Build system 🛠️

- Update BIRD to v3.4.1 (#111)
- Update bird_exporter to v1.7.3 (#112)
- Build against Talos v1.15.0 (#114)

## [1.15.0-rc.0+sm.7] - 2026-12-22

### Breaking changes 💥

- Take the daemons from talos-extensions v1.15.0-rc.0+sm.5 (#109)

### Documentation 📚

- Write the release-installer example with placeholders (#106)
- Show a mesh peer's endpoint by family and its allowed ips (#108)

## [1.15.0-rc.0+sm.6] - 2026-12-22

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-rc.0+sm.4 (#101)

### CI/CD ⚙️

- Call the shared workflows from SvarogLab/.github v4.1.1 (#100)

### Documentation 📚

- Name the talos generator slipmesh-talos (#102)

## [1.15.0-rc.0+sm.5] - 2026-12-21

### Breaking changes 💥

- Publish the extensions under talos-installer/extensions and drop the amdgpu installer (#98)

## [1.15.0-rc.0+sm.4] - 2026-12-18

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-rc.0+sm.3 (#96)

## [1.15.0-rc.0+sm.3] - 2026-12-17

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-rc.0+sm.2 (#94)

## [1.15.0-rc.0+sm.2] - 2026-12-16

### Breaking changes 💥

- Take the daemons from talos-extensions v1.15.0-rc.0+sm.1 (#92)

## [1.15.0-rc.0+sm.1] - 2026-12-10

### Build system 🛠️

- Build the installer for talos v1.15.0-rc.0 (#89)

## [1.15.0-beta.0+sm.11] - 2026-12-07

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-beta.0+sm.13 (#85)

### CI/CD ⚙️

- Move the shared workflows to v4.0.3 (#84)

## [1.15.0-beta.0+sm.10] - 2026-12-04

### Breaking changes 💥

- Take the daemons from talos-extensions v1.15.0-beta.0+sm.12 (#82)

## [1.15.0-beta.0+sm.9] - 2026-12-03

### Breaking changes 💥

- Rename the awg and nftables extensions to mesh and firewall (#80)

### Build system 🛠️

- Keep musl's COPYRIGHT in the repository instead of downloading it (#79)

### CI/CD ⚙️

- Build the daemon extensions on pull requests that change their packaging (#78)

## [1.15.0-beta.0+sm.8] - 2026-12-03

### Breaking changes 💥

- Take the daemons from talos-extensions v1.15.0-beta.0+sm.9 (#76)

### Documentation 📚

- Drop bypass and road-warrior interfaces from the awg and router docs (#75)

## [1.15.0-beta.0+sm.7] - 2026-11-30

### Added ✨

- Publish the static nft as talos-installer/nft (#71)

## [1.15.0-beta.0+sm.6] - 2026-11-30

### Breaking changes 💥

- Take the daemons from talos-extensions v1.15.0-beta.0+sm.8 (#72)

### Documentation 📚

- Give the awg config its interface prefix (#70)

## [1.15.0-beta.0+sm.5] - 2026-11-27

### Build system 🛠️

- Raise the minor version for a breaking change before 1.0 (#60)
- Take the daemons from talos-extensions v1.15.0-beta.0+sm.7 (#68)

### CI/CD ⚙️

- Open the release PR as the organisation's ci app (#58)
- Move the shared workflows to v4.0.2 (#61)

### Fixed 🐛

- Build talos without the deleted dp-mocking module (#67)

## [1.15.0-beta.0+sm.4] - 2026-11-17

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-beta.0+sm.4 (#54)

### Miscellaneous 🧹

- Put breaking changes in a changelog section of their own (#53)

## [1.15.0-beta.0+sm.3] - 2026-11-13

### Added ✨

- Publish an installer variant with the amdgpu extension (#44)

### Build system 🛠️

- Take talos-kernel v1.15.0-beta.0+sm.2 (#50)

## [1.15.0-beta.0+sm.2] - 2026-11-11

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-alpha.2+sm.6 (#47)

## [1.15.0-beta.0+sm.1] - 2026-11-11

### Build system 🛠️

- Build the installer for talos v1.15.0-beta.0 (#45)

## [1.15.0-alpha.2+sm.5] - 2026-11-10

### Added ✨

- Report the release as the nodes' talos version (#41)

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-alpha.2+sm.5 (#42)

## [1.15.0-alpha.2+sm.4] - 2026-11-10

### Added ✨

- Publish an imager with the slipmesh kernel alongside the installer (#38)

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-alpha.2+sm.4 (#39)

## [1.15.0-alpha.2+sm.3] - 2026-11-09

### Build system 🛠️

- Take the daemons from talos-extensions v1.15.0-alpha.2+sm.3 (#36)

### Miscellaneous 🧹

- Name slipmesh contributors as the copyright holder in LICENSE-MIT (#35)

## [1.15.0-alpha.2+sm.2] - 2026-11-08

### Fixed 🐛

- Carry the daemons' license notices onto the node (#33)

## [1.15.0-alpha.2+sm.1] - 2026-11-07

### Build system 🛠️

- Take the daemons from talos-extensions v1.14.5+sm.2 (#27)
- Move to Talos v1.15.0-alpha.2 (#31)

### CI/CD ⚙️

- Build only the merged release PR, through the v2 shared workflows (#13)
- Mark the newest stable release latest, through slipmesh/.github@v2.1 (#14)
- Promote before tagging, through slipmesh/.github@v2.2 (#17)
- Call the shared workflows at slipmesh/.github@v2.3 (#19)
- Call the shared workflows at slipmesh/.github@v2.4 (#25)

### Documentation 📚

- Tag alpha.0 when branching a line, and how to withdraw a broken release (#16)

### Fixed 🐛

- Keep this build's variables out of the Talos build (#10)
- Raise machined's network event history to 100k events (#22)

## [1.15.0-alpha.0] - 2026-10-28

### Added ✨

- Build the awg, router and nftables extensions here (#5)
- Build against Talos v1.14.5 (#8)

### CI/CD ⚙️

- Release from release-* branches, named after the Talos release (#6)
- Skip the build for Markdown-only changes (#7)

### Documentation 📚

- Say what the base image does not supply

### Fixed 🐛

- Take the base from installer-base, not installer

### Miscellaneous 🧹

- Bump talos to v1.14.0
- Bump talos to v1.14.2
- Build against Talos v1.14.4

## [0.1.1] - 2026-08-27

### CI/CD ⚙️

- Build each arch on a runner of its own architecture

### Documentation 📚

- Address the reader who cloned one repository, not five
- State the facts, drop how they were found
- State the facts, drop how they were found

### Miscellaneous 🧹

- Bump to Talos 1.13.9
- Add the standard markdownlint config, fix what it found
- Move markdownlint config to the cli2 file

## [0.1.0] - 2026-08-18

### Added ✨

- Initial commit: generic kernel+N-extensions installer assembly

### CI/CD ⚙️

- Migrate to ghcr.io/slipmesh, add license files and workflow_dispatch release CI

### Documentation 📚

- Document the fifth repo (talos-nftables-extension) in the split pipeline
- Fix example extension tag to match awg-extension's +talosX.Y.Z suffix

### Fixed 🐛

- Fix push/push-manifest: read the built tag back, don't recompute BUILD_SLUG
- Fix installer bake: drop :z from the base-oci bind mount
- EXTENSIONS must be arch-less base refs, not pre-suffixed

### Miscellaneous 🧹

- Add cliff.toml for changelog generation, update usage examples
