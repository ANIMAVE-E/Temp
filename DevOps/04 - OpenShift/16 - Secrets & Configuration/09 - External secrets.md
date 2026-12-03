# External secrets

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-external-secrets

Pranav was the platform engineer at a general insurance company in Pune, running OpenShift 4.16 in the company's own data centre. The security team kept every database password in HashiCorp Vault and rotated them every 90 days. OpenShift, though, had no idea Vault existed. Pranav copied 140 secrets across 22 namespaces by hand, with `vault kv get` on one screen and `oc create secret` on the other.

One Thursday at 6 PM, a DBA rotated the claims database password in Vault and went home. The Secret in OpenShift still held the old value. Nobody noticed, because running pods had already read the old password into memory and their connections stayed open. At 11 PM a routine node drain restarted the claims API pods. The new pods picked up the stale password, failed to log in, and the claims API was down for 35 minutes. About 4,000 claim photo uploads from field agents failed before Pranav found the mismatch.

The fix that night was another manual copy. The real fix was to stop copying at all, and that is what external secrets are about.

![Map of this topic. A black header node, External secrets, points to six parts. What ESO is, sync from a real vault. The key objects, the store and the request. Connecting to Vault, with a policy and a role. Options compared, ESO, the CSI driver and Sealed Secrets. Pranav's outage, fixed properly. And interview questions, what they really ask.](../images/openshift-external-secrets/1796023830555-101547653.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What External Secrets Means

> 💡 **In one line**
> 
> External secrets means the real secret lives in a dedicated secret manager such as HashiCorp Vault, AWS Secrets Manager or Azure Key Vault, and an operator inside OpenShift keeps a matching Kubernetes Secret in sync with it automatically.

The most common tool for this is the **External Secrets Operator**, usually shortened to ESO. It is an open source CNCF project. You install it from OperatorHub, and Red Hat also ships a supported build for OpenShift. ESO talks to more than twenty providers, including Vault, AWS Secrets Manager, AWS Parameter Store, Azure Key Vault, Google Secret Manager and IBM Cloud Secrets Manager.

Your application does not change at all. It still reads a normal Secret through environment variables or a mounted file. The difference is who writes that Secret. Instead of a human with `oc create secret`, a controller writes it, on a schedule, from one source of truth.

---

## 2. Why Plain OpenShift Secrets Are Not Enough

A Kubernetes Secret is useful, but on its own it has real limits for a company with many teams and an audit requirement.

| Problem | What it looks like in practice |
|---|---|
| Values are only base64 encoded | Anyone with read access to the Secret can decode it in one command |
| Copies drift | Vault says one password, OpenShift says another, as in Pranav's outage |
| No good place in Git | Teams either commit secrets by mistake or keep them out of GitOps entirely |
| Rotation is manual | Every rotation means a person updating every namespace and cluster |
| Weak audit trail | Hard to answer who read the payment key last Tuesday |

A secret manager solves the storage side: encryption, access policies, versioning and audit logs. ESO solves the delivery side: getting the current value into the namespace where the pod runs.

---

## 3. How the External Secrets Operator Works

ESO adds a few custom resources to the cluster. Two of them do almost all the work.

![Objects in an external secrets setup. The ExternalSecret claims-db, in yellow, says what to fetch and how often. It points to the SecretStore named vault-backend, which says where to go and how to log in, and the SecretStore points to HashiCorp Vault at secret/claims/db. The ExternalSecret also creates the Secret claims-db, shown in black, which is created and owned by ESO. The claims-api pods read DB_USER and DB_PASSWORD from that Secret.](../images/openshift-external-secrets/1796023836661-497309060.png)

*The ExternalSecret is the request, the SecretStore is the connection, and the Secret is the result.*

- **SecretStore:** a namespaced object that holds the provider address and the authentication method. Only ExternalSecrets in the same namespace can use it.
- **ClusterSecretStore:** the same idea at cluster scope, so many namespaces can share one connection. Useful, but it needs careful limits because one store can now serve everyone.
- **ExternalSecret:** says which remote keys to fetch, which Secret to write, and the `refreshInterval` for checking again.
- **ClusterExternalSecret:** stamps out the same ExternalSecret into every namespace that matches a label selector.
- **PushSecret:** the reverse direction, pushing a Secret from the cluster into the provider. Less common, and still an alpha API.

The controller loop is simple. On every refresh it logs in to the provider, reads the values, compares them with the target Secret and updates the Secret if anything changed. With `creationPolicy: Owner`, the Secret gets an owner reference back to the ExternalSecret, so deleting the ExternalSecret removes the Secret too.

---

## 4. Connecting OpenShift to Vault

Install ESO from OperatorHub in the web console (Operators, then OperatorHub, then search for External Secrets). Follow the operator page if it asks you to create a configuration resource to start the controllers. Then check that the pods are up. The output below is from an OpenShift 4.16 lab cluster; names and ages will differ.

```bash
oc get pods -n external-secrets
```

```plaintext
NAME                                                READY   STATUS    RESTARTS   AGE
external-secrets-6d8f7c9b5d-x2klp                   1/1     Running   0          4m
external-secrets-cert-controller-7c9d8b6f4-qv8tn    1/1     Running   0          4m
external-secrets-webhook-5f7b9c8d6-m4hzr            1/1     Running   0          4m
```

Next, Vault must trust the cluster. Pranav used Vault's Kubernetes auth method, which accepts a service account token from OpenShift and checks it with the cluster's TokenReview API. This policy file allows reading only the claims paths.

```hcl
path "secret/data/claims/*" {
  capabilities = ["read"]
}
```

*claims-read.hcl: read only access to secrets under claims/ in a KV version 2 engine mounted at secret.*

```bash
vault kv put -mount=secret claims/db username=claims_app password='R7pQ2vL9xWm4'
vault policy write claims-read claims-read.hcl
vault write auth/kubernetes/role/claims-app \
  bound_service_account_names=claims-eso \
  bound_service_account_namespaces=claims \
  policies=claims-read \
  ttl=15m
```

*Store the secret, upload the policy, and create a role that only the claims-eso service account in the claims namespace can use.*

```plaintext
== Secret Path ==
secret/data/claims/db

======= Metadata =======
Key                Value
---                -----
created_time       2026-11-18T09:42:11.583213Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            1
Success! Uploaded policy: claims-read
Success! Data written to: auth/kubernetes/role/claims-app
```

Now the OpenShift side: a service account for ESO to log in as, and a SecretStore that points at Vault.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: claims-eso
  namespace: claims
---
apiVersion: external-secrets.io/v1
kind: SecretStore
metadata:
  name: vault-backend
  namespace: claims
spec:
  provider:
    vault:
      server: "https://vault.internal.example.in:8200"
      path: "secret"
      version: "v2"
      auth:
        kubernetes:
          mountPath: "kubernetes"
          role: "claims-app"
          serviceAccountRef:
            name: "claims-eso"
```

*The SecretStore uses the KV version 2 engine at path secret and logs in through the claims-app role as the claims-eso service account.*

![How ESO authenticates, in two rows. First row: the ESO controller gets a service account token for claims-eso. Vault login, in yellow, verifies that token with a TokenReview check. Vault returns its own read only token, valid for 15 minutes. Second row: ESO reads claims/db, in yellow, and the Secret is updated in the namespace claims, shown in black.](../images/openshift-external-secrets/1796023838032-200639287.png)

*No long lived Vault token is stored anywhere in the cluster.*

---

## 5. Writing the ExternalSecret

This is the object Pranav added for every application. It maps keys in Vault to keys in the Secret.

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: claims-db
  namespace: claims
spec:
  refreshInterval: 15m
  secretStoreRef:
    name: vault-backend
    kind: SecretStore
  target:
    name: claims-db
    creationPolicy: Owner
  data:
    - secretKey: DB_USER
      remoteRef:
        key: claims/db
        property: username
    - secretKey: DB_PASSWORD
      remoteRef:
        key: claims/db
        property: password
```

*Every 15 minutes ESO reads claims/db and writes DB_USER and DB_PASSWORD into the Secret claims-db.*

```bash
oc apply -f claims-db-externalsecret.yaml
oc get externalsecret claims-db -n claims
oc get secret claims-db -n claims
```

```plaintext
externalsecret.external-secrets.io/claims-db created
NAME        STORETYPE     STORE           REFRESH INTERVAL   STATUS         READY
claims-db   SecretStore   vault-backend   15m                SecretSynced   True
NAME        TYPE     DATA   AGE
claims-db   Opaque   2      38s
```

The Deployment does not know or care that ESO exists. It reads the Secret exactly as before.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:2.4.1
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: claims-db
```

*envFrom turns every key in claims-db into an environment variable.*

> **Note**
> 
> If you need the Secret in a special shape, such as a full JDBC URL or a config file, use `spec.target.template`. It lets you build new keys from the fetched values without storing the combined string in Vault.

---

## 6. ESO Compared With Other Options

| Approach | Where the value ends up | Good fit | Watch out for |
|---|---|---|---|
| External Secrets Operator | A normal Kubernetes Secret | Most apps, GitOps, many providers | The value is still stored in etcd, so enable etcd encryption |
| Secrets Store CSI Driver | A file in a mounted volume | Teams that want no Secret object at all | Pod needs the volume; syncing to a Secret is optional |
| Sealed Secrets | Encrypted Secret in Git, decrypted in cluster | Small teams with no secret manager | Rotation still means re-sealing and committing |
| Vault Agent Injector | Files written by a sidecar | Vault only shops wanting dynamic credentials | Extra container in every pod, tied to Vault |

Many OpenShift teams pick ESO because it fits GitOps well. The ExternalSecret contains no secret values, so it can live in Git next to the Deployment and be applied by Argo CD like any other manifest.

---

## 7. Pranav's Outage, Replayed Properly

Here is how the same Thursday goes after the move to ESO.

1. **6:00 PM:** the DBA rotates the claims password in Vault, creating version 2 of `claims/db`.
2. **6:10 PM:** the next refresh runs. ESO reads version 2 and updates the Secret `claims-db`.
3. **Check:** `oc get externalsecret claims-db -n claims` still shows *SecretSynced* and *True*.
4. **11:00 PM:** the node drain restarts pods, and the new pods read the new password and log in.
5. **If sync breaks:** `oc describe externalsecret claims-db -n claims` shows the error in Events.
6. **Alert:** ESO exposes Prometheus metrics, so a rule on the sync error metric pages Pranav before any pod restarts.

A broken Vault policy, for example, shows up like this in the Events section. The exact wording depends on the ESO version.

```plaintext
Events:
  Type     Reason        Age   From              Message
  ----     ------        ----  ----              -------
  Warning  UpdateFailed  12s   external-secrets  error processing spec.data[1] (key: claims/db), err: cannot read secret data from Vault: Code: 403. Errors: * permission denied
```

> 💡 **What changed**
> 
> Pranav stopped being the delivery mechanism. Vault stayed the single source of truth, ESO copied values on a schedule, and a failed sync became a visible status and an alert instead of a surprise at 11 PM. There is still one gap: pods that are already running keep the old password until they restart. Handling that cleanly is the job of rotation, which comes next.

---

## 8. Common Myths

**✅ Pros**

- Reality: ESO still writes a Kubernetes Secret, so etcd encryption and RBAC on Secrets still matter.
- Reality: the ExternalSecret holds only references, so it is safe to keep in Git.
- Reality: ESO refreshes on a schedule; pods using environment variables still need a restart.
- Reality: a namespaced SecretStore with a narrow Vault role limits damage if one namespace is compromised.

**❌ Cons**

- Myth: with ESO, secrets never touch the cluster.
- Myth: ExternalSecret YAML is sensitive and must stay out of Git.
- Myth: once Vault changes, every pod instantly uses the new value.
- Myth: one ClusterSecretStore with full Vault access is the simplest safe setup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Vault role bound to the wrong namespace or service account | Every login fails with permission denied | Match bound_service_account_names and namespaces exactly |
| One Vault role with read on everything | Any namespace can read every team's secrets | One role and policy per namespace or team |
| Setting refreshInterval to 10s | Thousands of Vault calls and possible rate limits | Use 15m to 1h, and force a refresh when needed |
| Editing the synced Secret by hand | ESO overwrites it on the next refresh | Change the value in Vault, the source of truth |
| Never checking READY | A failed sync goes unnoticed for weeks | Alert on ESO sync error metrics and status |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What problem does ESO solve? | Single source of truth in a secret manager, automatic sync into namespaces, no manual copies |
| SecretStore vs ClusterSecretStore? | Namespaced vs cluster wide, and why narrow scope is safer |
| How does ESO authenticate to Vault? | Kubernetes auth with a service account token, TokenReview, short lived Vault token |
| Is ESO more secure than Sealed Secrets? | Different jobs: ESO pulls from a manager, Sealed Secrets encrypts for Git; rotation story differs |
| The Vault value changed but the app uses the old one. Why? | Refresh interval not reached, sync error, or pods read env vars only at start |

#### A weak answer and a strong one

> External secrets means we keep passwords outside Kubernetes so they are more secure.

> We keep secrets in Vault and run the External Secrets Operator. Each namespace has a SecretStore that logs in with Kubernetes auth using its own service account, and each app has an ExternalSecret with a 15 minute refresh that writes a normal Secret. The ExternalSecret has no values, so it lives in Git with the app. We alert on sync errors, and that caught a broken Vault policy before any pod restarted.

The strong answer names the objects, explains authentication, connects it to GitOps and ends with a real operational result.

---

## 11. Try This Today

You can practise the whole flow without Vault by using ESO's built in `fake` provider, which serves values from the SecretStore itself. Use OpenShift Local (free with a Red Hat developer account) or any local Kubernetes cluster where you can install ESO.

```yaml
apiVersion: external-secrets.io/v1
kind: SecretStore
metadata:
  name: practice-store
  namespace: eso-lab
spec:
  provider:
    fake:
      data:
        - key: "lab/db"
          value: "practice-password-1"
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: lab-db
  namespace: eso-lab
spec:
  refreshInterval: 1m
  secretStoreRef:
    name: practice-store
    kind: SecretStore
  target:
    name: lab-db
  data:
    - secretKey: DB_PASSWORD
      remoteRef:
        key: lab/db
```

*A practice store and ExternalSecret. The fake provider is for learning and tests only.*

- **Step 1:** create the namespace with `oc new-project eso-lab` and apply the file.
- **Step 2:** run `oc get externalsecret lab-db` and confirm *SecretSynced*.
- **Step 3:** decode the value with `oc get secret lab-db -o jsonpath='{.data.DB_PASSWORD}' | base64 -d`.
- **Step 4:** change the value in the SecretStore to `practice-password-2`, wait a minute, and decode again.
- **Step 5:** edit the Secret by hand and watch ESO put the store value back on the next refresh.

---

## 12. Key Takeaways

- External secrets keep the real value in a secret manager and let an operator sync it into OpenShift.
- A SecretStore says where and how to log in; an ExternalSecret says what to fetch and where to write it.
- Use namespaced stores and narrow Vault roles so each team reads only its own secrets.
- ExternalSecret manifests hold no values, so they belong in Git alongside the app.
- ESO updates the Secret, but running pods do not automatically pick up new environment variables.
- Next up is **Secret rotation**, which shows how to change passwords and keys regularly without restarting your way into an outage.
