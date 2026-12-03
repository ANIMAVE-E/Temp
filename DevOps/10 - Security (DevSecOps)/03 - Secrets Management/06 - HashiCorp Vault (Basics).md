# HashiCorp Vault (Basics)

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-hashicorp-vault-basics

Inaya was a DevOps engineer at an edtech company in Noida with 27 services and one Postgres cluster that held data for about 9 lakh students. Most of those services connected with the same database user, `app_rw`, and its password lived in five places: Jenkins credentials, Kubernetes Secrets in two clusters and three `.env` files on old VMs.

When a senior engineer resigned, the security team asked for that password to be changed the same week. Inaya changed it on a Saturday night, updated the places on the list, and restarted everything. Two places were not on the list. The fee payment service and a nightly report job kept failing for 4 hours until someone found the old password in a forgotten cron script. Nobody could even say which services had read the password in the last month, because nothing recorded it.

Inaya did not need a better list. Inaya needed one system that issued secrets, logged every read and made passwords expire on their own. That is what HashiCorp Vault is built for.

![Map of this topic. A black header node reads HashiCorp Vault (Basics) and points to six parts. What Vault is, one place for secrets. Seal and storage, barrier, Raft and unseal. Auth, policies and KV, who reads which path. Dynamic secrets, short lived DB users. Kubernetes access, service account login. And interview questions, what they really ask.](../images/security-devsecops-hashicorp-vault-basics/1796026340073-465177393.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Vault Actually Is

> 💡 **In one line**
> 
> HashiCorp Vault is a secrets management server that stores secrets encrypted, lets clients log in with an identity they already have, gives each identity access only to the paths its policy allows, records every request in an audit log and can create short lived credentials on demand.

Vault is a single binary that runs as a server, by default on port **8200** for its HTTPS API and 8201 for traffic between cluster nodes. Everything is an API call: the CLI, the web UI and the Kubernetes integrations all talk to that same API.

Some context you should know in 2026. HashiCorp is now part of IBM. Vault Community Edition is source available under the Business Source License since 2023, Vault Enterprise and HCP Vault Dedicated are the paid options, and **OpenBao** is a community fork under the Linux Foundation that keeps an open source licence and a very similar CLI. The concepts in this lesson apply to all of them.

---

## 2. The Six Words You Need

| Concept | What it means | Example |
|---|---|---|
| Auth method | How a client proves who it is | kubernetes, oidc, approle, aws, userpass |
| Token | What Vault gives back after login, with policies and a TTL | hvs. prefixed service token |
| Policy | HCL rules saying which paths a token can use | read on secret/data/payments/* |
| Secrets engine | A plugin mounted at a path that stores or creates secrets | kv, database, transit, pki |
| Lease | A time limit on a secret Vault created | DB user valid for 1h, renewable |
| Seal | The locked state where Vault cannot read its own data | Unsealed by key shares or cloud KMS |

![Vault request path in two rows. Top row: a client such as an app, CI job or engineer logs in through an auth method like Kubernetes or OIDC, highlighted in yellow, and receives a token with policies and a TTL. An arrow goes down to the second row: secrets engines such as KV and database, highlighted in yellow, pass data through the barrier, which encrypts everything, into Raft storage, a black node, which holds only ciphertext.](../images/security-devsecops-hashicorp-vault-basics/1796026342379-876633391.png)

*Every request is authenticated, checked against policy and logged before it reaches a secrets engine.*

---

## 3. Seal, Barrier and Storage

Vault encrypts everything it writes with an encryption key before it reaches storage. This layer is called the **barrier**. The encryption key is protected by a **root key**, and when Vault starts it is *sealed*: it has the encrypted data but cannot read any of it.

- **Shamir unseal:** `vault operator init` splits the unseal key into 5 shares by default, and any 3 can unseal. Give the shares to different people.
- **Auto unseal:** a cloud KMS key, such as AWS KMS, Azure Key Vault or Google Cloud KMS, unwraps the root key at start. No humans needed after a reboot.
- **Integrated storage (Raft):** the recommended backend. Vault nodes replicate data among themselves, usually 3 or 5 nodes, with no separate database to run.

A small production server config looks like this. Saved as `/etc/vault.d/vault.hcl`.

```hcl
storage "raft" {
  path    = "/opt/vault/data"
  node_id = "vault-1"
}

listener "tcp" {
  address       = "0.0.0.0:8200"
  tls_cert_file = "/opt/vault/tls/vault.crt"
  tls_key_file  = "/opt/vault/tls/vault.key"
}

seal "awskms" {
  region     = "ap-south-1"
  kms_key_id = "8f2d1c4a-7b3e-4c9d-a1f6-5e0b9d2c7a41"
}

api_addr     = "https://vault-1.internal:8200"
cluster_addr = "https://vault-1.internal:8201"
ui           = true
```

*Raft storage on local disk, TLS on the listener, and auto unseal with an AWS KMS key in Mumbai.*

> **Note**
> 
> `vault server -dev` starts an unsealed, in memory server with a printed root token. It is perfect for learning and wrong for anything else, because all data disappears on restart and TLS is off.

---

## 4. Storing and Reading a Static Secret

Start a dev server on your laptop and point the CLI at it. The outputs below are from a dev server running Vault 1.21; your timestamps and IDs will differ.

```bash
vault server -dev -dev-root-token-id=root &
export VAULT_ADDR='http://127.0.0.1:8200'
export VAULT_TOKEN='root'
vault status
```

*The dev server mounts a KV version 2 engine at `secret/` automatically.*

```plaintext
Key             Value
---             -----
Seal Type       shamir
Initialized     true
Sealed          false
Total Shares    1
Threshold       1
Version         1.21.1
Storage Type    inmem
Cluster Name    vault-cluster-6c1f2a9e
HA Enabled      false
```

```bash
vault kv put -mount=secret payments/razorpay key_id=rzp_live_XXXX key_secret=replace-me
vault kv get -mount=secret -field=key_id payments/razorpay
```

*`kv put` writes a new version; `-field` prints one value, which is handy in scripts.*

```plaintext
======== Secret Path ========
secret/data/payments/razorpay

======= Metadata =======
Key                Value
---                -----
created_time       2026-11-30T05:12:44.918273Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            1
rzp_live_XXXX
```

Notice the path: `secret/data/payments/razorpay`. KV version 2 keeps versions, so the real API path has `data/` in it, and metadata lives under `secret/metadata/`. This matters when you write policies.

---

## 5. Policies: Who Reads Which Path

Vault denies everything by default. A policy grants capabilities such as `read`, `create`, `update`, `delete` and `list` on paths.

```hcl
path "secret/data/payments/*" {
  capabilities = ["read"]
}

path "secret/metadata/payments/*" {
  capabilities = ["list"]
}

path "database/creds/payments-app" {
  capabilities = ["read"]
}
```

*`payments-read.hcl`: read payment secrets, list their names, and request database credentials for one role.*

```bash
vault policy write payments-read payments-read.hcl
```

```plaintext
Success! Uploaded policy: payments-read
```

---

## 6. Dynamic Secrets: Passwords That Expire

This is the feature that would have saved Inaya's Saturday. Instead of storing a shared database password, Vault holds one admin connection and **creates a new database user for every client**, with a lease. When the lease ends, Vault drops the user.

```bash
vault secrets enable database

vault write database/config/payments-pg \
  plugin_name=postgresql-database-plugin \
  connection_url="postgresql://{{username}}:{{password}}@pg.internal:5432/payments" \
  allowed_roles="payments-app" \
  username="vault_admin" \
  password="${PG_ADMIN_PASSWORD}"

vault write database/roles/payments-app \
  db_name=payments-pg \
  creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
  default_ttl=1h \
  max_ttl=24h
```

*The `{{...}}` placeholders are filled in by Vault, not the shell. Run `vault write -force database/rotate-root/payments-pg` afterwards so only Vault knows the admin password.*

```bash
vault read database/creds/payments-app
```

```plaintext
Key                Value
---                -----
lease_id           database/creds/payments-app/Xq4tR9mZ2kLp7Wv1nB8sY3cD
lease_duration     1h
lease_renewable    true
password           A1a-9kXq2LmZ7pR4tV0s
username           v-token-payments-a-7Hk2Lq9xR3mN4pT8-1764479563
```

Every caller gets a different username, so the database logs show exactly which service did what. Revoking one lease with `vault lease revoke` kills one set of credentials without touching anyone else.

---

## 7. Letting Kubernetes Pods Log In

Pods should not carry a Vault token in a Secret. With the Kubernetes auth method, a pod logs in with its service account token, and Vault checks that token with the Kubernetes API.

```bash
vault auth enable kubernetes

vault write auth/kubernetes/config \
  kubernetes_host="https://kubernetes.default.svc:443"

vault write auth/kubernetes/role/payments-api \
  bound_service_account_names=payments-api \
  bound_service_account_namespaces=payments \
  policies=payments-read \
  ttl=1h
```

*Only the `payments-api` service account in the `payments` namespace gets the `payments-read` policy.*

![Dynamic credentials for a pod in two rows. Top row: a pod presents its service account JWT, then Vault login, highlighted in yellow, checks it with the Kubernetes API, then the pod reads the creds path database/creds/app. An arrow goes down to the second row: Postgres gets a new user with a 1 hour expiry, highlighted in yellow, and when the lease ends Vault drops the user, shown in black.](../images/security-devsecops-hashicorp-vault-basics/1796026343362-183790650.png)

*No long lived password exists anywhere. Each pod gets its own user that disappears on schedule.*

The Vault Agent Injector then writes the credentials into a shared in memory volume through pod annotations.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 2
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
      annotations:
        vault.hashicorp.com/agent-inject: "true"
        vault.hashicorp.com/role: "payments-api"
        vault.hashicorp.com/agent-inject-secret-db: "database/creds/payments-app"
    spec:
      serviceAccountName: payments-api
      containers:
        - name: api
          image: registry.example.in/payments-api:3.2.0
```

*The credentials appear in the container at `/vault/secrets/db`, and the agent renews the lease while the pod runs.*

> 💡 **Why this beats a shared password**
> 
> With a shared password, offboarding means hunting every copy. With dynamic secrets there are no copies to hunt: credentials expire on their own, each one belongs to one caller, and the audit log shows who asked for what. Security work becomes a policy change instead of a weekend.

---

## 8. Inaya's Rollout, Done Properly

1. **Run Vault for real:** 3 nodes with Raft storage, TLS and auto unseal through an AWS KMS key.
2. **Turn on auditing first:** `vault audit enable file file_path=/var/log/vault/audit.log`, shipped to the log platform.
3. **Connect Postgres:** the database engine with one role per service, 1 hour TTL, then rotate the Vault admin password.
4. **Log pods in:** Kubernetes auth with one role and one policy per service account.
5. **Move static keys:** Razorpay and SMS keys into KV v2 under `secret/payments/`.
6. **Retire app_rw:** drop the shared user once all 27 services use Vault credentials.

Two months later another engineer moved on. Inaya revoked that person's OIDC access to Vault and was done in ten minutes. No service restarted, no password changed and nothing failed, because no human had ever held a production database password since the rollout.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Vault encrypts all data through its barrier before it reaches storage.
- Reality: dynamic secrets remove shared passwords, so leaks expire on their own.
- Reality: the dev server is for learning only; production needs TLS, Raft and a real unseal.
- Reality: Vault works for VMs, CI jobs and engineers too, not only Kubernetes.

**❌ Cons**

- Myth: Vault is just an encrypted key value store.
- Myth: storing the same old password in Vault is the whole benefit.
- Myth: vault server -dev is fine for a small team in production.
- Myth: Vault is only useful once you run Kubernetes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the root token day to day | One leaked token can do everything | Revoke it after setup; use auth methods |
| Writing policies on secret/payments/* | KV v2 reads fail with permission denied | Use secret/data/... and secret/metadata/... |
| Keeping all unseal shares with one person | One person can unseal, or lose everything | Spread shares or use auto unseal |
| No audit device enabled | No record of who read which secret | Enable an audit device before go live |
| Long TTLs on dynamic credentials | Leaked credentials stay valid for days | Short TTLs with renewal by the agent |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does sealed mean in Vault? | Barrier key unavailable; Shamir shares or auto unseal rebuild the root key |
| Static vs dynamic secrets? | Stored values vs credentials created per request with a lease and TTL |
| How does a pod get a secret from Vault? | Kubernetes auth with service account JWT, role, policy, Agent Injector or VSO |
| Why is a KV v2 policy failing? | Path needs data/ for reads and metadata/ for list |
| How do you audit secret access? | Audit devices log every request with HMAC hashed values |

#### A weak answer and a strong one

> Vault is a tool where we store our passwords securely, and apps fetch them from it.

> Vault is a secrets server with pluggable auth methods, path based policies and an audit log. Our pods log in with Kubernetes auth, and the database engine gives each one its own Postgres user with a 1 hour lease, so offboarding never needs a password change. It runs on 3 Raft nodes with KMS auto unseal, and the root token is revoked after setup.

---

## 11. Try This Today

Install the Vault binary from the HashiCorp releases page or your package manager, then spend 30 free minutes on a dev server.

- **Start:** `vault server -dev -dev-root-token-id=root` and set `VAULT_ADDR` and `VAULT_TOKEN`.
- **Store:** `vault kv put -mount=secret demo/app api_key=abc123`, then update it and run `vault kv get -version=1 -mount=secret demo/app`.
- **Restrict:** write a policy allowing only `read` on `secret/data/demo/*`, then `vault token create -policy=demo-read`.
- **Test:** log in with that token and confirm that writing to `secret/demo/app` fails with permission denied.
- **Explore:** open `http://127.0.0.1:8200/ui` and find the same secret in the web UI.

---

## 12. Key Takeaways

- Vault authenticates clients, checks path policies, logs every request and encrypts all data behind a barrier.
- A sealed Vault cannot read its data; use Shamir shares or cloud KMS auto unseal.
- KV v2 paths include data/ and metadata/, which policies must match.
- Dynamic secrets give every caller short lived credentials, so leaks and offboarding stop being emergencies.
- Pods log in with Kubernetes auth and receive secrets through the Agent Injector or the Vault Secrets Operator.
- Next up is **AWS Secrets Manager (Concept)**, which shows the managed AWS service for storing and rotating secrets and when it fits better than running Vault yourself.
