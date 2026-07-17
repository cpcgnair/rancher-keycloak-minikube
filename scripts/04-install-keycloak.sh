#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env
set_context
compute_hosts
require envsubst

log "Creating Keycloak namespace and secrets"
kubectl create namespace keycloak --dry-run=client -o yaml | kubectl apply -f -
kubectl create secret generic keycloak-admin -n keycloak \
  --from-literal=username="${KEYCLOAK_ADMIN_USER}" \
  --from-literal=password="${KEYCLOAK_ADMIN_PASSWORD}" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl create secret generic keycloak-db -n keycloak \
  --from-literal=username="${KEYCLOAK_DB_USER}" \
  --from-literal=password="${KEYCLOAK_DB_PASSWORD}" \
  --from-literal=database="${KEYCLOAK_DB_NAME}" \
  --dry-run=client -o yaml | kubectl apply -f -

log "Installing PostgreSQL"
envsubst < "${ROOT_DIR}/manifests/keycloak/postgres.yaml.tpl" | kubectl apply -f -
kubectl rollout status deployment/keycloak-postgres -n keycloak --timeout=10m

log "Installing Keycloak at https://${KEYCLOAK_HOST}"
envsubst < "${ROOT_DIR}/manifests/keycloak/keycloak.yaml.tpl" | kubectl apply -f -
kubectl rollout status deployment/keycloak -n keycloak --timeout=15m
kubectl get pods,svc,ingress,certificate -n keycloak
printf '\nKeycloak URL: https://%s\n' "$KEYCLOAK_HOST"
