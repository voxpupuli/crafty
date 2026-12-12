#!/usr/bin/env bash
# Removes the containers and every volume: the CA, the certificates, the
# database and the deployed code. There is no way back from this.
#
# Uses Docker when it is installed and Podman otherwise. To choose, set
# COMPOSE, for example: COMPOSE="podman compose" ./clean.sh
cd "$(dirname "$0")" || exit 1

if [[ -z ${COMPOSE:-} ]]; then
  if command -v docker >/dev/null 2>&1; then
    COMPOSE="docker compose"
  else
    COMPOSE="podman compose"
  fi
fi
read -r -a compose <<<"$COMPOSE"

"${compose[@]}" --profile hdm --profile webhook --profile test down --volumes --remove-orphans
rm -f certs/*/*.pem
