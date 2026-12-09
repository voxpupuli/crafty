# OpenVox HA Example

This example separates the certificate authority (CA) from catalog compilation and puts the compilers behind a load balancer:

- `ca`: an OpenVox Server that only runs the CA.
- `compiler-001` to `compiler-003`: OpenVox Servers with the CA disabled, which get their certificates from `ca`.
- `openvox-lb`: NGINX, which passes TCP connections on port 8140 through to the compilers.
- `testing`: an agent that requests its certificate from `ca` and its catalog from `openvox-lb`.

NGINX does not terminate TLS, so it needs no certificate of its own.
Agents verify the compiler they reach, which is why every compiler has `openvox-lb` in its `DNS_ALT_NAMES`.

**Note:** This is a starting point, not a production setup as it stands:

- Everything runs on one host, so that host is still a single point of failure.
- There is no OpenVoxDB.
- The CA signs every certificate request automatically.
- The CA port is not published, so only containers on the `crafty-ha` network can request a certificate.

The commands below use Docker. The example also runs with [Podman](#podman).

## Start the OpenVox compose

```shell
docker compose --profile openvox up -d
```

The compilers start once the CA is healthy, and the load balancer starts once the compilers are.

Certificates are kept in named volumes, and the servers read code from the `openvox-code` directory.

NGINX looks up the compilers' addresses when it starts.
A compiler that is recreated, or restarted under Podman, gets a new address, so restart `openvox-lb` afterwards.

## Test an agent

```shell
docker compose --profile test run --rm testing agent -t
```

The output names the compiler that built the catalog:

```text
Notice: Requesting catalog from openvox-lb:8140
Notice: Catalog compiled by compiler-001
```

## Clean up

```shell
./clean.sh
```

This removes the containers and the volumes. It leaves `openvox-code` alone.

## Podman

The example also runs with Podman, rootful or rootless.
Use `podman compose` in place of `docker compose`.
If Docker is installed on the same host, tell the clean-up script which one to use:

```shell
COMPOSE="podman compose" ./clean.sh
```

With `podman-compose` as the compose provider you need a version that has the `--profile` option.
Version 1.0.6, which Ubuntu 24.04 packages, does not.
