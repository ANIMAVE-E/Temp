# Secrets

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-secrets-2

Kashvi was the only DevOps engineer at a digital lending startup in Gurugram. Fourteen services ran on an OpenShift cluster, and their database passwords lived in Secret YAML files in the same Git repo as the code. Nobody worried about it, because the values looked like random text. A teammate once said, "It is base64, so it is encoded, so it is fine."

One Wednesday an intern changed the repo visibility to public while setting up a demo, and it stayed public for 25 minutes. A secret scanning alert arrived within six minutes. Kashvi decoded one value with a single command and saw the production database password in plain text. Rotating credentials for all 14 services took the whole night and a 40 minute payments outage. The next morning the CTO asked Kashvi to fix how the company handles Secrets, end to end. This lesson is that fix.

![Map of this topic. A black header node reads Secrets and points to a dashed box with six parts. What a Secret is, sensitive data in its own object. Base64 is not encryption, anyone can decode it. Secret types, Opaque, TLS and registry. Using them in pods, env vars and tmpfs files. Creating Secrets, with the CLI, YAML and serving certificates. And protecting them, with RBAC and etcd encryption.](../images/openshift-secrets-2/1796024211263-495282560.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secret Is

> 💡 **In one line**
> 
> A Secret is a namespaced Kubernetes object for small pieces of sensitive data such as passwords, tokens and keys, kept separate from ConfigMaps so it can have tighter access rules, optional encryption in etcd and memory only delivery to pods.

A Secret looks almost the same as a ConfigMap: keys and values, used as environment variables or files. The difference is how the platform treats it. By default the `view` role cannot read Secrets, the kubelet only fetches Secrets for pods on its own node, Secret volumes live in memory, and OpenShift can encrypt them at rest in etcd.

Like ConfigMaps, a Secret must be in the same namespace as the pod and must stay under 1 MiB. OpenShift uses the standard Kubernetes Secret object, so what you learn here works on any cluster.

---

## 2. Secret Types

Every Secret has a `type`. The type tells Kubernetes which keys to expect and lets tools validate them.

| Type | Required keys | Typical use |
|---|---|---|
| Opaque | Any keys you like | Database passwords, API keys, app tokens |
| kubernetes.io/basic-auth | username, password | Credentials for HTTP basic auth or Git |
| kubernetes.io/ssh-auth | ssh-privatekey | Cloning private Git repos in builds |
| kubernetes.io/tls | tls.crt, tls.key | Certificates for routes and services |
| kubernetes.io/dockerconfigjson | .dockerconfigjson | Pulling images from a private registry |
| kubernetes.io/service-account-token | token, ca.crt, namespace | Long lived service account tokens, now rarely needed |

If you leave out `type`, the Secret becomes Opaque. A typed Secret is rejected when a required key is missing, which catches mistakes like a TLS Secret without its key file before any pod tries to use it.

Image pull secrets, TLS secrets and registry secrets each get their own topic later in this module. Here the focus is the Opaque Secret that holds an app's credentials.

---

## 3. Creating Secrets

Kashvi's first rule: the real password is never typed on the command line, where it lands in shell history. Read it from a file or a prompt instead.

```bash
read -rs DB_PASSWORD
printf '%s' "$DB_PASSWORD" > /tmp/db-password
oc create secret generic payments-db -n payments-prod \
  --from-literal=DB_USER=payments_app \
  --from-file=DB_PASSWORD=/tmp/db-password
rm -f /tmp/db-password
unset DB_PASSWORD
```

*read -s hides the input, and --from-file keeps the password out of the command line and out of history.*

```plaintext
secret/payments-db created
```

For a manifest, `stringData` lets you write plain values and the API server encodes them into `data` for you. This manifest is a template; the real value is set in the cluster, never committed.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: payments-db
  namespace: payments-prod
  labels:
    app: payments-api
type: Opaque
immutable: true
stringData:
  DB_USER: payments_app
  DB_PASSWORD: change-me-in-the-cluster-not-in-git
```

*payments-db.yaml. immutable: true blocks edits, so a change means a new Secret name and a rollout.*

#### Let OpenShift create one for you

For TLS between services, OpenShift can generate the certificate itself. Annotate a Service and the service CA operator creates a `kubernetes.io/tls` Secret with `tls.crt` and `tls.key`, and renews it before it expires.

```bash
oc annotate service payments-api service.beta.openshift.io/serving-cert-secret-name=payments-api-tls -n payments-prod
oc get secret payments-api-tls -n payments-prod
```

*Nobody ever handles the private key by hand.*

```plaintext
service/payments-api annotated
NAME               TYPE                DATA   AGE
payments-api-tls   kubernetes.io/tls   2      8s
```

---

## 4. Base64 Is Not Encryption

This is the line that caused Kashvi's night. Values under `data` are base64 encoded so binary content fits in YAML. Encoding is reversible by anyone, with no key.

```bash
oc get secret payments-db -n payments-prod -o jsonpath='{.data.DB_USER}' | base64 -d; echo
oc describe secret payments-db -n payments-prod
```

*The first line decodes a value. describe only shows sizes, which is why it is safe to paste in tickets.*

```plaintext
payments_app
Name:         payments-db
Namespace:    payments-prod
Labels:       app=payments-api
Annotations:  <none>

Type:  Opaque

Data
====
DB_PASSWORD:  32 bytes
DB_USER:      12 bytes
```

The same is true for the YAML you get from `oc get secret -o yaml`. Paste that output into a chat or a ticket and you have shared the password. When someone asks to see a Secret for debugging, share the `describe` output or the key names, never the values. If a value really must be checked, compare a hash such as `sha256sum` on both sides instead of printing it.

So the protection of a Secret does not come from the encoding. It comes from three things around it: who may read it, how it is stored in etcd, and how it reaches the pod.

![Path of a Secret in two rows. First row: oc create secret sends the value over TLS, the API server checks RBAC first, highlighted in yellow, and etcd stores it, encrypted only if encryption is enabled, also in yellow. Second row: the kubelet fetches it only for its own pods, it is placed in tmpfs in memory and never written to the node disk, and the container reads it as an env variable or a file, shown in black.](../images/openshift-secrets-2/1796024212388-122794772.png)

*Every hop is a place to protect. Base64 protects none of them.*

---

## 5. Using Secrets in Pods

Pods consume Secrets the same two ways as ConfigMaps. Here the password arrives as env vars and a database CA certificate as a read only file.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments-prod
spec:
  replicas: 2
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: quay.io/example/payments-api:3.2.0
          env:
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: payments-db
                  key: DB_USER
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: payments-db
                  key: DB_PASSWORD
          volumeMounts:
            - name: db-ca
              mountPath: /etc/payments/db-ca
              readOnly: true
      volumes:
        - name: db-ca
          secret:
            secretName: payments-db-ca
            defaultMode: 0400
```

*deployment.yaml for payments-api. defaultMode 0400 makes the mounted file readable only by its owner.*

```bash
oc set env deployment/payments-api --from=secret/payments-db -n payments-prod
oc exec deploy/payments-api -n payments-prod -- df -h /etc/payments/db-ca
```

*The second command shows that a Secret volume is a memory backed tmpfs.*

```plaintext
deployment.apps/payments-api updated
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           1.0G  8.0K  1.0G   1% /etc/payments/db-ca
```

The tmpfs size you see depends on the container memory limit; your numbers will differ. Updates follow the same rules as ConfigMaps: env vars need a restart, plain volume files refresh after a short delay, subPath files never do.

> **Note**
> 
> Env vars are easier, but they leak more easily: crash dumps, debug pages and child processes can all print the environment. For high value credentials, mounted files are the safer choice.

---

## 6. Protecting Secrets in OpenShift

#### Who can read them

The built in `view` role deliberately excludes Secrets. `edit` and `admin` can read them. Check before you grant a role.

```bash
oc auth can-i get secrets -n payments-prod --as=rohan.contractor
oc auth can-i get secrets -n payments-prod --as=system:serviceaccount:payments-prod:payments-api
```

```plaintext
no
no
```

The app's own service account does not need to read Secrets through the API at all, because the kubelet injects them. Only give that permission to a workload that truly calls the API, such as an operator.

#### How they are stored

By default etcd holds Secrets base64 encoded but not encrypted, so anyone with an etcd backup can read them. OpenShift can encrypt Secrets, ConfigMaps, routes and OAuth tokens at rest with one change.

![Enabling etcd encryption from top to bottom. oc patch apiserver cluster with encryption type aescbc, highlighted in yellow. The API server operators create keys and roll out pods. Existing resources are rewritten encrypted in etcd. Finally the Encrypted condition reports EncryptionCompleted, shown in black.](../images/openshift-secrets-2/1796024213896-283445139.png)

*One patch, then the operators do the slow part. On a large etcd it can take a while.*

```bash
oc patch apiserver cluster --type merge -p '{"spec":{"encryption":{"type":"aescbc"}}}'
oc get kubeapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}'
```

*aesgcm is also supported on current releases. Run the second command until the reason is EncryptionCompleted.*

```plaintext
EncryptionCompleted
All resources encrypted: secrets, configmaps
```

---

## 7. Kashvi's Fix, Step by Step

1. **Rotate first:** new database passwords for all 14 services, old ones revoked.
2. **Clean Git:** delete every Secret manifest with real values and add a secret scanning check to the pipeline.
3. **Create Secrets in the cluster** with `--from-file`, one Secret per service per namespace.
4. **Tighten roles:** contractors and testers get `view`, which cannot read Secrets.
5. **Turn on etcd encryption** with aescbc and wait for EncryptionCompleted.
6. **Mount high value credentials as files** with mode 0400 instead of env vars.

> 💡 **What changed**
> 
> Before, one public repo exposed every production password. After the fix, Git holds no real values, only people with edit rights in a namespace can read its Secrets, and even a stolen etcd backup is unreadable without the encryption keys. When the next audit came, Kashvi answered the Secrets section with three commands and their outputs.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is an encoding that anyone can reverse with one command.
- Reality: etcd encryption is off until you enable it on the apiserver resource.
- Reality: the view role cannot read Secrets, but edit and admin can.
- Reality: Secrets keep values out of images and Git; they are one layer, not the whole answer.

**❌ Cons**

- Myth: Secret values are encrypted because they look unreadable.
- Myth: OpenShift always encrypts Secrets in etcd by default.
- Myth: anyone with access to a namespace can read its Secrets.
- Myth: once something is a Secret, it is safe anywhere, including Git.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing Secret YAML with real values | Anyone who sees the repo can decode them | Keep templates only and create values in the cluster |
| Typing passwords in --from-literal | The value stays in shell history | Use --from-file or read -s |
| Giving testers the edit role | They can read every Secret in the namespace | Give view unless they must change resources |
| Putting a password in a ConfigMap | Readable by the view role and less protected | Move it to a Secret |
| Rotating a password without restarting pods | Apps keep using the old value from env vars | Roll the Deployment after every rotation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets encrypted? | Base64 only by default, etcd encryption must be enabled, aescbc or aesgcm in OpenShift |
| Secret vs ConfigMap? | Same shape, but Secrets get tighter RBAC, tmpfs mounts and encryption at rest |
| Env var or file for a password? | Files leak less and can update without restart; env vars need a rollout |
| How do you keep Secrets out of Git? | Templates only, secret scanning, external secret stores or sealed secrets |
| A password leaked. What do you do? | Rotate at the source first, update the Secret, roll pods, audit who read it |

#### A weak answer and a strong one

> Secrets are encrypted with base64, so they are safe to store in the repository with the deployment files.

> Secrets are only base64 encoded, so the real protection is RBAC, etcd encryption and how they reach pods. In OpenShift I enable aescbc on the apiserver resource and check the Encrypted condition, keep view for most people because it cannot read Secrets, and mount high value credentials as tmpfs files. We once had a repo go public for 25 minutes, so now no real values ever go into Git.

The strong answer corrects the base64 myth in its first sentence, which is exactly what interviewers are checking, then shows real controls and a real lesson learned.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. Both give you an `oc` login and a project to play in.

- **Create:** `oc create secret generic demo --from-literal=API_KEY=test123`.
- **Decode it:** `oc get secret demo -o jsonpath='{.data.API_KEY}' | base64 -d` and see how easy it is.
- **Use it:** deploy any small image and run `oc set env deployment/NAME --from=secret/demo`.
- **Mount it:** `oc set volume deployment/NAME --add --type=secret --secret-name=demo --mount-path=/etc/demo`, then check `df -h /etc/demo` inside the pod shows tmpfs.
- **On OpenShift Local:** enable aescbc encryption and watch the Encrypted condition change.

---

## 12. Key Takeaways

- Secrets hold sensitive data in their own object, with tighter defaults than ConfigMaps.
- Base64 is only encoding; real protection is RBAC, etcd encryption and tmpfs delivery.
- The view role cannot read Secrets, while edit and admin can, so choose roles carefully.
- Turn on etcd encryption with aescbc or aesgcm on the apiserver resource and confirm EncryptionCompleted.
- Never commit real Secret values to Git, and roll pods after every rotation.
- Next up is **Environment variables**, which looks closely at how OpenShift sets, overrides and inspects the environment of every container.
