# UID/GID

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-uid-gid

Rehan was a backend engineer at a truck tracking startup in Pune. The company had 40 microservices on a self managed Kubernetes cluster and a new enterprise customer, a cement maker, that wanted everything on Red Hat OpenShift in its own data centre. Rehan got the job of moving the first service, the GPS ingest API that took about 3,000 location pings a minute from trucks across Maharashtra.

The same container image that had run for two years on Kubernetes went into CrashLoopBackOff within ten seconds on OpenShift. The log had one line: `open /app/data/buffer.db: permission denied`. A senior colleague on a call said, "Just give it anyuid, the customer demo is tomorrow." Rehan wanted to understand why a working image suddenly could not write to its own folder, and spent a long evening learning how OpenShift picks user and group IDs. That evening is this lesson.

![Map of this topic. A black header node reads UID/GID on OpenShift and points to six parts in a dashed box. Random UIDs, a range per project. Images that work, chgrp 0 and chmod g=u. The root group trick, GID 0 without root power. Rehan's crash loop, Permission denied, fixed. SCC strategies, runAsUser, fsGroup and supplemental groups. Interview questions, what they really ask.](../images/openshift-uid-gid/1796024421480-366007560.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What UID and GID Mean in a Container

> 💡 **In one line**
> 
> A UID (user ID) and a GID (group ID) are the numbers the Linux kernel uses to decide which files a process may read, write or run, and on OpenShift the platform, not the image, chooses those numbers for most pods.

Linux does not care about user names. It cares about numbers. Every process has a **UID**, a primary **GID** and a list of **supplementary groups**. Every file has an owning UID, an owning GID and permission bits for owner, group and others. When a process opens a file, the kernel compares those numbers and bits. Names like `root` or `appuser` are only labels looked up in `/etc/passwd` and `/etc/group`.

UID 0 is special. It is root, and on a normal Linux system root can bypass most permission checks. Inside a container, a process running as UID 0 is still powerful, and if it ever escapes the container it may be root on the node. That single fact explains almost everything OpenShift does with IDs.

---

## 2. Why OpenShift Uses Random UIDs

Plain Kubernetes runs a container as whatever user the image says in its `USER` line, and many public images never set one, so they run as root. OpenShift takes the opposite view. By default, a pod runs as an arbitrary high UID that belongs to its project, whatever the image says.

When a project is created, OpenShift writes three annotations on the namespace. Here is what they look like on an OpenShift 4.16 cluster; your numbers will differ.

```bash
oc new-project fleet
oc get namespace fleet -o yaml | grep 'openshift.io/sa.scc'
```

*Create a project, then show the ID ranges OpenShift reserved for it.*

```plaintext
    openshift.io/sa.scc.mcs: s0:c26,c15
    openshift.io/sa.scc.supplemental-groups: 1000680000/10000
    openshift.io/sa.scc.uid-range: 1000680000/10000
```

- **uid-range:** `1000680000/10000` means 10,000 UIDs starting at 1000680000. Pods in this project run as one of them.
- **supplemental-groups:** the range used for `fsGroup` and supplemental group IDs.
- **mcs:** the SELinux category pair for the project, covered in the next lesson.

Each project gets a different block. The next project might get 1000690000. So a process from one project never shares a UID with a process from another project, even on the same node.

![Flow from top to bottom. A project is created with oc new-project fleet. In yellow, OpenShift writes namespace annotations including uid-range 1000680000/10000. The pod is admitted and the restricted-v2 SCC is chosen. In yellow, a UID is picked from the range, runAsUser 1000680000. In black, the container process runs with uid 1000680000 and gid 0.](../images/openshift-uid-gid/1796024422669-630328781.png)

*The project's annotation decides the UID. The image's USER line does not.*

---

## 3. How the SCC Assigns the IDs

The Security Context Constraint that admits the pod decides how IDs are handled. Every authenticated user's pods get `restricted-v2` by default. These are the four ID related fields in it.

```bash
oc get scc restricted-v2 -o yaml | grep -A1 -E '^(runAsUser|fsGroup|supplementalGroups|seLinuxContext):'
```

```plaintext
fsGroup:
  type: MustRunAs
--
runAsUser:
  type: MustRunAsRange
--
seLinuxContext:
  type: MustRunAs
--
supplementalGroups:
  type: RunAsAny
```

| Field | Strategy in restricted-v2 | What it does to the pod |
|---|---|---|
| runAsUser | MustRunAsRange | Fills in the first UID of the project range, or rejects a UID outside it |
| fsGroup | MustRunAs | Sets fsGroup from the supplemental-groups range, so volumes get that group |
| supplementalGroups | RunAsAny | Accepts any extra group IDs the pod spec lists |
| seLinuxContext | MustRunAs | Applies the project MCS label from the mcs annotation |

Now look at what admission actually wrote into a running pod. This is the GPS ingest pod after Rehan's fix; your names and numbers will differ.

```bash
oc get pod gps-ingest-6f7d9c8b4-k2xqp -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}{.spec.securityContext}{"\n"}{.spec.containers[0].securityContext}{"\n"}'
```

*Which SCC admitted the pod, and the pod and container security contexts it filled in.*

```plaintext
restricted-v2
{"fsGroup":1000680000,"seLinuxOptions":{"level":"s0:c26,c15"},"seccompProfile":{"type":"RuntimeDefault"}}
{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"runAsNonRoot":true,"runAsUser":1000680000}
```

Nobody wrote `runAsUser: 1000680000` in the Deployment. The SCC added it. That is why the same YAML runs as different UIDs in different projects.

---

## 4. The Root Group Trick

Check the identity from inside the container.

```bash
oc exec deploy/gps-ingest -- id
```

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

Three things to notice. The UID is the random one from the range. The primary group is **0**, the root group. And the fsGroup 1000680000 appears as a supplementary group.

Group 0 sounds scary but it is not. Root power on Linux comes from UID 0 and from capabilities, not from being in group 0. Being in the root group only gives access to files whose *group* is 0 and whose group permission bits allow it. OpenShift uses this on purpose: the UID changes from project to project, but the group is always 0. So an image that gives group 0 the same rights as the owner works for any UID.

> 💡 **The rule to remember**
> 
> Build images so every path the app writes to is owned by group 0 and has group permissions equal to owner permissions. Then the random UID does not matter, because the process is always in group 0.

---

## 5. Why Rehan's Image Failed

Rehan opened a debug copy of the pod to look at the folder the app wanted to write. `oc debug` starts a copy of the pod with the same image and security context but a shell instead of the app.

```bash
oc debug deploy/gps-ingest -- ls -ln /app
```

```plaintext
Starting pod/gps-ingest-debug-7m4qd ...
total 14820
drwxr-xr-x. 2 0 0     4096 Nov 18 09:12 data
-rwxr-xr-x. 1 0 0 15168512 Nov 18 09:12 gps-ingest

Removing debug pod ...
```

The `-n` flag shows numbers instead of names. The `data` folder is owned by UID 0 and GID 0 with mode `755`. Owner can write; group and others can only read and enter. On Kubernetes the container ran as root, the owner, so writing worked. On OpenShift the process is UID 1000680000 in group 0, and the group bits are `r-x`. The kernel says no.

![Two rows. Top row from left to right: the image folder is owned by root:root with mode 755. The process runs as uid 1000680000 and gid 0. In grey, the write fails with Permission denied. An arrow leads down to the bottom row: in yellow, rebuild the image with chgrp 0 and chmod g=u. In yellow, group 0 can now write with mode 775. In black, the pod is Running and any UID works.](../images/openshift-uid-gid/1796024424095-471563162.png)

*The fix is in the image, not in the cluster's security settings.*

---

## 6. Building an Image That Runs as Any UID

Rehan rewrote the Dockerfile. It uses a Red Hat Universal Base Image, which is freely redistributable, and follows the group 0 rule.

```dockerfile
FROM registry.access.redhat.com/ubi9/ubi-minimal:9.5
WORKDIR /app
COPY --chown=1001:0 gps-ingest /app/gps-ingest
RUN mkdir -p /app/data /app/tmp && \
    chgrp -R 0 /app && \
    chmod -R g=u /app
USER 1001
EXPOSE 8080
ENTRYPOINT ["/app/gps-ingest"]
```

*Checked with hadolint.*

- **COPY --chown=1001:0:** the binary belongs to UID 1001 and group 0 from the start.
- **chgrp -R 0 /app:** every file and folder under /app gets group 0.
- **chmod -R g=u /app:** copies the owner's permission bits to the group, so `755` becomes `775` and `644` becomes `664`.
- **USER 1001:** a numeric non root user. On plain Kubernetes or Podman the image runs as 1001; on OpenShift the SCC replaces it with the project UID, and both work.

A numeric `USER` matters. When a pod sets `runAsNonRoot: true`, the kubelet must prove the user is not 0. It can do that with `1001` but not with a name like `appuser`, and the pod fails to start with a config error.

> **Note**
> 
> Only give group write where the app writes. Rehan's binary also became group writable through `g=u`. A tighter version runs `chmod -R g=u` only on `/app/data` and `/app/tmp`, and the Deployment below adds `readOnlyRootFilesystem: true`, so nothing outside the mounted volumes can be changed anyway.

---

## 7. The Deployment, and What Not to Put in It

The Deployment sets the non root intent but leaves the actual numbers to OpenShift.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gps-ingest
  namespace: fleet
spec:
  replicas: 3
  selector:
    matchLabels:
      app: gps-ingest
  template:
    metadata:
      labels:
        app: gps-ingest
    spec:
      serviceAccountName: gps-ingest
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: quay.io/example/gps-ingest:1.8.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
          volumeMounts:
            - name: data
              mountPath: /app/data
            - name: tmp
              mountPath: /app/tmp
      volumes:
        - name: data
          persistentVolumeClaim:
            claimName: gps-buffer
        - name: tmp
          emptyDir: {}
```

*Validated with kubeconform and yamllint. No runAsUser, no runAsGroup, no fsGroup.*

Leaving out `fsGroup` is deliberate. The SCC fills it in, and for block based volumes such as most cloud and Ceph RBD PVCs, the kubelet changes the volume's group to that fsGroup and makes it group writable when it mounts it. So the PVC at `/app/data` is writable by the random UID too. Shared file volumes such as NFS usually ignore fsGroup, so their export permissions must already allow the group.

What happens if someone hardcodes a UID from the old Kubernetes setup?

```bash
oc apply -f gps-ingest-runasuser-1001.yaml
oc get events --field-selector reason=FailedCreate -o custom-columns=MSG:.message --no-headers | head -1
```

*A copy of the Deployment with runAsUser: 1001 added to the container.*

```plaintext
deployment.apps/gps-ingest configured
Error creating: pods "gps-ingest-5b8f6d7c9-" is forbidden: unable to validate against any security context constraint: [provider "anyuid": Forbidden: not usable by user or serviceaccount, provider restricted-v2: .containers[0].runAsUser: Invalid value: 1001: must be in the ranges: [1000680000, 1000689999], provider "restricted": Forbidden: not usable by user or serviceaccount, provider "nonroot-v2": Forbidden: not usable by user or serviceaccount, provider "nonroot": Forbidden: not usable by user or serviceaccount, provider "hostmount-anyuid": Forbidden: not usable by user or serviceaccount, provider "privileged": Forbidden: not usable by user or serviceaccount]
```

The Deployment is accepted, but its ReplicaSet cannot create pods. Read the long message for the `restricted-v2` part: the UID must be inside the project range. A hardcoded UID also breaks the moment the app moves to another project with a different range.

---

## 8. When an Image Truly Needs a Fixed UID

Some vendor images check that they run as a specific UID, or ship files owned by that UID with no group access. Rebuilding is best. When that is impossible, use the narrowest SCC that fits.

| SCC | runAsUser strategy | When to use it |
|---|---|---|
| restricted-v2 | MustRunAsRange | Default. Any image built with the group 0 rule |
| nonroot-v2 | MustRunAsNonRoot | Images that need one fixed non zero UID such as 1001 |
| anyuid | RunAsAny | Images that must start as root; avoid if at all possible |
| privileged | RunAsAny | Node agents and cluster components only |

```bash
oc create serviceaccount vendor-agent -n fleet
oc adm policy add-scc-to-user nonroot-v2 -z vendor-agent -n fleet
```

*Grant nonroot-v2 to one dedicated service account, never to default.*

```plaintext
serviceaccount/vendor-agent created
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:nonroot-v2 added: "vendor-agent"
```

With that grant, the vendor pod can set `runAsUser: 1001` and keep it. Pods using other service accounts stay on `restricted-v2`.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: group 0 gives no root power; only UID 0 and capabilities do.
- Reality: the project range decides the UID, so the same image runs as different UIDs in different projects.
- Reality: most images only need group 0 write access on the paths they use.
- Reality: fsGroup is filled in by the SCC and fixes most block volume permissions.

**❌ Cons**

- Myth: running in the root group is the same as running as root.
- Myth: the USER line in the Dockerfile decides who the container runs as on OpenShift.
- Myth: if an image fails with Permission denied, it needs anyuid.
- Myth: you must set fsGroup by hand for every PVC.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| chmod -R 777 in the Dockerfile | Any user, including other tools, can change app files | chgrp 0 and chmod g=u on writable paths only |
| Hardcoding runAsUser from Kubernetes | restricted-v2 rejects UIDs outside the range | Leave runAsUser out and let the SCC set it |
| USER appuser with a name | runAsNonRoot cannot verify a name, pod fails to start | Use a numeric USER such as 1001 |
| Granting anyuid to the default service account | Every pod in the project may run as root | Fix the image or grant nonroot-v2 to one account |
| Writing to the home folder | HOME may point to / which the UID cannot write | Set HOME to a writable path such as /app/tmp |

---

## 10. Interview Questions on This Topic

This comes up in almost every OpenShift interview, usually as a pod that will not start.

| Question | What a strong answer includes |
|---|---|
| Why does an image that works on Kubernetes fail on OpenShift? | Random UID from the project range, files owned by root with no group write |
| What is the root group trick? | Process always has GID 0, so chgrp 0 and chmod g=u make paths writable for any UID |
| Where does the UID come from? | The openshift.io/sa.scc.uid-range annotation, applied by restricted-v2 MustRunAsRange |
| What does fsGroup do? | Sets the volume group and supplementary group so block volumes are writable |
| Pod needs UID 1001. What do you do? | Rebuild if possible; else nonroot-v2 on a dedicated service account, not anyuid |

#### A weak answer and a strong one

> OpenShift is more secure so it blocks root. If the app cannot write files, I add the anyuid SCC to the service account.

> OpenShift runs pods as a UID from the project's uid-range annotation, always with group 0. If an image writes to a folder owned by root with mode 755, the write fails. I rebuild the image with chgrp 0 and chmod g=u on the writable paths, use a numeric USER, and leave runAsUser out of the spec. If a vendor image really needs UID 1001, I grant nonroot-v2 to its own service account. I fixed a GPS ingest service this way without touching anyuid.

The strong answer names the mechanism, the exact fix and the least privilege fallback, and ends with something real.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on a laptop with enough memory. Both need only a free Red Hat account.

1. Create or open a project and run `oc get namespace $(oc project -q) -o yaml | grep sa.scc` to see your UID range.
2. Deploy a root expecting image: `oc create deployment web --image=docker.io/library/nginx:1.27`. Read `oc logs deploy/web` and find the permission error.
3. Swap in an image built for random UIDs: `oc set image deploy/web nginx=docker.io/nginxinc/nginx-unprivileged:1.27`.
4. Run `oc exec deploy/web -- id` and check that the UID is from your range and the group is 0.
5. Run `oc exec deploy/web -- ls -ln /var/cache/nginx` and see the group 0 ownership that makes it work.

Rehan's demo went ahead the next morning on `restricted-v2`, with three replicas taking real pings from 120 test trucks and no extra SCC grants. The remaining 39 services got the same Dockerfile pattern over the next two sprints.

---

## 12. Key Takeaways

- Linux checks numbers, not names: a process UID and GIDs against file owner, group and mode bits.
- OpenShift gives each project a UID range and restricted-v2 runs pods as a UID from it, ignoring the image's USER.
- The process always has group 0, so images should give group 0 the owner's rights on writable paths with chgrp 0 and chmod g=u.
- Use a numeric USER, leave runAsUser and fsGroup to the SCC, and let fsGroup make block volumes writable.
- For an image that needs one fixed UID, use nonroot-v2 on a dedicated service account; anyuid is the last resort.
- Next up is **SELinux**, which explains the MCS label in the third namespace annotation and how it keeps containers apart even when permissions say yes.
