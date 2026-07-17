#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env
set_context
compute_hosts

log "Cluster status"
minikube -p "${MINIKUBE_PROFILE}" status
kubectl get nodes -o wide

log "Rancher"
kubectl get pods,svc,ingress -n cattle-system
kubectl rollout status deployment/rancher -n cattle-system --timeout=3m

log "Keycloak"
kubectl get pods,svc,ingress,certificate -n keycloak
kubectl rollout status deployment/keycloak -n keycloak --timeout=3m

log "OIDC discovery endpoint"
curl -ksS "https://${KEYCLOAK_HOST}/realms/master/.well-known/openid-configuration" | python3 -m json.tool | head -40

printf '\nOpen Rancher:  https://%s\nOpen Keycloak: https://%s\n' "$RANCHER_HOST" "$KEYCLOAK_HOST"
