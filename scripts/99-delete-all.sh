#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/lib.sh"
load_env
read -r -p "Delete Minikube profile '${MINIKUBE_PROFILE}' and all its data? Type DELETE: " answer
[[ "$answer" == "DELETE" ]] || { echo "Cancelled."; exit 0; }
minikube delete -p "${MINIKUBE_PROFILE}"
rm -f "${ROOT_DIR}/.runtime.env"
