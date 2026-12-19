# CRAFTY - Containerized Resources And Funky Tools (in) YAML

[![Sponsored by betadots GmbH](https://img.shields.io/badge/Sponsored%20by-betadots%20GmbH-blue.svg)](https://www.betadots.de)
[![License](https://img.shields.io/github/license/voxpupuli/crafty.svg)](https://github.com/voxpupuli/crafty/blob/main/LICENSE)

## Crafty Project Overview

To see open issues and things which are in progress, have a look at the following project boards:

- [Vox Pupuli Container Overview](https://github.com/orgs/voxpupuli/projects/8/views/1)
- [OpenVoxProject Container Overview](https://github.com/orgs/OpenVoxProject/projects/4/views/1)

This will give you an idea what is planned and what is currently worked on.

## Examples

### ha

In the [openvox/ha](openvox/ha) example, we have established a robust infrastructure consisting of a Certificate Authority (CA) server and three OpenVox compile servers. To ensure high availability and efficient distribution of workloads, we've incorporated a NGINX load balancer. Additionally, there's a dedicated test node for thorough testing and validation.

For a comprehensive understanding of our setup, please refer to the detailed information provided in the dedicated [README.md](openvox/ha/README.md).

### minimal

In the [openvox/minimal](openvox/minimal) example we bundle openvox-server, openvoxdb and postgres together.

For a comprehensive understanding of our setup, please refer to the detailed information provided in the dedicated [README.md](openvox/minimal/README.md).

### oss

In the [openvox/oss](openvox/oss) example we bundle OpenVox Server, OpenVoxDB, PostgreSQL and Puppetboard together.
Optional profiles add HDM, an r10k webhook and a test agent.

We use the images from

- [openvoxproject/openvoxserver](https://github.com/openvoxproject/container-openvoxserver)
- [openvoxproject/openvoxdb](https://github.com/openvoxproject/container-openvoxdb)
- [openvoxproject/puppetboard](https://github.com/voxpupuli/puppetboard)
- PostgreSQL 19 Alpine
- [betadots/hdm](https://github.com/betadots/hdm)
- [voxpupuli/r10k-webhook](https://github.com/voxpupuli/container-r10k-webhook)
- [openvoxproject/openvoxagent](https://github.com/OpenVoxProject/container-openvoxagent)

For a comprehensive understanding of our setup, please refer to the detailed information provided in the dedicated [README.md](openvox/oss/README.md).

### r10k

The [openvox/r10k](openvox/r10k) example starts a CA server and three OpenVox compile servers.
A separate r10k container deploys Puppet code from a Git repository into the compilers' shared code volume.

### standalone_server

In the [openvox/standalone_server](openvox/standalone_server) example a openvox-server instance is started.
For the ones who only want to run a standalone openvox-server without openvoxdb.
Mainly used for testing `openvoxproject/openvoxserver` builds.

### standalone_db

In the [openvox/standalone_db](openvox/standalone_db) example an OpenVoxDB and PostgreSQL instance are started.
This setup runs OpenVoxDB without OpenVox Server or any additional components.

### iac-with-observability

In the [openvox/iac-with-oberservability](openvox/iac-with-oberservability) example we demonstrate infrastructure as code with an observability stack.
The setup combines OpenVox, VictoriaMetrics, vmagent, Caddy, and Grafana.

### systemd

The [openvox/systemd](openvox/systemd/README.md) examples use Podman Quadlets to manage containers through systemd:

- [Minimal setup](openvox/systemd/minimal/README.md) with OpenVox Server, OpenVoxDB and PostgreSQL.
- [Standalone server](openvox/systemd/standalone_server/README.md) with OpenVox Server only.

## Kubernetes

For a Helm-Chart using these containers have a look at: [openvoxproject/openvox-helm-chart](https://github.com/OpenVoxProject/openvox-helm-chart)

## How to release a container

see [RELEASE.md](RELEASE.md)

## Contributing

see [CONTRIBUTING.md](CONTRIBUTING.md)
