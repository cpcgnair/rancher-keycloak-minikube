#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env
set_context
compute_hosts

kubectl apply -f "${ROOT_DIR}/manifests/tls/cluster-issuer.yaml"

log "Installing Rancher at https://${RANCHER_HOST}"
helm repo add rancher-stable https://releases.rancher.com/server-charts/stable --force-update
helm repo update
kubectl create namespace cattle-system --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install rancher rancher-stable/rancher \
  --namespace cattle-system \
  --set hostname="${RANCHER_HOST}" \
  --set bootstrapPassword="${RANCHER_BOOTSTRAP_PASSWORD}" \
  --set replicas=1 \
  --set ingress.tls.source=rancher \
  --wait --timeout 20m

kubectl rollout status deployment/rancher -n cattle-system --timeout=15m
kubectl get pods,svc,ingress -n cattle-system
printf '\nRancher URL: https://%s\n' "$RANCHER_HOST"
