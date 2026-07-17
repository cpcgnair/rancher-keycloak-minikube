#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env

log "Deleting Minikube profile ${MINIKUBE_PROFILE}"
minikube delete -p "${MINIKUBE_PROFILE}" || true

log "Starting a fresh Minikube cluster"
minikube start \
  -p "${MINIKUBE_PROFILE}" \
  --driver=docker \
  --container-runtime=containerd \
  --cpus="${MINIKUBE_CPUS}" \
  --memory="${MINIKUBE_MEMORY}" \
  --disk-size="${MINIKUBE_DISK}"

set_context
kubectl wait --for=condition=Ready node --all --timeout=5m

log "Enabling ingress addon"
minikube -p "${MINIKUBE_PROFILE}" addons enable ingress
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=10m

compute_hosts
cat > "${ROOT_DIR}/.runtime.env" <<RUNTIME
MINIKUBE_IP=${MINIKUBE_IP}
RANCHER_HOST=${RANCHER_HOST}
KEYCLOAK_HOST=${KEYCLOAK_HOST}
RUNTIME

log "Cluster ready"
printf 'Minikube IP: %s\nRancher host: %s\nKeycloak host: %s\n' "$MINIKUBE_IP" "$RANCHER_HOST" "$KEYCLOAK_HOST"
