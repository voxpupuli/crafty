# Default OpenVox Example

## Start basic OpenVox setup

```shell
docker compose --profile openvox up -d
```

Open OpenVoxView at <http://localhost:5000/>.
It connects to OpenVoxDB over HTTP on the internal Compose network.

## Test an agent

when the openvox-profile is up and healthy, start the test-profile

```shell
docker compose --profile test run --remove-orphans testing agent -t
```

## Start hdm (hiera data manager)

```shell
docker compose --profile hdm up -d
```

then open up: <http://0.0.0.0:3000/>

## cleanup

```shell
./clean.sh
```

This removes the containers and their volumes, including the certificates and the database.

## Generate additional certificates

After the OpenVox stack is running, execute the following command to generate an additional certificate.
It will be put in the openvoxserver-ssl volume, or any other volume you may have mounted for `/etc/puppetlabs/puppet/ssl`.

```bash
docker compose exec openvoxserver puppetserver ca generate --certname openvoxview
```

Output:

```text
Successfully saved private key for openvoxview to /etc/puppetlabs/puppet/ssl/private_keys/openvoxview.pem
Successfully saved public key for openvoxview to /etc/puppetlabs/puppet/ssl/public_keys/openvoxview.pem
Successfully submitted certificate request for openvoxview
Successfully saved certificate for openvoxview to /etc/puppetlabs/puppet/ssl/certs/openvoxview.pem
Certificate for openvoxview was autosigned.
```

One can then mount the openvoxserver-ssl or whatever mount one have to the additional container, which shall use the certs.
But in general this is a bad idea, but for testing this might work.

For OpenVoxView, change `PUPPETDB_PORT` to `8081` and `PUPPETDB_TLS` to `true` in `compose.yaml`.
Uncomment the `PUPPETDB_TLS_CA`, `PUPPETDB_TLS_KEY` and `PUPPETDB_TLS_CERT` variables and the read-only volume mount.
These variables refer to certificate files, not base64 strings.
