# Secret Types

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-secret-types

Samar worked on the platform team of a logistics company in Pune that runs a live tracking app for about 4,000 delivery drivers. The app sat behind a Kubernetes Ingress on an EKS cluster, and its TLS certificate was due to expire on a Sunday. A teammate renewed it on Saturday night and loaded the new files with a quick `kubectl create secret generic shop-tls --from-file=cert.pem --from-file=key.pem`. The command worked. Nothing complained.

At 9:15 the next morning, drivers started reporting that the app showed a certificate warning and refused to sync. The ingress controller could not find the keys it expected, `tls.crt` and `tls.key`, so it quietly fell back to its own self signed default certificate. It took Samar 35 minutes to spot the cause: the Secret had the wrong type and the wrong key names. Kubernetes had a built in type that would have rejected that mistake on Saturday night, and nobody had used it.

![Map of this topic. A black header node says Secret Types and points to a dashed box with six parts in two rows. Top row: the type field and its required keys, in yellow. Opaque and TLS, app data and certificates. Registry logins, for private image pulls. Bottom row: login types, basic-auth and ssh-auth, in yellow. Token types, service account and bootstrap tokens. Interview questions, what they really ask, in grey.](../images/kubernetes-secret-types/1796028675094-123922697.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the type Field Actually Does

> 💡 **In one line**
> 
> The `type` field of a Kubernetes Secret declares what kind of data the Secret holds, and for the built in types the API server enforces that certain keys exist, so a malformed Secret is rejected at creation time instead of breaking a Pod or an Ingress later.

Every Secret has a `type`. If you do not set one, Kubernetes uses `Opaque`, which accepts any keys at all. The other built in types are contracts. A `kubernetes.io/tls` Secret must have `tls.crt` and `tls.key`. A `kubernetes.io/dockerconfigjson` Secret must have a `.dockerconfigjson` key holding valid JSON. The check runs inside the API server, so it applies whether the Secret comes from kubectl, Helm, Argo CD or a CI pipeline.

The type also tells other tools what to expect. Ingress controllers, Gateway implementations, cert-manager and the kubelet all look for specific keys in specific types. Picking the right type is a two second decision that turns a silent runtime failure into a loud error you see immediately.

---

## 2. The Built in Types at a Glance

| Type | Required keys | Who reads it | How you usually create it |
|---|---|---|---|
| Opaque | None, any keys | Your application | kubectl create secret generic |
| kubernetes.io/tls | tls.crt and tls.key | Ingress, Gateway, cert-manager | kubectl create secret tls |
| kubernetes.io/dockerconfigjson | .dockerconfigjson with valid JSON | kubelet during image pull | kubectl create secret docker-registry |
| kubernetes.io/dockercfg | .dockercfg (old format) | kubelet, legacy only | Avoid in new work |
| kubernetes.io/basic-auth | username or password, at least one | Apps and tools that need a login | YAML or generic with --type |
| kubernetes.io/ssh-auth | ssh-privatekey | Git sync tools, deploy jobs | YAML or generic with --type |
| kubernetes.io/service-account-token | Annotation naming the service account | Legacy clients needing a long lived token | YAML, token filled in by Kubernetes |
| bootstrap.kubernetes.io/token | token-id and token-secret by convention | kubeadm when nodes join | kubeadm token create |

All Secrets share the same limits whatever their type: data is base64 encoded, not encrypted, and one Secret can hold at most 1 MiB.

![Three Secret types, each pointing to the component that reads it. The kubernetes.io/tls type with tls.crt and tls.key, in yellow, points to the Ingress or Gateway that serves HTTPS. The dockerconfigjson type, a registry login stored as JSON, in yellow, points to the kubelet that pulls private images. The Opaque type with any keys you choose, in white, points to your app that reads env vars or files.](../images/kubernetes-secret-types/1796028676009-46523955.png)

*Each specialised type exists because some component expects exact key names.*

---

## 3. Opaque and TLS

#### Opaque, the generic default

```bash
kubectl create secret generic orders-db -n shop \
  --from-literal=DB_USER=orders_app \
  --from-literal=DB_PASSWORD='S3cure#Pass'
kubectl get secret orders-db -n shop
```

*The subcommand is called `generic`, but the object it creates has type `Opaque`.*

```plaintext
secret/orders-db created
NAME        TYPE     DATA   AGE
orders-db   Opaque   2      4s
```

Opaque is right for application credentials such as database passwords and API keys, where only your own code knows the key names.

#### kubernetes.io/tls, for certificates

```bash
kubectl create secret tls shop-tls -n shop \
  --cert=fullchain.pem --key=privkey.pem
```

*kubectl renames the files to the standard keys and also checks that the certificate and key belong together before sending anything.*

Written as YAML, the same Secret looks like this. Values under `data` are base64 encoded PEM text, shortened here.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: shop-tls
  namespace: shop
type: kubernetes.io/tls
data:
  tls.crt: LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUQ...
  tls.key: LS0tLS1CRUdJTiBQUklWQVRFIEtFWS0tLS0tCk1JSUV...
```

If you remove the `tls.key` line and apply it, the API server refuses. This is the output from a kind cluster running Kubernetes 1.34:

```plaintext
The Secret "shop-tls" is invalid: data[tls.key]: Required value
```

An Ingress then points at the Secret by name. Gateway API listeners reference the same kind of Secret through `certificateRefs`.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: tracking
  namespace: shop
spec:
  ingressClassName: nginx
  tls:
    - hosts:
        - track.fleetwise.in
      secretName: shop-tls
  rules:
    - host: track.fleetwise.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: tracking-api
                port:
                  number: 8080
```

*The Secret must live in the same namespace as the Ingress.*

> **Note**
> 
> The API server checks that tls.crt and tls.key exist. It does not check that they are valid certificates. kubectl create secret tls does a pairing check on your machine, which is one more reason to prefer it over hand written YAML.

---

## 4. Registry Credentials with dockerconfigjson

When an image lives in a private registry such as GitHub Container Registry, Harbor or GitLab, the kubelet needs a login before it can pull. That login goes into a `kubernetes.io/dockerconfigjson` Secret.

```bash
kubectl create secret docker-registry ghcr-cred -n shop \
  --docker-server=ghcr.io \
  --docker-username=fleetwise-ci \
  --docker-password="$GHCR_TOKEN"
kubectl get secret ghcr-cred -n shop -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d
```

*The second command decodes the stored JSON so you can confirm the server name. Read the token from an environment variable rather than typing it into shell history.*

```plaintext
{"auths":{"ghcr.io":{"username":"fleetwise-ci","password":"ghp_4f9X...","auth":"ZmxlZXR3aXNlLWNp..."}}}
```

A Pod uses it through `imagePullSecrets`, not through env vars or volumes:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: tracking-api
  namespace: shop
spec:
  imagePullSecrets:
    - name: ghcr-cred
  containers:
    - name: api
      image: ghcr.io/fleetwise/tracking-api:2.4.1
      ports:
        - containerPort: 8080
```

To avoid adding that block to every Deployment, attach the Secret to the namespace's service account once. Every new Pod using that service account then gets it automatically.

```bash
kubectl patch serviceaccount default -n shop \
  -p '{"imagePullSecrets":[{"name":"ghcr-cred"}]}'
```

```plaintext
serviceaccount/default patched
```

A wrong or expired token shows up as `ErrImagePull` and then `ImagePullBackOff`, with an *unauthorized* message in `kubectl describe pod`. On EKS, AKS and GKE with their own registries (ECR, ACR, Artifact Registry), nodes usually pull using cloud identity, so you often need no pull Secret at all for those.

---

## 5. basic-auth and ssh-auth

These two types have no kubectl shortcut. You write them as YAML, and `stringData` lets you type plain values that Kubernetes encodes for you.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: grafana-auth
  namespace: monitoring
type: kubernetes.io/basic-auth
stringData:
  username: admin
  password: Pune@2026Strong
---
apiVersion: v1
kind: Secret
metadata:
  name: git-deploy
  namespace: shop
type: kubernetes.io/ssh-auth
stringData:
  ssh-privatekey: |
    -----BEGIN OPENSSH PRIVATE KEY-----
    b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
    -----END OPENSSH PRIVATE KEY-----
```

*basic-auth needs at least one of username or password. ssh-auth needs ssh-privatekey. Never commit real values like these to Git.*

You can also use the generic subcommand with a type flag:

```bash
kubectl create secret generic grafana-auth -n monitoring \
  --type=kubernetes.io/basic-auth \
  --from-literal=username=admin \
  --from-literal=password="$GRAFANA_PASS"
```

The benefit is the same as with TLS. A typo like `user` instead of `username` in a Secret that has no password key fails immediately, and anyone reading `kubectl get secrets` knows at a glance what the Secret is for.

---

## 6. Service Account and Bootstrap Tokens

Before Kubernetes 1.24, every service account automatically got a `kubernetes.io/service-account-token` Secret holding a token that never expired. That is no longer the case. Pods now get short lived, automatically rotated tokens through a projected volume, and recent versions clean up unused legacy token Secrets.

For a quick token, for example to test a CI service account, ask the TokenRequest API directly:

```bash
kubectl create token ci-bot -n shop --duration=1h
```

If an old tool truly needs a long lived token, you can still create one on purpose. Kubernetes fills in `token`, `ca.crt` and `namespace` for you.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: ci-bot-token
  namespace: shop
  annotations:
    kubernetes.io/service-account.name: ci-bot
type: kubernetes.io/service-account-token
```

The `bootstrap.kubernetes.io/token` type lives in `kube-system` and is used by kubeadm when new nodes join a cluster. You rarely create it by hand; `kubeadm token create` does it.

> 💡 **Why the type still matters here**
> 
> A long lived service account token is a password to your cluster that never expires. Seeing the type kubernetes.io/service-account-token in a listing should make you ask who uses it and whether a short lived token would do.

---

## 7. How the Check Works, and Samar's Fix

![Validation flow in two rows. Top row: kubectl apply sends a Secret with a type, the API server reads the type field, and then checks the required keys for that type, highlighted in yellow. Bottom row: if all keys are present the Secret is stored in etcd, shown in black. If a key is missing it is rejected with a Required value error, shown in grey.](../images/kubernetes-secret-types/1796028676784-54999482.png)

*The check happens on the server, so every client gets the same protection.*

Two more rules are worth knowing. The `type` of an existing Secret cannot be changed; an update that tries returns `type: Invalid value: "kubernetes.io/tls": field is immutable`, so you delete and recreate it. And you can filter by type, which is handy in audits:

```bash
kubectl get secrets -n shop --field-selector type=kubernetes.io/tls
```

```plaintext
NAME       TYPE                DATA   AGE
shop-tls   kubernetes.io/tls   2      12m
```

Here is how Samar fixed the outage, and made sure it could not repeat:

1. **Confirm the cause:** `kubectl get secret shop-tls -n shop` showed type *Opaque* with keys `cert.pem` and `key.pem`.
2. **Recreate with the right type:** delete the Secret, then `kubectl create secret tls shop-tls --cert=fullchain.pem --key=privkey.pem -n shop`.
3. **Verify:** `curl -vI https://track.fleetwise.in` showed the real certificate with the new expiry date. Drivers were syncing again within two minutes.
4. **Automate renewals:** install cert-manager, which writes `kubernetes.io/tls` Secrets itself, so nobody renews by hand.
5. **Guard the pipeline:** manifests for certificates must declare `type: kubernetes.io/tls`, checked in code review.

---

## 8. Common Myths

**✅ Pros**

- Reality: the type changes validation and tells tools which keys to expect.
- Reality: every type is only base64 encoded; protection comes from RBAC and encryption at rest.
- Reality: the API server checks key names, not whether a certificate is valid.
- Reality: since 1.24, service accounts do not get long lived token Secrets automatically.

**❌ Cons**

- Myth: the type is just a label and Opaque works the same for everything.
- Myth: kubernetes.io/tls Secrets are encrypted more strongly than Opaque ones.
- Myth: a TLS Secret that applies cleanly must contain a working certificate.
- Myth: every service account still has a token Secret you can copy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Storing certificates in an Opaque Secret | Ingress cannot find tls.crt and serves a default certificate | Use kubectl create secret tls |
| Putting the pull Secret in another namespace | Pods fail with ImagePullBackOff | Create it in the same namespace as the Pods |
| Trying to edit the type in place | Update rejected as immutable | Delete and recreate the Secret |
| Creating long lived service account tokens by habit | A token that never expires leaks into scripts | Use kubectl create token or projected tokens |
| Typing passwords directly into commands | They end up in shell history | Read them from env vars or files |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What Secret types does Kubernetes provide? | Opaque, tls, dockerconfigjson, basic-auth, ssh-auth, service account token, bootstrap token |
| What does the type field change? | Server side checks for required keys, and what consuming tools expect |
| How does a Pod pull from a private registry? | dockerconfigjson Secret plus imagePullSecrets, or attached to the service account |
| Can you change a Secret's type? | No, the field is immutable; delete and recreate |
| What changed with service account tokens in 1.24? | No automatic long lived token Secrets; short lived projected tokens instead |

#### A weak answer and a strong one

> Secrets have types like Opaque and TLS. Opaque is the default and you can put anything in it.

> The type sets a contract. For kubernetes.io/tls the API server requires tls.crt and tls.key, for dockerconfigjson it requires valid JSON under .dockerconfigjson, while Opaque accepts anything. The type is immutable. In one incident a certificate was stored as Opaque with the wrong keys and the ingress served its default certificate, so now we create TLS Secrets only with kubectl create secret tls or cert-manager.

The strong answer explains what the type actually enforces, mentions immutability and connects it to a real failure.

---

## 11. Try This Today

This takes about 20 minutes on a free local cluster made with kind or minikube.

- **Make a certificate:** `openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout tls.key -out tls.crt -subj "/CN=demo.local"`.
- **Create it the right way:** `kubectl create secret tls demo-tls --cert=tls.crt --key=tls.key`, then `kubectl get secret demo-tls`.
- **Break it on purpose:** write a `kubernetes.io/tls` Secret YAML with only `tls.crt` and apply it. Read the error.
- **Try basic-auth:** create one with only a `user` key and see it rejected, then fix it to `username`.
- **Audit:** run `kubectl get secrets -A --field-selector type=kubernetes.io/service-account-token` and note what you find.

---

## 12. Key Takeaways

- The type field is a contract: built in types require specific keys, and the API server rejects Secrets that miss them.
- Opaque accepts anything and is for your own application data.
- Use kubernetes.io/tls for certificates and dockerconfigjson with imagePullSecrets for private registries.
- basic-auth and ssh-auth add structure for logins and keys; the type itself is immutable.
- No type is encrypted by default; base64 is only encoding.
- Next up is **ConfigMap vs Secret**, which compares the two objects side by side and shows exactly when each one is the right choice.
