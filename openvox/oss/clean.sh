#!/usr/bin/env bash

docker compose --profile openvox --profile hdm --profile webhook --profile test down --volumes --remove-orphans
