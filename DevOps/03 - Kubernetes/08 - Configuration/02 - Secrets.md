# Secrets

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-secrets

Yuvan was the only platform engineer at a digital lending startup in Pune. The `payments-api` ran as 24 pods on Amazon EKS and talked to a PostgreSQL database on RDS. To get the first release out quickly, the database password and an AWS access key had gone into a ConfigMap, and that ConfigMap lived in the `k8s-manifests` Git repository with everything else.

During a repository clean up, a teammate made that repository public for about 20 minutes. It was enough. A scanning bot found the access key in under 10 minutes and started GPU instances in three regions. By the time billing alerts fired, the bill had crossed ₹2.6 lakh. Rotating the database password took another five hours, because the same value was copied into three ConfigMaps, a CI variable and someone's local `.env` file.

Yuvan spent the following week redesigning how credentials reached the cluster. This lesson follows that redesign: what a Kubernetes Secret really protects, what it does not, and how to keep real values out of Git for good.

![Map of this topic. A black header node, Kubernetes Secrets, points to a dashed box with six parts. What a Secret is, base64 and not encryption. Creating Secrets, with kubectl and YAML. Using them in Pods, through env vars and volumes. Protecting them, with encryption at rest and RBAC. Out of Git, with the External Secrets Operator. Interview questions, what they really ask.](../images/kubernetes-secrets/1796028734247-685059300.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secret Actually Is

> 💡 **In one line**
> 
> A Secret is a Kubernetes object that holds small pieces of sensitive data, such as passwords, tokens and keys, so Pods can use them without the values being baked into images or plain ConfigMaps.

A Secret looks almost exactly like a ConfigMap: a name, a namespace and a set of keys with values. The difference is in how Kubernetes treats it. Secrets have their own RBAC permissions, they can be encrypted at rest in etcd, the kubelet keeps mounted Secrets in memory (tmpfs) instead of on the node's disk, and a node only receives the Secrets used by Pods scheduled on it.

What a Secret does **not** do is hide the value from anyone who can read it. Values are stored **base64 encoded**, and base64 is an encoding, not encryption. Anyone with `get` permission on Secrets in a namespace can decode every password in it with one command.

|  | ConfigMap | Secret |
|---|---|---|
| Meant for | Non sensitive settings like LOG_LEVEL | Passwords, tokens, keys, certificates |
| Values stored as | Plain text | Base64 encoded |
| Encryption at rest | Not usually configured | Can be enabled for the secrets resource |
| On the node | Written to disk for volumes | Held in tmpfs memory for volumes |
| Size limit | 1 MiB | 1 MiB |
| Shown by kubectl describe | Full values | Only key names and byte sizes |

---

## 2. Creating a Secret: kubectl and YAML

#### The quick way with kubectl

```bash
kubectl create namespace payments
kubectl create secret generic db-creds \
  --namespace payments \
  --from-literal=DB_USER=payments_app \
  --from-literal=DB_PASSWORD='Rk7#pLq2vX9m'
kubectl describe secret db-creds -n payments
```

*`generic` creates an Opaque Secret. Single quotes stop the shell from reading special characters like `#`.*

On a test cluster the output looks like this. Notice that `describe` shows sizes, never values.

```plaintext
namespace/payments created
secret/db-creds created
Name:         db-creds
Namespace:    payments
Labels:       <none>
Annotations:  <none>

Type:  Opaque

Data
====
DB_PASSWORD:  12 bytes
DB_USER:      12 bytes
```

To load a whole file, such as a JSON key, use `--from-file=key.json`. The file name becomes the key.

#### Reading it back

```bash
kubectl get secret db-creds -n payments -o jsonpath='{.data.DB_PASSWORD}' | base64 -d
```

```plaintext
Rk7#pLq2vX9m
```

#### The declarative way with YAML

In a manifest, `data` expects base64 values, while `stringData` accepts plain text and the API server encodes it for you. `stringData` is easier to read, but either way the file now contains a real password, so a plain Secret manifest must never be committed to Git.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db-creds
  namespace: payments
type: Opaque
stringData:
  DB_USER: payments_app
  DB_PASSWORD: Rk7#pLq2vX9m
  DB_HOST: payments.cluster-abc123.ap-south-1.rds.amazonaws.com
```

*If the same key appears in both `data` and `stringData`, the `stringData` value wins.*

> **Note**
> 
> When you create a base64 value by hand, always use `echo -n`. Without `-n`, echo adds a newline, that newline gets encoded into the password, and the app fails to log in with an error that looks perfectly correct.

---

## 3. Giving a Secret to a Pod

A Pod can receive a Secret as environment variables or as files in a volume. This Deployment shows both.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: api
          image: ghcr.io/example/payments-api:2.4.1
          env:
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: db-creds
                  key: DB_USER
          volumeMounts:
            - name: db-creds
              mountPath: /etc/db-creds
              readOnly: true
      volumes:
        - name: db-creds
          secret:
            secretName: db-creds
            defaultMode: 0400
```

*DB_USER arrives as an env var. Every key also appears as a file under `/etc/db-creds`, readable only by the file owner.*

- **secretKeyRef:** copies one key into one env var. Add `optional: true` only if the app can genuinely start without it.
- **envFrom with secretRef:** loads every key in the Secret as env vars in one go. Convenient, but you lose sight of which variables the app really uses.
- **secret volume:** creates one file per key. `defaultMode: 0400` makes the files read only for the owner, and `items` lets you pick specific keys and file names.

![Path of a Secret in two rows. First row: kubectl apply sends the Secret YAML to the API server, which does an RBAC check and stores it in etcd, highlighted yellow, as base64 or encrypted. Second row: the kubelet fetches it only for its own Pods, then it branches into an env var, set at start, and a volume file in tmpfs with live updates, highlighted yellow. Both feed payments-api, shown in black, which uses the password.](../images/kubernetes-secrets/1796028735196-382569171.png)

*One Secret, two ways into the container, with very different update behaviour.*

You can confirm both paths inside the container. This output is from a test cluster.

```bash
kubectl exec -n payments deploy/payments-api -- ls -l /etc/db-creds
kubectl exec -n payments deploy/payments-api -- printenv DB_USER
```

```plaintext
total 0
lrwxrwxrwx    1 root     root            14 Nov 30 09:12 DB_HOST -> ..data/DB_HOST
lrwxrwxrwx    1 root     root            18 Nov 30 09:12 DB_PASSWORD -> ..data/DB_PASSWORD
lrwxrwxrwx    1 root     root            14 Nov 30 09:12 DB_USER -> ..data/DB_USER
payments_app
```

The symlinks are not an accident. The kubelet writes new values into a fresh hidden directory and then swaps the `..data` link, so an app never reads a half written file.

---

## 4. Where Secrets Live and How to Protect Them

Every Secret is stored in etcd. On a self managed cluster built with kubeadm, the default is no encryption at rest, so anyone with an etcd backup or direct etcd access can read every password. The fix is an `EncryptionConfiguration` file passed to the API server with `--encryption-provider-config`.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - aescbc:
          keys:
            - name: key1
              secret: 52ow2C52WtwMdLUOkWwZcmyJMrpD2W41WYNCPx6+my8=
      - identity: {}
```

*Generate the key with `head -c 32 /dev/urandom | base64`. The first provider encrypts new writes. `identity` stays last so existing unencrypted data can still be read. For production, the `kms` v2 provider with a cloud key service is the recommended choice.*

Turning encryption on only affects new writes. To encrypt Secrets that already exist, rewrite them all once: `kubectl get secrets --all-namespaces -o json | kubectl replace -f -`.

Managed clusters handle part of this for you. EKS applies envelope encryption with AWS KMS to Kubernetes API data on supported versions, GKE encrypts etcd at rest and offers application layer secrets encryption with Cloud KMS, and AKS supports KMS etcd encryption with Azure Key Vault.

#### RBAC: the real lock

Encryption at rest protects backups and disks. Day to day, RBAC decides who can read a Secret through the API. Give apps and humans access to named Secrets only, never `secrets` with a wildcard.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: read-db-creds
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["db-creds"]
    verbs: ["get"]
```

```bash
kubectl auth can-i list secrets -n payments --as=system:serviceaccount:payments:default
```

```plaintext
no
```

> 💡 **The hidden permission**
> 
> Anyone who can create a Pod in a namespace can mount any Secret in that namespace into it and read the value. So `create pods` is effectively `read secrets`. Put sensitive workloads in their own namespace and keep deploy rights tight.

---

## 5. Keeping Secrets Out of Git

GitOps wants everything in Git, but plain Secrets cannot go there. Three common patterns solve this.

| Approach | What is in Git | Where the real value lives | Good fit |
|---|---|---|---|
| Sealed Secrets | A SealedSecret encrypted with the cluster's public key | Decrypted only by the controller in the cluster | Small teams, no cloud secret manager |
| External Secrets Operator | An ExternalSecret that points to a path | AWS Secrets Manager, Azure Key Vault, GCP Secret Manager, Vault | Teams already using a cloud secret store |
| Secrets Store CSI Driver | A SecretProviderClass | The external store, mounted straight into the Pod | When you want to avoid a Kubernetes Secret object |

Yuvan chose the External Secrets Operator (ESO), because the company was already on AWS. ESO reads from AWS Secrets Manager using an IAM role for the service account, so no access key exists anywhere. First, a `ClusterSecretStore` describes how to reach the store.

```yaml
apiVersion: external-secrets.io/v1
kind: ClusterSecretStore
metadata:
  name: aws-secrets-manager
spec:
  provider:
    aws:
      service: SecretsManager
      region: ap-south-1
      auth:
        jwt:
          serviceAccountRef:
            name: external-secrets
            namespace: external-secrets
```

Then an `ExternalSecret` in the app namespace says which values to pull and what Kubernetes Secret to build from them.

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: db-creds
  namespace: payments
spec:
  refreshInterval: 1h
  secretStoreRef:
    name: aws-secrets-manager
    kind: ClusterSecretStore
  target:
    name: db-creds
    creationPolicy: Owner
  data:
    - secretKey: DB_USER
      remoteRef:
        key: prod/payments/db
        property: username
    - secretKey: DB_PASSWORD
      remoteRef:
        key: prod/payments/db
        property: password
```

*This file is safe to commit. It holds a path, not a password.*

![External Secrets flow in two rows. First row: the Git repo holds only the ExternalSecret, the ESO controller syncs every hour, and Secrets Manager, highlighted yellow, stores prod/payments/db. An arrow labelled value copied in goes down to the second row: a Kubernetes Secret named db-creds, highlighted yellow, then a Pod volume at /etc/db-creds, then payments-api in black, which reads the password.](../images/kubernetes-secrets/1796028735880-853017339.png)

*Git describes where the secret lives. Only the cluster ever sees the value.*

```bash
kubectl get externalsecret db-creds -n payments
```

```plaintext
NAME       STORETYPE            STORE                 REFRESH INTERVAL   STATUS         READY
db-creds   ClusterSecretStore   aws-secrets-manager   1h                 SecretSynced   True
```

---

## 6. Updating and Rotating Secrets

Rotation is where the two ways of consuming a Secret behave very differently.

- **Volume mounts:** the kubelet updates the files on its own, usually within a minute or two of the Secret changing. The app must re read the file to notice.
- **Environment variables:** are set once when the container starts and never change. The Pod must restart to pick up a new value.
- **subPath mounts:** never receive updates, even though they are volumes. Avoid `subPath` for anything you plan to rotate.

When a restart is needed, do a rolling restart so traffic keeps flowing: `kubectl rollout restart deployment/payments-api -n payments`. Tools such as Stakater Reloader can trigger that restart automatically when a Secret changes.

For values that should never change, such as a licence key, set `immutable: true` on the Secret. Kubernetes then rejects edits and the kubelet stops watching it, which reduces API server load. To change it, delete and recreate it.

---

## 7. Yuvan's Leak, Fixed Properly

Here is the setup Yuvan rolled out over one week.

1. **Stop the bleeding:** delete the leaked access key in IAM, rotate the RDS password, and terminate the rogue instances.
2. **Move values to a store:** put the database credentials in AWS Secrets Manager at `prod/payments/db`.
3. **Remove keys entirely:** give pods IAM roles through IRSA, so no AWS access key lives in any Secret.
4. **Install ESO:** create the ClusterSecretStore and one ExternalSecret per app, all committed to Git.
5. **Mount, do not inject:** change `payments-api` to read the password from `/etc/db-creds` and reconnect when the file changes.
6. **Lock it down:** RBAC with `resourceNames`, deploy rights limited to CI, and GitHub secret scanning with push protection on every repository.

Three months later, Secrets Manager rotated the RDS password on schedule. ESO synced the new value, the kubelet updated the file, and the app reconnected. Total time: 12 minutes, with zero failed payments and nobody paged. The Git repository now contains no passwords at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is reversible by anyone, so access control is what protects a Secret.
- Reality: on self managed clusters, etcd stores Secrets unencrypted until you configure encryption at rest.
- Reality: anyone allowed to create Pods in a namespace can read its Secrets through a mount.
- Reality: a mounted Secret updates in place, but env vars only change after a restart.

**❌ Cons**

- Myth: Secret values are encrypted because they look scrambled.
- Myth: etcd always encrypts everything by default.
- Myth: if a user cannot run kubectl get secret, the Secret is safe from them.
- Myth: editing a Secret instantly updates every running app.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing Secret YAML to Git | Base64 values leak with the repo history | Commit ExternalSecret or SealedSecret objects only |
| Encoding with echo and no -n | A hidden newline breaks the password | Use echo -n or stringData |
| Granting get on all secrets | One service account can read every credential | Use resourceNames in Roles |
| Expecting env vars to rotate | Apps keep the old password and fail later | Mount as files or do a rollout restart |
| Printing secrets in logs or CI output | Values end up in log storage forever | Log key names only, mask CI variables |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets encrypted? | Base64 only by default; encryption at rest via EncryptionConfiguration or KMS |
| Env var or volume for a Secret? | Volumes update in place and avoid env leaks; env needs a restart |
| How do you keep Secrets out of Git? | Sealed Secrets, External Secrets Operator or the CSI driver |
| Who can read a Secret? | RBAC get on secrets, plus anyone who can create Pods in that namespace |
| How do you rotate a DB password? | Change it in the store, sync, reload from file or rolling restart |

#### A weak answer and a strong one

> Secrets are secure because Kubernetes encrypts them with base64, so we keep passwords in Secrets instead of ConfigMaps.

> Secrets are only base64 encoded, so the real protection is RBAC plus encryption at rest in etcd, ideally with a KMS provider. In my last setup the values lived in AWS Secrets Manager, the External Secrets Operator synced them into the cluster, and pods mounted them as files, so a password rotation took about 12 minutes with no restarts and nothing sensitive in Git.

The second answer corrects the base64 myth, names two layers of protection and ends with a real rotation story.

---

## 11. Try This Today

This needs only a laptop, about 30 minutes and a free kind cluster.

- **Start a cluster:** `kind create cluster --name secrets-lab`.
- **Create a Secret:** use `kubectl create secret generic` with two literals, then decode one value with `base64 -d` to see how little base64 protects.
- **Mount it:** run a Deployment that mounts the Secret as a volume and uses one key as an env var, like the YAML in section 3.
- **Watch the difference:** change the password with `kubectl edit secret`, wait two minutes, then compare `cat` on the file with `printenv` inside the pod.
- **Check access:** run `kubectl auth can-i get secrets --as=system:serviceaccount:default:default` and explain the answer.

---

## 12. Key Takeaways

- A Secret holds sensitive values, but base64 is encoding, not encryption.
- RBAC with resourceNames and encryption at rest in etcd are what actually protect Secrets.
- Volume mounts update in place; env vars need a restart; subPath mounts never update.
- Plain Secret YAML never belongs in Git; use the External Secrets Operator, Sealed Secrets or the CSI driver.
- Anyone who can create Pods in a namespace can read its Secrets, so guard deploy rights too.
- Next up is **Environment Variables**, which covers every way to pass settings into a container, from plain values to ConfigMaps, Secrets and the Downward API.
