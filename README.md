# Rancher + Keycloak SSO on Minikube (macOS)

A Git-ready local lab that deletes a dedicated Minikube profile, creates a fresh cluster, installs cert-manager, Rancher, PostgreSQL, and Keycloak, then guides you through Rancher OIDC SSO.

> **Local learning environment only.** Rancher on a single-node Minikube cluster and self-signed certificates are not production architecture.

## Architecture

```text
Mac
 └── Minikube profile: rancher-sso
      ├── ingress-nginx
      ├── cert-manager
      ├── Rancher (cattle-system)
      └── Keycloak + PostgreSQL (keycloak)
```

## 1. Install Mac prerequisites

```bash
brew install minikube kubectl helm gettext openssl
```

Install and start Docker Desktop. Apple Silicon is supported by the Docker driver, but Minikube documents limitations around ingress networking on macOS. If host access fails, see **Troubleshooting** below.

## 2. Prepare configuration

```bash
cp .env.example .env
chmod 600 .env
```

Edit `.env` and change all passwords:

```bash
nano .env
```

Never commit `.env`.

## 3. Delete the old lab and install everything

The scripts use only the dedicated profile named in `.env`; they do not delete unrelated Minikube profiles.

```bash
./scripts/install-all.sh
```

Or run each stage individually:

```bash
./scripts/00-prerequisites.sh
./scripts/01-reset-minikube.sh
./scripts/02-install-cert-manager.sh
./scripts/03-install-rancher.sh
./scripts/04-install-keycloak.sh
./scripts/05-verify.sh
```

## 4. Open the applications

```bash
source .runtime.env
open "https://${RANCHER_HOST}"
open "https://${KEYCLOAK_HOST}"
```

Rancher initial username: `admin`  
Rancher bootstrap password: value in `.env`

Keycloak admin credentials: values in `.env`

The browser will warn about self-signed certificates. This is expected for the local lab.

## 5. Configure SSO

Follow [docs/KEYCLOAK-RANCHER-SSO.md](docs/KEYCLOAK-RANCHER-SSO.md).

## 6. Push to Git

```bash
git init
git add .
git status
git commit -m "Add Rancher Keycloak SSO Minikube lab"
```

Confirm `.env` is not staged:

```bash
git check-ignore -v .env
```

## Common commands

```bash
source .env
kubectl config use-context "$MINIKUBE_PROFILE"
kubectl get pods -A
helm list -A
./scripts/05-verify.sh
./scripts/06-diagnostics.sh
```

## Troubleshooting

### The browser cannot reach the nip.io host

Check the IP and DNS:

```bash
source .runtime.env
minikube -p rancher-sso ip
dig +short "$RANCHER_HOST"
dig +short "$KEYCLOAK_HOST"
```

Try a tunnel in a separate terminal:

```bash
minikube -p rancher-sso tunnel
```

Keep that terminal open. Note that Minikube documents networking limitations for the Docker driver on macOS. A VM driver such as QEMU with `socket_vmnet` can provide more complete networking when the Docker driver cannot expose ingress reliably.

### Rancher or Keycloak is not ready

```bash
./scripts/06-diagnostics.sh
```

### Insufficient memory

Increase `MINIKUBE_MEMORY` in `.env`, then rerun:

```bash
./scripts/01-reset-minikube.sh
./scripts/02-install-cert-manager.sh
./scripts/03-install-rancher.sh
./scripts/04-install-keycloak.sh
```

### Completely delete the lab

```bash
./scripts/99-delete-all.sh
```

## Security notes

- Passwords are Kubernetes Secrets, but base64 encoding is not encryption.
- Do not store real credentials or citizen/customer data in this lab.
- Do not use `latest` container tags.
- Use a trusted CA, external database, backups, HA, network policies, and secret management for production.
