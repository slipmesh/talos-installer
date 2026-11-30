# The static nft that nftables-pkg builds, with its licence and source notices, for an image that
# runs nft: COPY --from it /nft and /licenses. COPY only, so neither platform needs emulation.
ARG NFTABLES_PKG
FROM ${NFTABLES_PKG} AS pkg

FROM scratch
LABEL org.opencontainers.image.source=https://github.com/slipmesh/talos-installer
COPY --from=pkg /usr/bin/nft /nft
COPY --from=pkg /usr/local/share/licenses/nftables/ /licenses/
