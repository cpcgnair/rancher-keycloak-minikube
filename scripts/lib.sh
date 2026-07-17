#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
fail() { printf '\n\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }
require() { command -v "$1" >/dev/null 2>&1 || fail "Missing command: $1"; }

load_env() {
  [[ -f "$ENV_FILE" ]] || fail "Missing .env. Run: cp .env.example .env, then edit it."
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
}

set_context() {
  kubectl config use-context "${MINIKUBE_PROFILE}" >/dev/null
}

compute_hosts() {
  MINIKUBE_IP="$(minikube -p "${MINIKUBE_PROFILE}" ip)"
  RANCHER_HOST="rancher.${MINIKUBE_IP}.nip.io"
  KEYCLOAK_HOST="keycloak.${MINIKUBE_IP}.nip.io"
  export MINIKUBE_IP RANCHER_HOST KEYCLOAK_HOST
}
