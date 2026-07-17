#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env
set_context

OUT="${ROOT_DIR}/diagnostics-$(date +%Y%m%d-%H%M%S).log"
{
  minikube -p "${MINIKUBE_PROFILE}" status || true
  kubectl get nodes -o wide || true
  kubectl get pods -A -o wide || true
  kubectl get ingress -A || true
  kubectl get events -A --sort-by=.lastTimestamp || true
  echo '--- Rancher logs ---'
  kubectl logs -n cattle-system deployment/rancher --tail=300 || true
  echo '--- Keycloak logs ---'
  kubectl logs -n keycloak deployment/keycloak --tail=300 || true
  echo '--- PostgreSQL logs ---'
  kubectl logs -n keycloak deployment/keycloak-postgres --tail=200 || true
  echo '--- Ingress logs ---'
  kubectl logs -n ingress-nginx deployment/ingress-nginx-controller --tail=300 || true
} | tee "$OUT"
echo "Saved: $OUT"
