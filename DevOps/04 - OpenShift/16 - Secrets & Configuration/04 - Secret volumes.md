# Secret volumes

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-secret-volumes

Ishita was an SRE at a digital lending startup in Hyderabad. Six services ran on OpenShift, 38 pods in all, and every one of them got its database password from an environment variable. The security team rotated database passwords every 30 days. Rotation night meant updating six Secrets and restarting every Deployment at 1 AM, which took about 50 minutes and two people.

In October one Deployment was missed. The old password expired at 2 AM, and for 11 minutes the disbursal service could not open new database connections. Around 420 loan disbursals got stuck in a retry queue, and customers who had been promised money "within minutes" waited until morning. In the same month a penetration test found that a debug endpoint printed `/proc/self/environ`, which included the password in plain text.

Ishita's fix was not a new tool. It was a different way of handing the same Secret to the pod: as a file in a Secret volume, which OpenShift updates on its own and which never shows up in the process environment. This lesson is that fix, in detail.

![Map of this topic. At the top is Secret volumes. Below it six parts: what they are, Secrets as files. How the files arrive, through the kubelet and tmpfs. Mounting in YAML, with items, modes and projected volumes. Live updates, the ..data symlink swap. Ishita's rotation fix, no more 1 AM restarts. And interview questions, what they really ask.](../images/openshift-secret-volumes/1796024110603-185004395.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secret Volume Is

> 💡 **In one line**
> 
> A Secret volume mounts the keys of an OpenShift Secret as read only files inside a container, one file per key, held in memory on the node and refreshed automatically when the Secret changes.

In the previous topic you saw how `secretKeyRef` turns a Secret key into an environment variable. A Secret volume uses the same Secret object, but the container sees a folder instead. A Secret with keys `username` and `password`, mounted at `/etc/loan-db`, becomes two files: `/etc/loan-db/username` and `/etc/loan-db/password`.

This is how OpenShift itself hands credentials to pods. Every pod gets its service account token as a mounted file, and the router and many operators read TLS certificates the same way.

> Environment variables are frozen at start. Files in a Secret volume can change underneath a running app.

---

## 2. How the Files Reach the Container

![Path of a Secret from top to bottom. First row from left to right: etcd, where the Secret is stored, then the API server, which checks the pod may use it. Second row, both highlighted in yellow: the kubelet, which fetches it for the pod, then tmpfs on the node, kept in memory and not on disk. At the bottom, the container reads /etc/loan-db/password.](../images/openshift-secret-volumes/1796024111527-682148358.png)

*The Secret travels from etcd to node memory and appears as a file. It never touches the node's disk.*

- **etcd:** stores the Secret. Values are only base64 encoded by default, so cluster admins often turn on etcd encryption, which OpenShift supports with the aescbc and aesgcm types.
- **API server:** serves the Secret only to the kubelet of a node that runs a pod using it.
- **Kubelet:** writes the files into a **tmpfs**, a memory backed file system, so a stolen node disk does not leak them.
- **Container:** sees the folder at `mountPath`. The mount should be read only.

---

## 3. Mounting a Secret Volume in YAML

First the Secret. In real life Ishita's team created it from a vault, never from Git, but the shape is the same.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: loan-db
  namespace: lending-prod
type: Opaque
stringData:
  username: loan_app_a
  password: change-me-in-vault
```

*stringData takes plain text and the API server stores it base64 encoded under data.*

Then the Deployment mounts it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loan-api
  namespace: lending-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: loan-api
  template:
    metadata:
      labels:
        app: loan-api
    spec:
      containers:
        - name: loan-api
          image: image-registry.openshift-image-registry.svc:5000/lending-prod/loan-api:3.1.0
          volumeMounts:
            - name: db-creds
              mountPath: /etc/loan-db
              readOnly: true
      volumes:
        - name: db-creds
          secret:
            secretName: loan-db
            defaultMode: 0440
            items:
              - key: username
                path: username
              - key: password
                path: password
```

*The volume says which Secret; the volumeMount says where it appears in the container.*

- **secretName:** the Secret to mount. It must exist in the same project, or the pod stays in ContainerCreating. Add `optional: true` only when the app can really run without it.
- **items:** picks which keys to mount and lets you rename them. Without it, every key becomes a file.
- **defaultMode:** sets file permissions. In YAML `0440` is read as octal; in JSON you must write the decimal `288`.
- **readOnly: true:** stops the app from writing into the folder.

> **Note**
> 
> On OpenShift the container runs with a random UID from the project's range under the restricted-v2 SCC, so it is never the file owner. The SCC also sets an fsGroup for the pod, and the kubelet makes the Secret files readable by that group. That is why 0440 works and why you should not try to chown these files.

#### The quick way with oc

```bash
oc set volume deployment/loan-api --add --name=db-creds --type=secret --secret-name=loan-db --mount-path=/etc/loan-db --read-only -n lending-prod
oc set volume deployment/loan-api -n lending-prod
```

*The first command adds the volume and starts a rollout. The second lists the volumes.*

```plaintext
deployment.apps/loan-api volume updated
deployments/loan-api
  secret/loan-db as db-creds
    mounted at /etc/loan-db
```

---

## 4. Looking Inside the Mount

Run `ls` in a running pod and you will see something surprising. The output below is from Ishita's production pod; your timestamps and group ID will differ.

```bash
oc exec deploy/loan-api -n lending-prod -- ls -la /etc/loan-db
oc exec deploy/loan-api -n lending-prod -- df -h /etc/loan-db
```

```plaintext
total 0
drwxrwsrwt. 3 root 1000700000 120 Nov 30 09:12 .
dr-xr-xr-x. 1 root root        28 Nov 30 09:12 ..
drwxr-sr-x. 2 root 1000700000  80 Nov 30 09:12 ..2026_11_30_09_12_41.1874035912
lrwxrwxrwx. 1 root root        32 Nov 30 09:12 ..data -> ..2026_11_30_09_12_41.1874035912
lrwxrwxrwx. 1 root root        15 Nov 30 09:12 password -> ..data/password
lrwxrwxrwx. 1 root root        15 Nov 30 09:12 username -> ..data/username
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           1.0G  8.0K  1.0G   1% /etc/loan-db
```

The real files live in a hidden folder named after a timestamp. `..data` is a symlink to that folder, and `password` is a symlink through `..data`. The `df` line confirms it is tmpfs, so the password is in memory only. This layout is what makes live updates safe, as the next section shows.

---

## 5. How Live Updates Work

![Update flow from top to bottom: the Secret is updated with oc apply and a new password. The kubelet syncs, usually within a minute or two. It writes a new timestamped folder beside the old one. The ..data symlink is swapped in one atomic rename, highlighted in yellow. Finally the app reads the file again and new connections use the new password. A dotted side branch from the kubelet sync leads to a grey box: subPath or immutable mounts are never updated.](../images/openshift-secret-volumes/1796024112374-587067734.png)

*The swap is atomic, so the app never sees half a new password and half an old one.*

The kubelet checks mounted Secrets on its regular sync. When the data changed, it writes all the files into a fresh timestamped folder and then renames `..data` to point at it. Readers either see the whole old set or the whole new set, never a mix. Kubernetes documents the delay as the kubelet sync period plus the cache delay, which in practice is usually under two minutes.

| How the Secret reaches the app | Running pod sees a change? | Shows in process environment? | Typical use |
|---|---|---|---|
| env with secretKeyRef | No, needs a restart | Yes | Low risk tokens, simple apps |
| Secret volume | Yes, after the kubelet sync | No | Database passwords, rotated keys |
| Secret volume with subPath | No, never | No | Dropping one file into an existing folder |
| Secret marked immutable: true | No, create a new Secret instead | Depends on how it is used | Large clusters, fixed certificates |
| Projected volume | Yes, after the kubelet sync | No | Several Secrets and ConfigMaps in one folder |

The file updating is only half the story. Your app must read it again. Ishita's loan API is a Python service, and it reads the password every time it opens a new connection.

```python
from pathlib import Path

import psycopg

SECRET_DIR = Path("/etc/loan-db")


def connect():
    user = (SECRET_DIR / "username").read_text().strip()
    password = (SECRET_DIR / "password").read_text().strip()
    return psycopg.connect(
        host="loan-db.lending-prod.svc",
        dbname="loans",
        user=user,
        password=password,
    )
```

*Reading the file on every new connection costs microseconds and picks up a rotated password automatically.*

Frameworks differ. Spring Boot's `configtree:` import reads the files at startup only, so a Spring app still needs a restart or its own reload logic. Check what your framework does before promising zero restart rotation.

---

## 6. Projected Volumes: Several Sources, One Folder

Sometimes an app wants its database password, a payment gateway key and a ConfigMap in one folder. A **projected** volume merges them.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: projected-demo
spec:
  containers:
    - name: app
      image: registry.access.redhat.com/ubi9/ubi-minimal
      command: ["sleep", "infinity"]
      volumeMounts:
        - name: app-config
          mountPath: /etc/app
          readOnly: true
  volumes:
    - name: app-config
      projected:
        defaultMode: 0440
        sources:
          - secret:
              name: loan-db
              items:
                - key: password
                  path: db/password
          - secret:
              name: payment-gateway
              items:
                - key: api-key
                  path: gateway/api-key
          - configMap:
              name: loan-config
```

*The files land at /etc/app/db/password, /etc/app/gateway/api-key and one file per key of loan-config.*

---

## 7. Ishita's Rotation, Done Properly

1. **Move every service to a Secret volume:** mount `loan-db` at `/etc/loan-db` and remove the `DB_PASSWORD` variable.
2. **Read on connect:** change each service to read the file when opening a connection, as in the Python example.
3. **Rotate with overlap:** the DBA keeps two login roles, `loan_app_a` and `loan_app_b`, and sets a fresh password on the one not in use, so old and new credentials both work for a while.
4. **Update the Secret:** `oc create secret generic loan-db --from-literal=username=loan_app_b --from-literal=password="$NEW_PASS" --dry-run=client -o yaml | oc apply -f -`.
5. **Verify the file changed:** after two minutes, compare `oc exec deploy/loan-api -- sha256sum /etc/loan-db/password` across pods.
6. **Retire the old role:** once logs show no logins as `loan_app_a` for 15 minutes, the DBA disables it until the next rotation.

November's rotation took 12 minutes at 4 PM on a Tuesday, with zero restarts and zero stuck disbursals. The debug endpoint still existed for a week before it was removed, but it no longer had a password to leak, because the password was not in the environment at all.

> 💡 **Why this worked**
> 
> The Secret object and the password policy did not change. What changed was delivery: a file that the kubelet refreshes, and an app that reads it when it needs it. That pair turns rotation from a restart event into a normal daytime change.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is encoding, not encryption; protect Secrets with RBAC and etcd encryption.
- Reality: mounted files update on their own, but subPath and immutable Secrets do not.
- Reality: the file changes, yet the app must re-read it to use the new value.
- Reality: Secret volumes live in tmpfs, so they are not written to the node disk.

**❌ Cons**

- Myth: a Secret is encrypted because the YAML shows a scrambled value.
- Myth: every way of mounting a Secret file gets live updates.
- Myth: once the file updates, the app automatically uses the new password.
- Myth: mounted Secrets are saved as plain files on the worker node's disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting with subPath to drop one file | That file never updates after rotation | Mount the whole folder, or use a projected volume |
| Reading the password once at startup | Rotation still needs a restart | Read the file when opening new connections |
| Writing defaultMode: 440 in JSON | Decimal 440 is octal 0670, wrong permissions | Use 288 in JSON or 0440 in YAML |
| Mounting over an existing folder like /etc | The image's files in that folder disappear | Mount at a new path such as /etc/loan-db |
| Referencing a Secret that does not exist | Pod stuck in ContainerCreating with FailedMount events | Create the Secret first, check with oc describe pod |
| Leaving readOnly off | A bug in the app can overwrite the mount view | Always set readOnly: true |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Secret as env var or volume? | Volumes update live and stay out of the environment; env vars need restarts and leak through exec and dumps |
| How do mounted Secrets update? | Kubelet sync, new timestamped folder, atomic ..data symlink swap, delay of about a minute or two |
| Why did my mounted Secret not update? | subPath mount, immutable Secret, or the app caches the value |
| Where are Secret files stored on the node? | tmpfs in memory, removed when the pod goes away |
| Is a Kubernetes Secret encrypted? | base64 only by default; etcd encryption and RBAC are what protect it |

#### A weak answer and a strong one

> I mount the Secret as a volume because it is more secure than environment variables.

> I mount Secrets as read only volumes so they stay out of the process environment and live in tmpfs. When the Secret changes, the kubelet writes a new timestamped folder and swaps the ..data symlink atomically, usually within a couple of minutes. That only helps if the app re-reads the file and I avoid subPath. That is how we moved password rotation from 1 AM restarts to a daytime change.

The weak answer says "more secure" without saying why. The strong one explains the mechanism, names the subPath trap and ends with a real outcome.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local, about 20 minutes.

- **Create a Secret:** `oc create secret generic demo --from-literal=token=first`.
- **Mount it:** `oc create deployment vol --image=registry.access.redhat.com/ubi9/ubi-minimal -- sleep infinity`, then `oc set volume deployment/vol --add --type=secret --secret-name=demo --mount-path=/etc/demo --read-only`.
- **Read it:** `oc exec deploy/vol -- cat /etc/demo/token` and `oc exec deploy/vol -- ls -la /etc/demo`.
- **Rotate it:** `oc create secret generic demo --from-literal=token=second --dry-run=client -o yaml | oc replace -f -`, then run `cat` every 20 seconds and note how long the change takes. The pod does not restart.

---

## 12. Key Takeaways

- A Secret volume turns each Secret key into a read only file, held in tmpfs on the node.
- Mounted Secrets update on their own through an atomic ..data symlink swap, usually within a minute or two.
- subPath mounts and immutable Secrets never update, and the app must re-read the file to use a new value.
- Use items, defaultMode 0440 and readOnly, and projected volumes to combine sources in one folder.
- Files keep secrets out of the process environment, which closes leaks through env dumps.
- Next up is **Image pull secrets**, which shows how OpenShift logs in to private registries like Quay and Docker Hub to pull your images.
