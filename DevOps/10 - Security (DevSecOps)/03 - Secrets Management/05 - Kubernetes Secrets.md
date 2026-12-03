# Kubernetes Secrets

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-kubernetes-secrets

Agastya ran the platform team at a grocery delivery startup in Hyderabad. Their self managed Kubernetes cluster had 3 control plane nodes, 22 workers and 186 Secrets: database passwords, the Razorpay key, Firebase credentials and TLS certificates. Every night a cron job took an etcd snapshot of about 4 GB and copied it to a shared storage bucket for disaster recovery.

During a routine access review, an analyst on the data team mentioned, quite innocently, that they could see "some backup files" in that bucket. Agastya downloaded one snapshot to a laptop and ran `strings` on it. Within a minute the production Postgres password was on the screen, followed by the payment gateway key. The Secrets had never been encrypted. They were base64 at best, and inside etcd most of the values sat there as plain bytes. Eleven people outside the platform team had read access to that bucket.

![Map of this topic. A black header node reads Kubernetes Secrets and points to six parts. The Secret object, types, data and stringData. Into the pod, volume or env variable. Base64 is not security, what etcd really holds. Encryption at rest, etcd and KMS v2. Who can read them, RBAC and pod creation. And interview questions, what they really ask.](../images/security-devsecops-kubernetes-secrets/1796026190848-180934509.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Kubernetes Secret Is

> 💡 **In one line**
> 
> A Kubernetes Secret is an API object that holds a small amount of sensitive data, up to 1 MiB, so pods can use passwords, tokens and certificates without baking them into images or manifests; it is stored in etcd and is not encrypted unless you configure encryption at rest.

A Secret looks a lot like a ConfigMap. The difference is intent: Kubernetes treats Secrets a little more carefully. The kubelet keeps them in memory backed storage on nodes, only sends them to nodes that run a pod using them, and you can lock them down separately with RBAC and encryption.

Common built in types you will see in real clusters:

| Type | Used for | Required keys |
|---|---|---|
| Opaque | Any app secret, the default | None, any keys you choose |
| kubernetes.io/tls | TLS certificate and private key for Ingress | tls.crt and tls.key |
| kubernetes.io/dockerconfigjson | Pulling images from a private registry | .dockerconfigjson |
| kubernetes.io/basic-auth | Username and password pairs | username, password |
| kubernetes.io/service-account-token | Long lived service account tokens (legacy) | Filled in by Kubernetes |

---

## 2. Creating Secrets the Right Way

You can create a Secret with `kubectl` or a manifest. Prefer reading values from files, so the password never lands in your shell history.

```bash
kubectl create namespace payments
kubectl create secret generic payments-db \
  --namespace payments \
  --from-literal=username=payments_app \
  --from-file=password=./db-password.txt
```

*`--from-file=password=...` sets the key name to `password` and reads the value from the file.*

```plaintext
namespace/payments created
secret/payments-db created
```

In a manifest, `data` takes base64 values and `stringData` takes plain text that the API server encodes for you. Never commit either form to Git as is; the previous topic showed how to encrypt it first with SOPS.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: razorpay
  namespace: payments
type: Opaque
immutable: true
stringData:
  keyId: rzp_live_XXXXXXXXXXXX
  keySecret: replace-me-from-sops
```

*`immutable: true` stops accidental edits and lets the kubelet stop watching for changes, which reduces load on the API server in big clusters.*

---

## 3. Base64 Is Not Security

Anyone who can read a Secret through the API gets the value in one line.

```bash
kubectl get secret payments-db -n payments \
  -o jsonpath='{.data.password}' | base64 -d
```

*`jsonpath` picks one key, and `base64 -d` decodes it. No key or password is involved.*

```plaintext
Gx7!pQ2rLw9#vB4m
```

Then there is etcd itself. Kubernetes stores each Secret under a key like `/registry/secrets/<namespace>/<name>`. Without encryption at rest, anyone with an etcd snapshot, etcd client certificates or the control plane disk can read every Secret in the cluster. That was exactly Agastya's bucket.

> **Note**
> 
> `kubectl describe secret` only shows key names and sizes, such as `password: 16 bytes`. That is a display choice, not protection. `kubectl get -o yaml` shows the full values.

---

## 4. Getting a Secret Into a Pod

![How a Secret reaches a container, in two rows. Top row: kubectl apply sends a Secret manifest to the API server, highlighted in yellow, which does the RBAC check and encryption, then etcd stores the bytes. An arrow goes from the API server down to the second row: the kubelet fetches Secrets for its own pods, then a tmpfs volume or env variable, highlighted in yellow, then the container, a black node, reads the value.](../images/security-devsecops-kubernetes-secrets/1796026191665-730882859.png)

*Only the kubelet on a node running the pod receives the Secret, and volumes live in memory, not on disk.*

There are two ways to hand a Secret to a container. This Deployment shows both.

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
      automountServiceAccountToken: false
      containers:
        - name: api
          image: registry.example.in/payments-api:2.14.0
          env:
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: payments-db
                  key: username
          volumeMounts:
            - name: db-creds
              mountPath: /etc/secrets/db
              readOnly: true
      volumes:
        - name: db-creds
          secret:
            secretName: payments-db
            defaultMode: 0400
            items:
              - key: password
                path: password
```

*The username comes in as an env variable; the password is mounted as the read only file `/etc/secrets/db/password`.*

|  | Environment variable | Mounted volume |
|---|---|---|
| Where it lives | Process environment | tmpfs file inside the container |
| Updates when the Secret changes | No, needs a pod restart | Yes, after the kubelet sync (not with subPath) |
| Leak risk | Higher: crash dumps, debug pages, child processes | Lower: app reads it only when needed |
| File permissions | Not applicable | Set with defaultMode, such as 0400 |
| Best for | Non critical settings, legacy apps | Passwords, keys, certificates |

---

## 5. Turning On Encryption at Rest

On a self managed cluster, you tell the API server how to encrypt Secrets before they reach etcd with an `EncryptionConfiguration` file.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - kms:
          apiVersion: v2
          name: aws-kms
          endpoint: unix:///var/run/kmsplugin/socket.sock
          timeout: 3s
      - aescbc:
          keys:
            - name: key1
              secret: eQlkoWPAc/rHEWhkpID3mT6r4JsRR9+tNiluo1UPbeI=
      - identity: {}
```

*The first provider encrypts new writes. The others are tried for reads, which lets you migrate. `identity` means plaintext and must stay last. Generate a real aescbc key with `head -c 32 /dev/urandom | base64`.*

Save it as `/etc/kubernetes/enc/enc.yaml` on every control plane node and add `--encryption-provider-config=/etc/kubernetes/enc/enc.yaml` to the kube-apiserver static pod manifest, with a matching volume mount. KMS v2 is stable since Kubernetes 1.29 and is the recommended provider; it uses the same envelope pattern you saw in Secret Encryption.

![KMS v2 encryption in two rows. Top row: the API server gets a Secret, then a data key, highlighted in yellow, encrypts the object, then etcd stores bytes that start with k8s:enc:kms:v2. An arrow goes from the data key down to the second row: the KMS plugin on a local unix socket passes it to the cloud KMS key, a black node, which wraps the data key.](../images/security-devsecops-kubernetes-secrets/1796026192338-662401585.png)

*etcd only ever sees ciphertext. The key that can unwrap it stays in the cloud KMS.*

Existing Secrets stay as they were until they are written again. Rewrite all of them, then check etcd directly.

```bash
kubectl get secrets --all-namespaces -o json | kubectl replace -f -

sudo ETCDCTL_API=3 etcdctl \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/secrets/payments/payments-db | hexdump -C | head -3
```

*On a kubeadm control plane node. The stored value should now start with an encryption prefix instead of readable text.*

```plaintext
00000000  2f 72 65 67 69 73 74 72  79 2f 73 65 63 72 65 74  |/registry/secret|
00000010  73 2f 70 61 79 6d 65 6e  74 73 2f 70 61 79 6d 65  |s/payments/payme|
00000020  6e 74 73 2d 64 62 0a 6b  38 73 3a 65 6e 63 3a 6b  |nts-db.k8s:enc:k|
```

On managed clusters the picture is different. Amazon EKS on Kubernetes 1.28 and later applies KMS envelope encryption to Kubernetes API data by default, and you can use your own customer managed key. GKE encrypts data at rest and offers application layer Secrets encryption with Cloud KMS. AKS supports KMS etcd encryption with Azure Key Vault when you turn it on. Always check what your provider does rather than assuming.

---

## 6. Who Can Actually Read a Secret

Encryption at rest protects etcd and its backups. It does nothing against someone the API server trusts. These are the real paths to a Secret:

- **get, list or watch on secrets:** `list` returns full values too, not just names. Many teams forget this.
- **Creating pods in the namespace:** anyone who can create a pod or Deployment can mount any Secret in that namespace and print it.
- **Node access:** root on a node can read Secrets mounted for pods on that node.
- **etcd access:** snapshots, client certificates and control plane disks.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: read-razorpay-only
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["razorpay"]
    verbs: ["get"]
```

*A narrow Role: one named Secret, `get` only, no `list` or `watch`.*

```bash
kubectl auth can-i list secrets -n payments \
  --as=system:serviceaccount:payments:default
```

*Check what a service account can do before an attacker does.*

```plaintext
no
```

> 💡 **Where the next tools fit**
> 
> Native Secrets are fine for delivery into pods. For storing the source of truth, teams add a layer: Sealed Secrets or SOPS to keep encrypted values in Git, or the External Secrets Operator and the Secrets Store CSI Driver to pull values from Vault, AWS Secrets Manager or Azure Key Vault. Kubernetes stays the last mile, not the vault.

---

## 7. Agastya's Cluster, Fixed Properly

1. **Close the leak:** remove the data team from the backup bucket and rotate all 186 Secrets, starting with payment and database credentials.
2. **Encrypt etcd:** deploy the AWS KMS plugin and an EncryptionConfiguration with a KMS v2 provider on all 3 control plane nodes.
3. **Rewrite everything:** run `kubectl get secrets -A -o json | kubectl replace -f -` and confirm the `k8s:enc:kms:v2` prefix in etcd.
4. **Tighten RBAC:** remove `list` and `watch` on Secrets from 9 developer roles and use `resourceNames` for apps.
5. **Switch to volumes:** move passwords from env variables to read only mounts with mode 0400.
6. **Encrypt the source:** keep Secret manifests in Git only as SOPS encrypted files.

Three weeks later Agastya repeated the test from that afternoon: download last night's snapshot, run `strings`, search for the Postgres password. Nothing came back except the key path and a block of ciphertext. The analyst who had found the gap got a thank you note in the engineering all hands.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is an encoding; anyone with read access decodes it in one command.
- Reality: list on secrets returns every value, not just the names.
- Reality: encryption at rest protects etcd and backups, while RBAC protects the API.
- Reality: mounted Secret files update after a kubelet sync, env variables do not.

**❌ Cons**

- Myth: Kubernetes Secrets are encrypted because they look scrambled.
- Myth: giving list access is harmless because it only shows names.
- Myth: once etcd is encrypted, RBAC on Secrets matters less.
- Myth: changing a Secret instantly updates every pod using it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing Secret YAML to Git | Every clone holds base64 passwords | Encrypt with SOPS or Sealed Secrets first |
| Granting list on secrets for dashboards | Users can dump every value in the namespace | Grant get with resourceNames only |
| Enabling encryption but not rewriting | Old Secrets stay unencrypted in etcd | Run kubectl replace on all Secrets |
| Putting identity first in providers | New Secrets are written in plaintext | Put kms or aescbc first, identity last |
| Mounting with subPath and expecting updates | Pods keep the old value forever | Mount the whole volume or restart pods |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets encrypted? | Base64 only by default; encryption at rest needs EncryptionConfiguration or a provider default |
| Env variable or volume? | Volume for sensitive values: tmpfs, file permissions, live updates |
| Who can read a Secret? | get, list, watch, pod creation in the namespace, node root, etcd access |
| How do you enable encryption at rest? | EncryptionConfiguration, KMS v2, API server flag, rewrite existing Secrets |
| How do you keep Secrets in Git? | SOPS, Sealed Secrets, or External Secrets Operator with a real secrets store |

#### A weak answer and a strong one

> Kubernetes Secrets are secure because they are encoded and only the pod can see them.

> By default a Secret is base64 in the API and can sit unencrypted in etcd, so I turn on encryption at rest with a KMS v2 provider and rewrite existing Secrets. I limit RBAC to get on named Secrets, since list exposes values and anyone who can create pods can mount them. Apps read passwords from read only volumes, and the source of truth lives in a secrets manager or SOPS files.

---

## 11. Try This Today

Use kind on your laptop, which is free and takes about 15 minutes.

- **Create a cluster:** `kind create cluster --name secrets-lab`.
- **Create a Secret:** `kubectl create secret generic demo --from-literal=token=hello123`.
- **Read it back:** decode it with the `jsonpath` and `base64 -d` command from section 3.
- **Look inside etcd:** `kubectl -n kube-system exec etcd-secrets-lab-control-plane -- etcdctl --cacert /etc/kubernetes/pki/etcd/ca.crt --cert /etc/kubernetes/pki/etcd/server.crt --key /etc/kubernetes/pki/etcd/server.key get /registry/secrets/default/demo` and find `hello123` in plain text.
- **Check RBAC:** run `kubectl auth can-i list secrets --as=system:serviceaccount:default:default`.

---

## 12. Key Takeaways

- A Secret is an API object for small sensitive values, up to 1 MiB, delivered to pods by the kubelet.
- Base64 is not encryption; without encryption at rest, etcd snapshots expose every Secret.
- Use EncryptionConfiguration with a KMS v2 provider, then rewrite existing Secrets.
- Prefer read only volume mounts over env variables for passwords and keys.
- list access and pod creation rights can expose Secrets as much as get does.
- Next up is **HashiCorp Vault (Basics)**, which shows how a dedicated secrets manager stores, controls and issues secrets that Kubernetes can then consume.
