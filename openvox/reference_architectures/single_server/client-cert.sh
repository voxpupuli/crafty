#!/usr/bin/env bash
# Issues a client certificate for a service that reads OpenVoxDB and copies it
# to certs/<name>/, which compose.yaml mounts into that service.
#
#   ./client-cert.sh puppetboard
#   ./client-cert.sh hdm
#
# Uses Docker when it is installed and Podman otherwise. To choose, set
# COMPOSE, for example: COMPOSE="podman compose" ./client-cert.sh hdm
set -euo pipefail

name=${1:?Usage: $0 puppetboard|hdm}
cd "$(dirname "$0")"

if [[ ! -d certs/$name ]]; then
  echo "certs/$name does not exist. OpenVoxDB only accepts puppetboard and hdm." >&2
  exit 1
fi

if [[ -z ${COMPOSE:-} ]]; then
  if command -v docker >/dev/null 2>&1; then
    COMPOSE="docker compose"
  else
    COMPOSE="podman compose"
  fi
fi
read -r -a compose <<<"$COMPOSE"

ssl=/etc/puppetlabs/puppet/ssl
from_server() {
  "${compose[@]}" exec -T openvoxserver cat "$1"
}

if ! from_server "$ssl/certs/$name.pem" >/dev/null 2>&1; then
  "${compose[@]}" exec -T openvoxserver puppetserver ca generate --certname "$name"
fi

# The services run under their own user IDs and have to be able to read the
# key, so the files are world-readable and the directory above them is not.
chmod 700 certs
umask 022
from_server "$ssl/certs/ca.pem" >"certs/$name/ca.pem"
from_server "$ssl/certs/$name.pem" >"certs/$name/cert.pem"
from_server "$ssl/private_keys/$name.pem" >"certs/$name/key.pem"

echo "Wrote certs/$name/{ca,cert,key}.pem"
