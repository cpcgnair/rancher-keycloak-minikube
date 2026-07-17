#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"

for cmd in brew docker minikube kubectl helm envsubst openssl; do require "$cmd"; done

docker info >/dev/null 2>&1 || fail "Docker Desktop is not running."

log "Tool versions"
docker --version
minikube version
kubectl version --client
helm version --short

echo "Prerequisites look good."
