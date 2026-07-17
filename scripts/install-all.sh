#!/usr/bin/env bash
set -Eeuo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
"$DIR/00-prerequisites.sh"
"$DIR/01-reset-minikube.sh"
"$DIR/02-install-cert-manager.sh"
"$DIR/03-install-rancher.sh"
"$DIR/04-install-keycloak.sh"
"$DIR/05-verify.sh"
