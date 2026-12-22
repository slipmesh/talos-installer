# AmneziaWG: the `amneziawg` and `mesh` extensions

Two extensions work together:

- `amneziawg` carries the signed kernel module (see [kernel-signing.md](kernel-signing.md)). It
  only loads when machine config asks for it in `machine.kernel.modules`.
- `mesh` carries the `ext-mesh` extension service, which creates and configures the AmneziaWG
  interfaces of the node's mesh links. Without it the module loads and no interface comes up.

The module is GPL-2.0; its license text ships beside it in
`/usr/local/share/licenses/amneziawg/COPYING`, and the package's test fails without it.

The daemon is built in [talos-extensions](https://github.com/slipmesh/talos-extensions), whose
README documents its full config schema and design. It reads its config from machine config, not
from Kubernetes, because a node in a multi-site mesh may only reach the API server through this
overlay.

## Config

Every `interfaces[]` entry is one mesh link, named with `interface_prefix`; a name outside it is
refused. A peer's `allowed_ips` are every address (`0.0.0.0/0`, `::/0`): a routing protocol over the
tunnel provides reachability.

```yaml
interface_prefix: mesh-            # required: what the mesh links' names start with
interfaces:
  - name: mesh-a1b2c3d4            # starts with interface_prefix
    listen_port: 51820
    addresses: ["fe80::a1b2:c3d4/64"]
    private_key: "...this node's own, base64..."
    obfuscation: {jc: 4, jmin: 40, jmax: 70, h1: 1, h2: 2, h3: 3, h4: 4}   # every field optional
    peers:
      - public_key: "...base64..."
        name: node-b                   # display only: the peer_name metric label
        endpoint: {ipv4: 203.0.113.7, port: 51820}  # or ipv6, resolved in it; omit behind NAT
        allowed_ips: ["0.0.0.0/0", "::/0"]
        persistent_keepalive: 25       # seconds; left out, none is sent
metrics:                           # optional; without it nothing listens
  listen: "192.0.2.4:9586"
```

`ext-mesh` never generates or stores a private key; whoever renders machine config supplies every
key.

At start `ext-mesh` removes each `amneziawg` interface whose name starts with `interface_prefix` and
which the config does not name. An `amneziawg` interface of another prefix stays, whoever created
it.

Bind `metrics.listen` to the node's own mesh loopback address. That address exists only inside the
overlay, and kubelet reports it as the node's `InternalIP`, so Prometheus reaches it through node
discovery. Another extension brings the address up, so the socket is bound with `IP_FREEBIND` and
starts answering once it appears. Series are `slipmesh_mesh_*`, labelled `interface`, `peer` and
`peer_name`; private keys and endpoints never appear.

## Machine config

The `ExtensionServiceConfig` must be named `mesh`, and its file must be mounted at exactly
`/etc/talos-extensions/mesh.yaml`, the path `ext-mesh` reads:

```yaml
machine:
  kernel:
    modules:
      - name: amneziawg
  sysctls:
    # Keeps a static address, an interface's IPv6 link-local in particular, across a down/up.
    # ext-mesh creates its interfaces after boot and cannot write /proc/sys itself, so the
    # default template is set instead; the kernel copies it into every new interface.
    net.ipv6.conf.default.keep_addr_on_down: "1"
---
apiVersion: v1alpha1
kind: ExtensionServiceConfig
name: mesh
configFiles:
  - mountPath: /etc/talos-extensions/mesh.yaml
    content: |
      interface_prefix: mesh-
      interfaces:
        - name: mesh-a1b2c3d4
          # ...
```

`talosctl apply-config` with a changed document restarts `ext-mesh` with the new config, no reboot
needed.

## Verifying on a node

- `talosctl -n <node> get extensions`: `amneziawg` and `mesh`.
- `talosctl -n <node> service ext-mesh`: `Running` once converged. It runs with `restart: always`,
  so a failed start retries every 5 s.
- `talosctl -n <node> logs ext-mesh`; with `logToConsole: true` its output is in `dmesg` as well.
- `talosctl -n <node> get links` and `get addresses`: every configured interface.
- `curl http://<mesh loopback>:<port>/metrics`: last handshakes
  (`slipmesh_mesh_peer_last_handshake_seconds`), per-peer traffic.
