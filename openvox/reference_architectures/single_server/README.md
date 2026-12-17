# Single Server Example

This example runs the [Single Server architecture](https://voxpupuli.org/docs/arch_single_server/) in containers on one host.
It has the same components as the `oss` example, set up to be used rather than tried out:

- `openvoxserver`: OpenVox Server with the CA. Certificate requests are signed by hand.
- `openvoxdb` and `postgres`: OpenVoxDB, which only accepts the certificates of the server, Puppetboard and HDM.
- `puppetboard`: the reports and facts in a browser.
- `proxy`: NGINX, which puts TLS in front of Puppetboard, HDM and the webhook.
- `hdm` (profile `hdm`): Hiera Data Manager.
- `webhook` (profile `webhook`): deploys a control repository with r10k when your Git server calls it.

Only the server port (8140) and the proxy ports are published.
The proxy publishes the ports of HDM (3000) and the webhook (4000) as well when their profiles are off, and answers with an error there.
To keep one of them off the network, put the loopback address in front of it in `.env`, for example `HDM_PORT=127.0.0.1:3000`.
OpenVoxDB's port (8081) is published on the host's loopback address.

It is one host, so it is not highly available.
Agents keep applying their last catalog while the server is down, and get no new one until it is back.
Foreman and the monitoring stack from the architecture page are not included.

The commands below use Docker. The example also runs with [Podman](#podman).
Run them on the host itself, in this directory: `compose.yaml` mounts files from it, so a Docker context or a remote Podman connection does not work.

## Prepare

You need a DNS name for the host that the agents can resolve, and a TLS certificate for it.
With the default sizes the containers use about 2 GB of memory.

Copy `.env.example` to `.env` and fill it in:

```shell
cp .env.example .env
chmod 600 .env
```

`SERVER_FQDN` becomes the server's certname.
Changing it later means a new CA and new certificates for every agent.

Put the TLS certificate and its key in `proxy/secrets/` as `cert.pem` and `key.pem`.
This certificate is for browsers and your Git server, so it comes from your own CA or a public one, not from OpenVox.
To try the example without one, create a self-signed certificate:

```shell
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -subj "/CN=openvox.example.com" -addext "subjectAltName=DNS:openvox.example.com" \
  -keyout proxy/secrets/key.pem -out proxy/secrets/cert.pem
```

Puppetboard has no login of its own, so the proxy asks for one.
Create the user:

```shell
printf 'admin:%s\n' "$(openssl passwd -6)" > proxy/secrets/htpasswd
```

## Start

Start the server, PostgreSQL and OpenVoxDB first:

```shell
docker compose up -d openvoxdb
```

OpenVoxDB now waits for its certificate.
Once `openvoxdb` shows up in the list of requests, sign it:

```shell
docker compose exec openvoxserver puppetserver ca list
docker compose exec openvoxserver puppetserver ca sign --certname openvoxdb
```

Puppetboard needs a certificate to read OpenVoxDB.
Create it, then start the rest:

```shell
./client-cert.sh puppetboard
docker compose up -d
```

Puppetboard starts once OpenVoxDB is healthy, which takes about a minute.
It is at `https://<SERVER_FQDN>/`.

## Add an agent

On the node, set `server` in `puppet.conf` to `SERVER_FQDN` and run the agent.
Then sign its request on the server:

```shell
docker compose exec openvoxserver puppetserver ca list
docker compose exec openvoxserver puppetserver ca sign --certname <certname>
```

To sign requests without doing it by hand, use policy-based autosigning as described in [Safer Autosigning](https://voxpupuli.org/blog/2026/12/08/safer_autosign/).
The server image writes `AUTOSIGN` to the `autosign` setting, so it takes the path of a policy executable in the container.
The image does not include the `autosign` gem that the post uses.
Do not set `AUTOSIGN` to `true` or to a list of certnames, for the reasons the post gives.

The `test` profile has an agent in a container, for checking the server without a second host:

```shell
docker compose --profile test run --rm testing
```

It asks for a certificate named `test-agent` and waits until you sign it.

## Deploy code

The server reads its code from the `code` volume, which starts out with an empty `production` environment.
The `webhook` profile fills it from a control repository.
Set `PUPPET_CONTROL_REPO`, `WEBHOOK_USER` and `WEBHOOK_PASSWORD` in `.env`, then start it:

```shell
docker compose --profile webhook up -d
```

It deploys every branch once at start.
After that, point a webhook of your Git server at `https://<SERVER_FQDN>:4000/api/v1/r10k/environment`, with the user and password from `.env`.
Environments that have no branch are removed, including the empty `production`.

For a private repository over SSH, see the comment at the `webhook` service in `compose.yaml`.

## HDM

Set `HDM_SECRET_KEY_BASE` in `.env`, then:

```shell
./client-cert.sh hdm
docker compose --profile hdm up -d
```

HDM is at `https://<SERVER_FQDN>:3000/` and asks you to create its first user, who is an administrator.
Do that right away: until then, anyone who can reach the port can do it.

Once a profile is in use, name it in every later `docker compose up` as well, or set `COMPOSE_PROFILES=hdm,webhook` in `.env`.

## Compilers on other hosts

This server can be the CA and OpenVoxDB host for compilers that run elsewhere.
Set these in `.env`, then run `docker compose up -d`:

- `CA_ALLOW_SUBJECT_ALT_NAMES=true`: the CA signs a compiler's request, which names the load balancer as well.
- `OPENVOXDB_EXTRA_CERTNAMES`: the compilers' certnames, which OpenVoxDB then accepts.
- `OPENVOXDB_PORT=8081`: OpenVoxDB is published on every address of the host.

OpenVoxDB's certificate carries only the name `openvoxdb`, so a compiler has to reach it as `https://openvoxdb:8081`, for example with a hosts entry that points `openvoxdb` at this host.
A compiler that uses another name still compiles catalogs, and the agent run succeeds, but nothing reaches OpenVoxDB.

## Podman

The example also runs with Podman, rootful or rootless.
Use `podman compose` in place of `docker compose`.
If Docker is installed on the same host, tell the scripts which one to use:

```shell
COMPOSE="podman compose" ./client-cert.sh puppetboard
```

Rootless Podman cannot publish port 443 by default, so set `PUPPETBOARD_PORT` in `.env` to a port above 1023.

`podman-compose` 1.5.0, which EPEL 9 packages, does not read `COMPOSE_PROFILES`.
With it, pass `--profile` in every command that names `hdm` or `webhook`, `exec` and `logs` included.

Unlike Docker, Podman does not start the containers again after the host reboots.
Enable the unit that does:

```shell
sudo systemctl enable podman-restart.service
```

For rootless Podman, enable it as the user that owns the containers, and let that user's services start without a login:

```shell
systemctl --user enable podman-restart.service
sudo loginctl enable-linger <USER>
```

After a reboot Puppetboard restarts until OpenVoxDB answers.

## Operations

### Sizing

The images start the server with a 1 GB heap and one JRuby instance, and OpenVoxDB with a 256 MB heap.
`compose.yaml` has the settings as comments at both services.
The [tuning guide](https://docs.openvoxproject.org/openvox-server/latest/tuning_guide.html) explains how to choose the values.

### Environment caching

`OPENVOXSERVER_ENVIRONMENT_TIMEOUT` is `0`, so the server reads the code again for every catalog and picks up a deploy at once.
With many agents, set it to `unlimited` and clear the cache after each deploy, as described in the [server image's README](https://github.com/OpenVoxProject/container-openvoxserver#note-about-environment-caching).

### Backup

The CA cannot be replaced: without it every agent needs a new certificate.
Back up the CA, the server's own certificates and the database:

```shell
docker compose exec -T openvoxserver tar -czf - -C /etc/puppetlabs/puppetserver ca > ca.tar.gz
docker compose exec -T openvoxserver tar -czf - -C /etc/puppetlabs/puppet ssl > ssl.tar.gz
docker compose exec -T postgres pg_dump -U postgres -Fc openvoxdb > openvoxdb.dump
```

If you use HDM, back up its database as well, which holds its users.
Stop HDM for that, so that nothing changes the file while it is copied:

```shell
docker compose --profile hdm stop hdm
docker compose --profile hdm run --rm --no-deps -T --entrypoint tar hdm -czf - -C / db > hdm-db.tar.gz
docker compose --profile hdm start hdm
```

Keep `.env` and `proxy/secrets/` with them.
`ca.tar.gz` holds the CA's private key.

### Restore

On a host with this directory, `.env` and `proxy/secrets/` in place and no volumes yet:

```shell
docker compose run --rm --no-deps -T --entrypoint tar openvoxserver -xzf - -C /etc/puppetlabs/puppetserver < ca.tar.gz
docker compose run --rm --no-deps -T --entrypoint tar openvoxserver -xzf - -C /etc/puppetlabs/puppet < ssl.tar.gz
docker compose up -d postgres
docker compose exec postgres pg_isready -h 127.0.0.1 -U openvoxdb -d openvoxdb
```

Repeat the last command until it reports `accepting connections`.
Then restore the database and start the server and OpenVoxDB:

```shell
docker compose exec -T postgres pg_restore -U postgres -d openvoxdb --clean --if-exists < openvoxdb.dump
docker compose up -d openvoxdb
```

OpenVoxDB's key was not in the backup, so revoke its old certificate.
It then asks for a new one, which you sign as in [Start](#start):

```shell
docker compose exec openvoxserver puppetserver ca clean --certname openvoxdb
```

Run `./client-cert.sh` again for Puppetboard and HDM.
If you use HDM, restore its database before you start it:

```shell
docker compose --profile hdm run --rm --no-deps -T --entrypoint tar hdm -xzf - -C / < hdm-db.tar.gz
```

Then run `docker compose up -d`, with the profiles you use.

### Upgrade

Change the image tags in `compose.yaml`, then:

```shell
docker compose pull
docker compose up -d
```

`9.3.0` is the newest build of that OpenVox Server version.
A tag such as `9.3.0-3` names one build and never changes.
Take a backup first.
A new major version of PostgreSQL cannot read the old data directory: dump the database, remove the `postgres-data` volume and restore the dump.

### Clean up

```shell
./clean.sh
```

This removes the containers and every volume, which includes the CA and the database.
