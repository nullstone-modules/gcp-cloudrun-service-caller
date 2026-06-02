# gcp-cloudrun-service-caller

Nullstone capability that allows one GCP app to call an internal (private) Cloud Run **Service**.

## How it works

```
Caller app  ──authenticated HTTPS──►  Cloud Run Service (ingress = internal)
   │                                          ▲
   └── service account granted ───────────────┘
       roles/run.invoker on the service
```

Cloud Run services with internal ingress reject unauthenticated requests. To call one, the
caller must present a Google-signed identity token and hold the `run.invoker` role on the
target service.

This capability wires that up:

1. It connects to the target Cloud Run service (the `app` connection).
2. It grants `roles/run.invoker` on that service to the **caller app's** service account
   (`app_metadata.service_account_email`), scoped to the single service — not the whole project.
3. It injects the target service's URL into the caller app as the `CLOUDRUN_SERVICE_URL`
   environment variable.

The caller app uses its own service account identity to mint an ID token for the service URL
and sends it as a `Bearer` token. No keys or secrets are exchanged.

## How to use

This is a Nullstone *capability*. Attach it to the app that needs to make the call (the caller).

### Step 1 — Connect the target service

The capability requires a connection named `app` that satisfies the `app/gcp/cloudrun`
contract. In your Nullstone stack, wire the capability to the Cloud Run service you want to
call. The service's project, region, name, and URL are pulled from its outputs automatically —
you don't pass them as variables.

### Step 2 — Read the service URL in your app

The capability injects one environment variable into the caller app:

| Variable              | Description                                  |
| --------------------- | -------------------------------------------- |
| `CLOUDRUN_SERVICE_URL` | The URL of the connected Cloud Run service. |

### Step 3 — Send an authenticated request

The caller must attach an identity token whose audience is the service URL. Most Google
client libraries do this for you when running on Cloud Run.

Example (Python):

```python
import os
import google.auth.transport.requests
import google.oauth2.id_token
import requests

url = os.environ["CLOUDRUN_SERVICE_URL"]

auth_req = google.auth.transport.requests.Request()
token = google.oauth2.id_token.fetch_id_token(auth_req, url)

resp = requests.get(url, headers={"Authorization": f"Bearer {token}"})
resp.raise_for_status()
```

Example (curl, from within a Google environment):

```bash
TOKEN="$(gcloud auth print-identity-token --audiences="$CLOUDRUN_SERVICE_URL")"
curl -H "Authorization: Bearer $TOKEN" "$CLOUDRUN_SERVICE_URL"
```

## Inputs

This capability takes no user-configurable variables. All required values are derived from the
connected app and from the app this capability is attached to.

| Reserved variable | Description                                                                 |
| ----------------- | --------------------------------------------------------------------------- |
| `app_metadata`    | Injected by Nullstone. Supplies the caller's `service_account_email`.        |

## Connections

| Name  | Contract          | Purpose                                          |
| ----- | ----------------- | ------------------------------------------------ |
| `app` | `app/gcp/cloudrun` | The Cloud Run service the caller is allowed to invoke. |

## Outputs

| Name  | Description                                                              |
| ----- | ----------------------------------------------------------------------- |
| `env` | Injects `CLOUDRUN_SERVICE_URL` (the target service URL) into the caller. |
