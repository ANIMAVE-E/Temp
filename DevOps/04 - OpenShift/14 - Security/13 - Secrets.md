# Secrets

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-secrets

Kriti was a DevOps engineer at an insurance tech company in Chennai that processed about 15,000 health claims a day. The claims API and eleven other services ran on OpenShift 4.16 and shared one PostgreSQL user. Its password sat as a plain `value:` under `env` in twelve Deployment YAML files, in a Git repository that around 40 contractors from a vendor could read.

At 11:40 PM on a Thursday, GitHub secret scanning sent an alert. A contractor had pushed a fork of the repo to a public account. The database password was on the internet. Rotating it meant editing twelve files, merging twelve changes and waiting for twelve pipelines. Pods with the old password and pods with the new one ran side by side, and the claims portal threw errors for 50 minutes. The next morning, Kriti's manager asked a simple question: why was a password in a YAML file at all?

![Map of this topic. A black header node, Secrets, points to six parts in a dashed box. Creating secrets, types and base64, in yellow. Encryption in etcd, aescbc or aesgcm, in yellow. Using them in pods, files and environment variables. Rotation, change without downtime. Who can read them, RBAC and service accounts. And interview questions, what they really ask, in grey.](../images/openshift-secrets/1796024811446-337987169.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secret Is

> 💡 **In one line**
> 
> A Secret is a namespaced Kubernetes object that holds small pieces of sensitive data, such as passwords, tokens, keys and certificates, separately from the pod spec, so that access can be controlled by RBAC and the values can be changed without rebuilding images or editing Deployments.

A Secret is a set of keys and values, up to 1 MiB in total. Pods refer to it by name and receive the values as files or environment variables. The Deployment says *use the password from claims-db*; it never contains the password itself. That one change is what Kriti's team was missing.

Secrets are not magic vaults. By default they are only base64 encoded, and anyone with the right RBAC permissions can read them. Making them truly safe takes three more steps: tight RBAC, encryption in etcd and a rotation habit. This lesson covers all three.

---

## 2. Creating a Secret and Reading It Back

The safest way to create a Secret by hand is from a file, so the value never lands in your shell history.

```bash
printf 'DB_USER=claims_app\nDB_PASSWORD=Kx9#pLm2vQ7t\n' > db.env
oc create secret generic claims-db --from-env-file=db.env -n claims
rm -f db.env
oc get secret claims-db -n claims -o yaml
```

*In real use the password comes from a password manager, not from a printf in your terminal.*

On an OpenShift 4.16 cluster the output looks like this, trimmed; your metadata will differ.

```plaintext
apiVersion: v1
data:
  DB_PASSWORD: S3g5I3BMbTJ2UTd0
  DB_USER: Y2xhaW1zX2FwcA==
kind: Secret
metadata:
  name: claims-db
  namespace: claims
type: Opaque
```

Those strings look scrambled, but they are only base64. Anyone who can run `get` on the Secret can decode them in one step.

```bash
oc extract secret/claims-db -n claims --to=-
```

```plaintext
# DB_PASSWORD
Kx9#pLm2vQ7t
# DB_USER
claims_app
```

> **Note**
> 
> Base64 is an encoding, not encryption. It exists so binary data such as keystores fits safely into YAML and JSON. Treat a Secret's YAML exactly like the password itself.

#### Secret types you will meet

| Type | Holds | Created with |
|---|---|---|
| Opaque | Any keys and values, the default | oc create secret generic |
| kubernetes.io/tls | tls.crt and tls.key for a certificate | oc create secret tls --cert --key |
| kubernetes.io/dockerconfigjson | Registry login for pulling images | oc create secret docker-registry |
| kubernetes.io/basic-auth | username and password keys | YAML with that type |
| kubernetes.io/ssh-auth | ssh-privatekey, for example for Git clones in builds | oc create secret generic --type |

---

## 3. Using Secrets in Pods: Files or Environment Variables

A pod can receive a Secret in two ways. Here is the claims API using both, with the password as a file.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 4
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
          image: quay.io/surakshacover/claims-api:5.8.2
          env:
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: claims-db
                  key: DB_USER
            - name: DB_PASSWORD_FILE
              value: /etc/claims-db/DB_PASSWORD
          volumeMounts:
            - name: db-creds
              mountPath: /etc/claims-db
              readOnly: true
      volumes:
        - name: db-creds
          secret:
            secretName: claims-db
```

*The username arrives as an environment variable; the password arrives as a file the app reads at /etc/claims-db/DB_PASSWORD.*

You can make the same changes without editing YAML, which is handy for a quick test.

```bash
oc set env deployment/claims-api --from=secret/claims-db -n claims
oc set volume deployment/claims-api --add --name=db-creds --type=secret --secret-name=claims-db --mount-path=/etc/claims-db -n claims
```

*The first turns every key into an environment variable; the second mounts the Secret as files.*

|  | Environment variable | Mounted file |
|---|---|---|
| When the value updates | Only when the container restarts | Kubelet refreshes it, usually within a minute or two |
| Risk of leaking | Shows in crash dumps, debug output and child processes | Stays in a file only the app reads |
| Where it lives on the node | Process memory | tmpfs, in memory, never written to the node's disk |
| Works with subPath | Not applicable | Yes, but a subPath mount never updates |

![Path of a secret in two rows. First row, left to right: oc create secret sends the value over TLS, then the API server checks RBAC and encrypts it, in yellow, then etcd stores it encrypted. Second row: the kubelet fetches it only for pods on its node, then a tmpfs volume holds it in memory on the node, in yellow, then the app reads the file at /etc/claims-db, shown in black as the outcome.](../images/openshift-secrets/1796024812577-571829887.png)

*A Secret only reaches nodes that run a pod using it, and it stays in memory there.*

---

## 4. Who Can Read a Secret

RBAC is the real lock on a Secret. On OpenShift, the built in `view` role cannot read Secrets, but `edit` and `admin` can. A pod's service account has no access to Secrets through the API unless you grant it.

```bash
oc auth can-i get secrets -n claims --as=system:serviceaccount:claims:default
oc auth can-i get secrets -n claims --as=vendor-dev-07
```

*Check what a service account and a contractor account can do before an auditor does.*

```plaintext
no
yes
```

The second answer was the real problem: contractors had `edit` on the namespace. If a person or tool truly needs one Secret, grant exactly that one.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: read-claims-db
  namespace: claims
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["claims-db"]
    verbs: ["get"]
```

*resourceNames limits the rule to one Secret, and only get, not list or watch.*

> 💡 **A quiet back door**
> 
> Anyone who can create pods in a namespace can mount any Secret in that namespace and print it from inside the pod. Limiting who can deploy to a namespace is part of protecting its Secrets.

---

## 5. Encrypting Secrets in etcd

Without encryption at rest, Secrets sit in etcd in plain base64, and so do etcd backups. On self managed OpenShift clusters, encryption is off until you turn it on. It is one change on the cluster `APIServer` resource, and current 4.x releases support `aescbc` and `aesgcm`.

```bash
oc patch apiserver cluster --type=merge -p '{"spec":{"encryption":{"type":"aesgcm"}}}'
oc get kubeapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}{end}'
```

*Needs cluster admin. The operators rewrite existing objects, which can take 20 minutes or more on a large cluster.*

```plaintext
EncryptionCompleted
All resources encrypted: secrets, configmaps
```

OpenShift also encrypts route and OAuth token resources this way; check the `openshiftapiserver` and `authentication.operator` resources with the same jsonpath. The encryption keys are managed and rotated by the platform, and they are saved with etcd backups, so protect those backups as carefully as the cluster.

---

## 6. Rotating a Secret Without Downtime

Kriti's outage came from a messy rotation, not from the leak itself. A safe rotation lets the old and new passwords overlap for a few minutes.

![Rotation steps from top to bottom. Add the new password in the database while the old one still works. Update the Secret with oc apply from an env file, in yellow. Rollout restart so pods pick up the new value, in yellow. Check rollout status until all pods are ready. Finally, in black, revoke the old password so the leaked value becomes useless.](../images/openshift-secrets/1796024813371-534704362.png)

*Two valid passwords for a few minutes means no pod ever holds a wrong one.*

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="claims"
secret="claims-db"
env_file="${1:?usage: rotate.sh path/to/db.env}"
oc -n "$ns" create secret generic "$secret" --from-env-file="$env_file" --dry-run=client -o yaml | oc -n "$ns" apply -f -
oc -n "$ns" rollout restart deployment/claims-api
oc -n "$ns" rollout status deployment/claims-api --timeout=180s
rm -f "$env_file"
```

*rotate.sh: the dry run and apply pattern updates an existing Secret in place, then the rollout makes every pod use it.*

- **--dry-run=client -o yaml | oc apply -f -:** builds the new Secret locally and applies it, which works whether or not the Secret already exists.
- **rollout restart:** needed because environment variables never change in a running container.
- **rollout status:** waits until every new pod is ready, so you know when it is safe to revoke the old password.
- **immutable: true:** for Secrets that should never change, such as a versioned API key, set this field. Kubelets stop watching it, and nobody can edit it by mistake; you create a new Secret instead.

---

## 7. Kriti's Leak, Replayed Properly

1. **Remove the values from Git:** each Deployment now uses `secretKeyRef` and a mounted file, and the passwords were cleaned from the repo history.
2. **One Secret per service:** twelve database users with their own passwords, so one leak does not expose all twelve services.
3. **Tighten RBAC:** contractors moved from `edit` to `view` plus a deploy pipeline, and `oc auth can-i get secrets` now answers no for them.
4. **Encrypt etcd:** `aesgcm` turned on, and the Encrypted condition showed EncryptionCompleted the same afternoon.
5. **Script the rotation:** `rotate.sh` with the overlap pattern, tested on staging first.
6. **Plan the next step:** keeping Secret values out of Git entirely with an external secret store, which a later module covers.

Two months later a penetration tester found an old token in a log file. Kriti rotated it with the script in six minutes, during office hours, and no claim failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Secret values are only base64 encoded unless etcd encryption is turned on.
- Reality: RBAC and pod creation rights decide who can read a Secret, not the object type.
- Reality: mounted files refresh on their own, but environment variables need a restart.
- Reality: a Secret in Git is a leaked Secret, even in a private repo.

**❌ Cons**

- Myth: Secrets are encrypted by default, so they are safe to share.
- Myth: only cluster admins can ever see a Secret.
- Myth: updating a Secret instantly changes the value in every running pod.
- Myth: a Secret YAML is fine to commit because the values look scrambled.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain env values in the Deployment | The password lives in Git and every copy of the YAML | Use secretKeyRef or a mounted Secret |
| Committing Secret YAML to Git | Base64 values are readable by anyone with the repo | Create Secrets from a pipeline or a secret store |
| Using --from-literal with real passwords | The value stays in shell history | Use --from-env-file and delete the file |
| One shared password for many services | One leak forces a rotation everywhere | One Secret and one database user per service |
| Updating a Secret without a restart | Pods using env vars keep the old value | Run oc rollout restart after the change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets encrypted? | Base64 only by default, encryption at rest in etcd must be enabled, RBAC controls access |
| Env var or volume for a password? | Volume refreshes and leaks less; env needs a restart and can show up in dumps |
| How do you enable etcd encryption on OpenShift? | Patch the APIServer resource with aescbc or aesgcm, then check the Encrypted condition |
| Who can read a Secret? | edit and admin roles, anyone who can create pods in the namespace, never view |
| How do you rotate without downtime? | Overlap old and new credentials, update the Secret, rollout restart, then revoke the old one |

#### A weak answer and a strong one

> Secrets store passwords in encrypted form, so I put them in Secrets and commit the YAML with the app.

> A Secret keeps sensitive values out of the pod spec, but the data is only base64, so I enable aesgcm encryption on the OpenShift APIServer and limit get on Secrets through RBAC, remembering that anyone who can create pods can mount them. I mount passwords as files rather than env vars and rotate with an overlap: new credential, update the Secret, rollout restart, then revoke the old one. Secret values never go into Git.

The strong answer corrects the base64 myth, covers access, storage and rotation, and shows the order of steps that avoids an outage.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create one:** make a Secret with `--from-env-file`, then read it back with `oc get -o yaml` and `oc extract` to see base64 for yourself.
- **Mount it:** deploy any UBI image with the Secret mounted at `/etc/demo` and run `oc rsh` then `cat /etc/demo/DB_PASSWORD`.
- **Watch it change:** update the Secret, wait two minutes and read the file again, then compare with an env var that did not change.
- **Check access:** run `oc auth can-i get secrets` as your user and as the default service account.

---

## 12. Key Takeaways

- A Secret keeps sensitive values out of the pod spec and lets RBAC control who reads them.
- Secret data is only base64; turn on aescbc or aesgcm encryption for etcd on the APIServer resource.
- view cannot read Secrets, but edit, admin and anyone who can create pods in the namespace can.
- Mounted Secret files refresh on their own and stay in tmpfs; environment variables need a restart.
- Rotate with an overlap: new credential, update, rollout restart, then revoke the old one.
- Next up is **ConfigMaps**, which covers the non secret side of configuration and how to keep the two cleanly apart.
