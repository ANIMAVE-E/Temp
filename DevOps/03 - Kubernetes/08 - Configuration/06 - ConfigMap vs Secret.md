# ConfigMap vs Secret

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-configmap-vs-secret

Vanya was the only DevOps engineer at an edtech company in Hyderabad with about 2 lakh paying learners. The company was preparing for a security audit before a funding round, and the auditor's first scan of the cluster took ten minutes and produced an uncomfortable report: 14 passwords and API keys stored in ConfigMaps across 6 namespaces, including the database password and the payment gateway key for the payments service.

Nobody had done it on purpose. A developer had copied an old `payments-config` ConfigMap, added `DB_PASSWORD` next to `LOG_LEVEL`, and it worked. But 30 developers had the read only `view` role on that namespace, which can read every ConfigMap. The same YAML also sat in the GitOps repository in plain text. The auditor gave Vanya two weeks to fix it. The fix needed a clear answer to a simple question: what actually belongs in a ConfigMap, and what belongs in a Secret?

![Map of this topic. A black header node says ConfigMap vs Secret and points to a dashed box with six parts in two rows. Top row: same shape, keys, env vars and files, in yellow. Side by side, storage, RBAC and limits. What Secret adds, tmpfs, RBAC and encryption. Bottom row: updates, env vars versus mounted files, in yellow. Choosing well, Vanya's audit cleanup. Interview questions, what they really ask, in grey.](../images/kubernetes-configmap-vs-secret/1796028887654-392187454.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Objects, One Job

> 💡 **In one line**
> 
> A ConfigMap holds non sensitive settings and a Secret holds sensitive values; both deliver key value data to Pods as environment variables or files, but Secrets get separate RBAC, can be encrypted at rest and are kept off node disks, so the choice depends on what happens if the value leaks.

Both objects solve the same problem: keep configuration out of the container image, so one image can run in dev, staging and production with different settings. Both are namespaced, both hold up to 1 MiB, and a Pod consumes them in almost exactly the same way.

The difference is about intent and the protections Kubernetes and your cluster setup attach to that intent. A Secret is not magic. Its values are only base64 encoded. What makes it safer is everything around it.

![Decision flow. A black node, a config value needed by the app, leads to a yellow node: ask one question, is it harmful if it leaks? The answer no leads to a white ConfigMap node for log level, URLs and flags. The answer yes leads to a yellow Secret node for passwords, keys and tokens. Both lead to a black node: the same Pod spec, as env vars or files.](../images/kubernetes-configmap-vs-secret/1796028889289-73485386.png)

*One question decides it. The consumption side looks the same either way.*

---

## 2. Side by Side

|  | ConfigMap | Secret |
|---|---|---|
| Meant for | Log levels, URLs, feature flags, config files | Passwords, API keys, tokens, private keys |
| Value format | Plain text in data, raw bytes in binaryData | Base64 in data, plain text accepted in stringData |
| Size limit | 1 MiB | 1 MiB |
| Type field | None | Opaque, tls, dockerconfigjson and others |
| Built in view role can read it | Yes | No |
| kubectl describe shows values | Yes | No, only byte counts |
| On the node when mounted | Written to the node's disk | Kept in tmpfs, in memory |
| Encryption at rest | Possible but rarely configured | The usual target of encryption config |
| immutable field | Supported | Supported |

---

## 3. Creating Each One

```bash
kubectl create configmap payments-config -n payments \
  --from-literal=LOG_LEVEL=info \
  --from-literal=DB_HOST=payments-db.internal.learnhub.in
kubectl create secret generic payments-db -n payments \
  --from-literal=DB_USER=payments_ro \
  --from-literal=DB_PASSWORD="$DB_PASSWORD"
```

*Same flags, different object. The password comes from an environment variable so it never lands in shell history.*

Now describe both. The outputs below are from a kind cluster on Kubernetes 1.34.

```bash
kubectl describe configmap payments-config -n payments
kubectl describe secret payments-db -n payments
```

```plaintext
Name:         payments-config
Namespace:    payments
Labels:       <none>
Annotations:  <none>

Data
====
DB_HOST:
----
payments-db.internal.learnhub.in

LOG_LEVEL:
----
info

BinaryData
====

Events:  <none>

Name:         payments-db
Namespace:    payments
Labels:       <none>
Annotations:  <none>

Type:  Opaque

Data
====
DB_PASSWORD:  18 bytes
DB_USER:      11 bytes
```

The ConfigMap prints its values. The Secret prints only sizes. That small difference matters when someone shares a terminal on a call or pastes output into a ticket. Anyone with `get` on Secrets can still decode them with `-o jsonpath` and `base64 -d`, so treat describe as a courtesy, not a lock.

---

## 4. Consuming Both in One Deployment

A real Deployment usually uses both. Settings come from a ConfigMap, the password from a Secret key, and a key file from a Secret volume.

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
          image: ghcr.io/learnhub/payments-api:3.8.0
          envFrom:
            - configMapRef:
                name: payments-config
          env:
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: payments-db
                  key: DB_PASSWORD
          volumeMounts:
            - name: gateway-key
              mountPath: /etc/payments/keys
              readOnly: true
      volumes:
        - name: gateway-key
          secret:
            secretName: payments-gateway
            defaultMode: 0400
```

*`envFrom` loads every key of the ConfigMap as a variable. `secretKeyRef` picks one key. The Secret volume becomes files with permission 0400.*

- **configMapRef and secretRef:** load all keys as environment variables.
- **configMapKeyRef and secretKeyRef:** load a single key into a named variable.
- **configMap and secret volumes:** turn each key into a file under the mount path.
- **projected volume:** merges ConfigMaps, Secrets and other sources into one directory.

Both references also accept `optional: true`. Without it, a Pod that points at a missing ConfigMap or Secret stays in `CreateContainerConfigError` and never starts. With it, the Pod starts and the value is simply absent. Use optional only for values your app can truly live without, such as a feature flag file, never for a database password.

Files are often safer than env vars for secrets. Environment variables can leak through crash dumps, debug endpoints that print the environment, and child processes that inherit them.

---

## 5. What a Secret Really Adds

![Path of a Secret to a container in two rows. Top row: etcd, where data is encrypted at rest if that is configured. Then the API server, which applies RBAC on get secrets, highlighted in yellow. Then the kubelet, which receives the Secret only on nodes that run a Pod needing it. Bottom row: a tmpfs mount held in node memory, in yellow, then the container that reads the file, in black.](../images/kubernetes-configmap-vs-secret/1796028890845-521977537.png)

*Every hop has its own control. Base64 is not one of them.*

- **Separate RBAC:** permissions on `secrets` are granted separately from `configmaps`. The built in `view` ClusterRole deliberately leaves Secrets out.
- **Encryption at rest:** the API server can encrypt Secrets before writing them to etcd, using an EncryptionConfiguration or a KMS provider. Managed services such as EKS, AKS and GKE offer KMS based envelope encryption.
- **Only where needed:** the kubelet fetches a Secret only for Pods scheduled on its node.
- **tmpfs on the node:** mounted Secrets live in memory, not on the node's disk.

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
              secret: c2VjcmV0LWtleS0zMi1ieXRlcy1sb25nLWZvci1hZXM=
      - identity: {}
```

*On a self managed cluster this file is passed to kube-apiserver with --encryption-provider-config. Generate a real 32 byte key with head -c 32 /dev/urandom | base64, and prefer a KMS provider in production.*

Check the RBAC difference yourself. Here a user bound to the `view` role in the payments namespace is tested:

```bash
kubectl auth can-i get configmaps -n payments --as=intern@learnhub.in
kubectl auth can-i get secrets -n payments --as=intern@learnhub.in
```

```plaintext
yes
no
```

> 💡 **The honest picture**
> 
> A Secret is only as safe as your RBAC, your etcd encryption and your Git hygiene. A Secret committed to Git in plain YAML is no safer than a ConfigMap. Tools like Sealed Secrets, External Secrets Operator and the Secrets Store CSI Driver exist to fix that gap.

---

## 6. Updates and Immutability

Both objects behave the same way when they change, and this catches many teams out.

| How the Pod uses it | What happens after an update |
|---|---|
| Environment variables | Nothing. Values are read once at container start; restart the Pods |
| Mounted volume | Files refresh automatically, usually within a minute or two |
| Volume with subPath | Never refreshed; restart the Pods |
| immutable: true | Data cannot change at all; create a new object with a new name |

```bash
kubectl rollout restart deployment/payments-api -n payments
```

```plaintext
deployment.apps/payments-api restarted
```

Helm users often add a checksum of the ConfigMap or Secret as a Pod template annotation. When the data changes, the checksum changes, the Pod template changes, and Kubernetes rolls the Deployment automatically. Tools like Stakater Reloader do the same job by watching for changes and triggering restarts.

Marking an object immutable protects against accidental edits and reduces load on the API server, because kubelets stop watching it. A common pattern is versioned names:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: payments-config-v7
  namespace: payments
immutable: true
data:
  LOG_LEVEL: info
  DB_HOST: payments-db.internal.learnhub.in
  DB_NAME: payments
```

---

## 7. Vanya's Cleanup

With the rules clear, Vanya fixed all 14 findings in four working days instead of two weeks.

1. **Find them:** searched every ConfigMap for key names containing PASSWORD, KEY, TOKEN or SECRET using `kubectl get configmaps -A -o yaml` and grep.
2. **Rotate first:** every exposed password and API key was changed at the source, because moving a leaked value does not un-leak it.
3. **Move them:** new values went into Secrets, and Deployments switched from `configMapKeyRef` to `secretKeyRef`. App code did not change.
4. **Fix Git:** plain Secret YAML was removed from the repo and replaced with External Secrets Operator resources pointing at AWS Secrets Manager.
5. **Lock it down:** encryption at rest was confirmed on the cluster, and developers kept `view`, which cannot read Secrets.

The re-scan came back with zero findings, and the auditor signed off.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is encoding; anyone with read access decodes it in one command.
- Reality: the protection comes from RBAC, encryption at rest and keeping YAML out of Git.
- Reality: both refresh mounted files and neither refreshes env vars.
- Reality: a value that is harmless if leaked is fine in a ConfigMap and easier to debug.

**❌ Cons**

- Myth: Secrets are encrypted just because they are Secrets.
- Myth: moving a password into a Secret makes it safe by itself.
- Myth: Secrets reload automatically but ConfigMaps do not.
- Myth: put everything in Secrets to be on the safe side.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passwords in a ConfigMap | Anyone with the view role can read them | Use a Secret and rotate the old value |
| Committing Secret YAML to Git | Base64 values are readable by everyone with repo access | Use Sealed Secrets or External Secrets Operator |
| Expecting env vars to update | Pods keep old values after an edit | Roll out a restart or mount as files |
| Using subPath for config files | Mounted file never refreshes | Mount the whole directory |
| Everything in Secrets | Harder debugging, broader Secret access requests | Keep plain settings in ConfigMaps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Difference between ConfigMap and Secret? | Sensitive vs non sensitive, separate RBAC, tmpfs, encryption at rest, same consumption |
| Are Secrets encrypted? | Base64 only by default; encryption at rest needs EncryptionConfiguration or KMS |
| Do Pods see updated values? | Mounted files yes, env vars and subPath no |
| How do you keep Secrets out of Git? | Sealed Secrets, External Secrets Operator, Secrets Store CSI Driver |
| What does immutable do? | Blocks changes and lets kubelets stop watching |

#### A weak answer and a strong one

> ConfigMap is for normal data and Secret is for secret data because Secrets are encrypted.

> They are consumed the same way, so the choice is about what happens on a leak. Secrets are only base64 encoded, but they get separate RBAC, the view role cannot read them, kubelets keep them in tmpfs, and we turn on KMS encryption at rest. In an audit I moved 14 credentials out of ConfigMaps, rotated them first, and used External Secrets Operator so nothing sensitive sits in Git.

The strong answer corrects the encryption myth, names the real protections and shows a practical migration with rotation.

---

## 11. Try This Today

About 20 minutes on a free kind or minikube cluster.

- **Create both:** a ConfigMap with `LOG_LEVEL=debug` and a Secret with `API_KEY=test123`.
- **Compare:** run `kubectl describe` on both, then decode the Secret with `kubectl get secret NAME -o jsonpath='{.data.API_KEY}' | base64 -d`.
- **Watch updates:** mount the ConfigMap as a volume and also load it with envFrom. Edit it and see which one changes inside the Pod.
- **Test RBAC:** bind a test user to the `view` ClusterRole and run `kubectl auth can-i` for both objects.

---

## 12. Key Takeaways

- ConfigMaps hold settings that are harmless if leaked; Secrets hold anything that is not.
- Both are consumed the same way, as env vars, single keys or mounted files.
- Secrets are only base64 encoded; their safety comes from RBAC, encryption at rest, tmpfs and keeping them out of Git.
- Mounted files refresh after an update, env vars and subPath mounts do not.
- When moving a leaked value into a Secret, rotate it first.
- Next up is **Volumes**, which starts the storage module and shows how Pods get disks and shared directories that outlive a container restart.
