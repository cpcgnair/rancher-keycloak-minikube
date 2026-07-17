# Configure Keycloak OIDC SSO for Rancher

Complete this only after `scripts/05-verify.sh` succeeds.

## 1. Open Keycloak

Get the URL:

```bash
source .env
source .runtime.env
open "https://${KEYCLOAK_HOST}"
```

Accept the local self-signed certificate warning. Open **Administration Console** and sign in with the credentials from `.env`.

## 2. Create a realm

Create realm: `rancher`.

The issuer URL becomes:

```text
https://<KEYCLOAK_HOST>/realms/rancher
```

## 3. Create the Rancher OIDC client

In realm `rancher`, create a client:

- Client type: OpenID Connect
- Client ID: `rancher`
- Client authentication: On
- Standard flow: On
- Direct access grants: Off

Use these URLs:

- Root URL: `https://<RANCHER_HOST>`
- Home URL: `https://<RANCHER_HOST>`
- Valid redirect URI: `https://<RANCHER_HOST>/verify-auth`
- Temporary troubleshooting redirect: `https://<RANCHER_HOST>/*`
- Valid post-logout redirect URI: `https://<RANCHER_HOST>/*`
- Web origins: `https://<RANCHER_HOST>`

Copy the client secret from the **Credentials** tab.

## 4. Create user and group

Create a user, set a permanent password, then create group `rancher-admins` and add the user.

## 5. Add the groups claim

Open the client's dedicated client scope and add a **Group Membership** mapper:

- Name: `groups`
- Token claim name: `groups`
- Full group path: Off
- Add to ID token: On
- Add to access token: On
- Add to userinfo: On

## 6. Enable Keycloak OIDC in Rancher

Open Rancher using the local `admin` account.

Navigate to **Users & Authentication → Auth Provider → Keycloak (OIDC)**.

Use:

- Client ID: `rancher`
- Client secret: copied from Keycloak
- Issuer: `https://<KEYCLOAK_HOST>/realms/rancher`
- Scopes: `openid profile email groups`

The exact Rancher form fields vary by Rancher release. The discovery document is:

```bash
curl -k "https://${KEYCLOAK_HOST}/realms/rancher/.well-known/openid-configuration" | python3 -m json.tool
```

## 7. Assign Rancher permissions

Authentication does not grant permissions. After the user logs in once, assign the required Rancher global or cluster role. Keep the local Rancher admin account as emergency access.

## Important local TLS note

The certificates in this lab are self-signed. Your browser can bypass the warning, but Rancher may reject Keycloak's certificate with `x509: certificate signed by unknown authority`. If that happens, use a locally trusted CA such as `mkcert`, or configure Rancher with the CA bundle. This lab intentionally keeps certificate generation simple; do not copy this TLS design to production.
