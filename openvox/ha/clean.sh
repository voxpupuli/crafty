#!/usr/bin/env bash

# Uses Docker when it is installed and Podman otherwise. To choose, set
# COMPOSE, for example: COMPOSE="podman compose" ./clean.sh
if [[ -z ${COMPOSE:-} ]]; then
  if command -v docker >/dev/null 2>&1; then
    COMPOSE="docker compose"
  else
    COMPOSE="podman compose"
  fi
fi
read -r -a compose <<<"$COMPOSE"

"${compose[@]}" --profile openvox --profile test down --volumes

rm -fr server-data
