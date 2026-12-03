# Container security

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-container-security

Esha was a platform engineer at a logistics company in Pune that tracked about 9,000 delivery trucks for retail clients. Around 60 microservices ran on an OpenShift 4.16 cluster with 12 worker nodes. Life was calm until the largest client, a private bank that shipped cards and cheque books through them, sent its security team for an annual audit.

The audit report landed on a Monday. Fourteen deployments ran under the `anyuid` SCC because their images expected to start as root. The busiest one, `tracking-api`, was a 940 MB image built on a full Debian base, and a scanner found 231 high and critical CVEs in it. Two containers could write anywhere on their own file system. The bank gave the team 30 days to fix it, or a contract worth about ₹4 crore a year would not be renewed. Esha had read about SCCs, capabilities, SELinux and seccomp one at a time. Now all of it had to work together.

![Map of this topic. A black header node, Container security, points to six parts in a dashed box. Secure images, UBI base with few packages, in yellow. Runtime enforcement, SCC, SELinux and seccomp, in yellow. Any UID builds, group 0 permissions. Scanning images, find CVEs before deploy. Locked down pods, drop capabilities and read only root. And interview questions, what they really ask, in grey.](../images/openshift-container-security/1796024425441-344523201.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Security Means on OpenShift

> 💡 **In one line**
> 
> Container security is the set of controls across the image, the build, admission and the running process that make sure a container holds only what it needs, runs with the least privilege possible, and cannot hurt the node or other workloads if it is broken into.

A container is not a small virtual machine. It is a normal Linux process on a shared kernel, isolated by namespaces and cgroups. If an attacker gets code running inside it, the only things standing between that attacker and the node are the limits you placed on the process. That is why container security is never one setting. It is a stack of small controls, and each one covers for the others.

OpenShift starts from a stricter default than plain Kubernetes. Every pod is checked by **Security Context Constraints**, and a normal user gets the `restricted-v2` SCC. Containers run with a random high UID, no extra Linux capabilities, the RuntimeDefault seccomp profile and an SELinux label unique to the namespace. Your job is to build images that work inside those limits instead of asking for exceptions.

---

## 2. The Layers, From Image to Kernel

Think of container security as five layers. A weakness in one layer should be caught by the next.

![Five layers of container security from top to bottom. Image, a UBI base with few packages. Build, a non root user with group 0 permissions. Admission, where the SCC picks restricted-v2, in yellow. Runtime, where CRI-O drops capabilities and adds seccomp, in yellow. Node kernel at the bottom in black, where SELinux applies the container_t type with MCS labels.](../images/openshift-container-security/1796024431551-971589839.png)

*Each layer limits what the next layer has to defend.*

- **Image:** what is inside the container. Fewer packages mean fewer CVEs and fewer tools for an attacker to use.
- **Build:** how files and users are set up so the app runs without root.
- **Admission:** the API server checks the pod against SCCs and Pod Security Admission before it is stored.
- **Runtime:** CRI-O starts the process with dropped capabilities, a seccomp filter and no privilege escalation.
- **Node kernel:** SELinux confines every container process with the `container_t` type and MCS categories, so one namespace cannot read another namespace's files.

---

## 3. Build Images That Run as Any UID

The most common reason teams reach for `anyuid` is an image that assumes it runs as root or as one fixed user. OpenShift will start it with a UID like 1000680000 that does not exist in `/etc/passwd`. That user is always a member of group 0 (the root group, which has no special powers by itself), so the fix is to give group 0 the same permissions as the owner.

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-20:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package*.json ./
RUN npm ci --omit=dev
COPY --chown=1001:0 . .
RUN chmod -R g=u /opt/app-root/src

FROM registry.access.redhat.com/ubi9/nodejs-20-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build --chown=1001:0 /opt/app-root/src ./
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*A two stage build on Red Hat Universal Base Images. The final image has no compiler and no npm cache.*

- **UBI images:** Red Hat Universal Base Images are free to use and redistribute, get regular security updates and match the RHEL userspace on the nodes.
- **Two stages:** dependencies are installed in the build stage; only the app and its `node_modules` reach the minimal runtime stage.
- **--chown=1001:0 and chmod g=u:** files belong to group 0 with owner level permissions, so any random UID can read and write where it must.
- **USER 1001:** a numeric user, so `runAsNonRoot` can verify it is not root.
- **Port 8080:** ports below 1024 need the `NET_BIND_SERVICE` capability, so listen high and let the Service map port 80.

---

## 4. Lock Down the Container in the Deployment

The image is ready. Now the Deployment states the security settings explicitly, so the pod passes `restricted-v2` and the Pod Security Admission *restricted* profile without warnings.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: fleet
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/fleet/tracking-api:2.4.1
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir:
            sizeLimit: 100Mi
```

*No runAsUser is set on purpose. OpenShift assigns one from the namespace range.*

| Setting | What it stops | Where it lives |
|---|---|---|
| runAsNonRoot: true | A container that would start as UID 0 | Pod or container securityContext |
| allowPrivilegeEscalation: false | setuid binaries like sudo gaining root | Container securityContext |
| capabilities.drop ALL | Raw sockets, changing file owners, other kernel powers | Container securityContext |
| seccompProfile RuntimeDefault | Rare and risky system calls such as mount | Pod securityContext |
| readOnlyRootFilesystem: true | Dropping a miner or web shell into the app folder | Container securityContext |
| Memory limit | One leaky pod starving the whole node | Container resources |

With a read only root file system, the app can still write to `/tmp` because an `emptyDir` volume is mounted there. Anything else needs its own volume, which forces you to think about where data really goes.

---

## 5. How OpenShift Enforces It at Runtime

When the Deployment is applied, the pod goes through admission before any container starts.

![Flow of a pod from top to bottom in two rows. First row, left to right: oc apply with no UID set, then SCC admission where restricted-v2 matches, highlighted in yellow, then a UID assigned from the namespace range. Second row: CRI-O starts the container, then the process runs with a high UID and no capabilities, shown in black as the outcome.](../images/openshift-container-security/1796024432863-253994331.png)

*The SCC fills in the UID and SELinux label; CRI-O applies them on the node.*

You can check every part of this from the command line. The outputs below are from an OpenShift 4.16 cluster; pod names and numbers will differ on yours.

```bash
oc get pod -l app=tracking-api -o custom-columns=NAME:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc
oc rsh deploy/tracking-api id
oc get ns fleet -o jsonpath='{.metadata.annotations.openshift\.io/sa\.scc\.uid-range}{"\n"}'
```

*Which SCC admitted each pod, which user the process runs as, and the UID range of the namespace.*

```plaintext
NAME                            SCC
tracking-api-6f7c9d8b5d-4kq2x   restricted-v2
tracking-api-6f7c9d8b5d-9wzlp   restricted-v2
tracking-api-6f7c9d8b5d-tm7rc   restricted-v2
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
1000680000/10000
```

On the node itself, the SELinux label shows the MCS categories that keep this namespace apart from others.

```bash
oc debug node/worker-3 -- chroot /host sh -c 'ps -eZ | grep node'
```

*oc debug starts a privileged debug pod on the node, so only cluster admins can run it.*

```plaintext
system_u:system_r:container_t:s0:c12,c26 48211 ? 00:01:12 node
system_u:system_r:container_t:s0:c12,c26 48390 ? 00:01:09 node
```

> **Note**
> 
> If an attacker breaks out of the container's file system view, SELinux still blocks the process. A container_t process with categories c12,c26 cannot open files labelled for another namespace, such as c5,c19.

---

## 6. Scan Images Before They Run

Hardening the pod does not remove known vulnerabilities from the image. Scan in the pipeline and fail the build on fixable critical issues. Trivy is free and works on any image; on a paid cluster, Red Hat Advanced Cluster Security for Kubernetes does the same job with cluster wide policy.

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 quay.io/fleetco/tracking-api:2.4.1
```

*--exit-code 1 makes the pipeline step fail when anything is found.*

```plaintext
quay.io/fleetco/tracking-api:2.4.1 (redhat 9.5)

Total: 0 (HIGH: 0, CRITICAL: 0)
```

The old Debian based image reported `Total: 231 (HIGH: 198, CRITICAL: 33)` for the same command. Most of those packages were never used by the app. They were just there because the base image was large.

---

## 7. Esha's Audit, Replayed Properly

1. **Find the exceptions:** list every pod whose `openshift.io/scc` annotation is not `restricted-v2`. Fourteen showed `anyuid`.
2. **Rebuild the images:** move each one to a UBI base with a two stage build, `USER 1001` and group 0 permissions. `tracking-api` dropped from 940 MB to 180 MB.
3. **Scan in CI:** add the Trivy step with `--exit-code 1`, so a critical CVE blocks the merge.
4. **Harden the Deployments:** add the securityContext block and a read only root file system with an `emptyDir` for `/tmp`.
5. **Remove the shortcut:** `oc adm policy remove-scc-from-user anyuid -z default -n fleet` for each namespace.
6. **Verify:** roll out, check that every pod shows `restricted-v2`, and run the smoke tests.

> 💡 **What changed**
> 
> The cluster already had strong defaults. The team had been switching them off with anyuid because the images were built for root. Once the images respected the platform, the platform did the security work on its own.

The bank's auditors came back on day 26. All 60 services ran under `restricted-v2`, no image had a fixable critical CVE, and the contract was renewed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container shares the node's kernel, so a broken container is a broken process on that node.
- Reality: a compromised container running as root makes kernel bugs and escapes far more dangerous.
- Reality: scanning finds known CVEs, but only runtime limits contain an attack that uses an unknown bug.
- Reality: a few lines in the Dockerfile make most images run as any UID.

**❌ Cons**

- Myth: containers are isolated like virtual machines, so security inside them does not matter.
- Myth: running as root inside a container is harmless because it is only container root.
- Myth: a clean image scan means the container is secure.
- Myth: some apps simply need anyuid and nothing can be done about it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to the default service account | Every pod in the namespace can run as root | Fix the image, or use a dedicated service account for the rare exception |
| Hardcoding runAsUser: 1000 | restricted-v2 rejects it because 1000 is outside the namespace range | Leave runAsUser unset and let OpenShift assign it |
| Using latest base images from Docker Hub | Large images with hundreds of CVEs and surprise changes | Use UBI or minimal images with pinned tags |
| Listening on port 80 inside the container | Bind fails because NET_BIND_SERVICE is dropped | Listen on 8080 and map 80 in the Service |
| Read only root with no writable volume | App crashes when it writes temp files | Mount an emptyDir at /tmp or the cache path |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does my image fail on OpenShift but work in Docker? | Random UID, no root, group 0 permissions, ports above 1024 |
| What does restricted-v2 enforce? | UID from the namespace range, all capabilities dropped, RuntimeDefault seccomp, no privilege escalation, SELinux MCS |
| How do you make a container read only? | readOnlyRootFilesystem plus emptyDir volumes for writable paths |
| How does SELinux help containers? | container_t type and per namespace MCS categories block cross container file access |
| Where does image scanning fit? | In CI with a failing exit code, plus admission or cluster policy for images already running |

#### A weak answer and a strong one

> I make containers secure by scanning images and using anyuid when the app needs root.

> I treat it as layers. Images are built on UBI in two stages, run as USER 1001 with group 0 permissions, and pass a Trivy gate in CI. Deployments set runAsNonRoot, drop all capabilities, block privilege escalation, use RuntimeDefault seccomp and a read only root file system, so they run under restricted-v2 with no exceptions. On the node, SELinux MCS labels keep namespaces apart. In my last project that removed anyuid from 14 deployments.

The strong answer names each layer, shows the actual settings and ends with a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on a laptop with 16 GB of RAM or more.

- **Deploy a root image:** run `oc new-app --image=docker.io/library/nginx:1.27` and watch the pod crash because nginx wants port 80 and root owned paths.
- **Read the reason:** use `oc logs` and `oc get pod -o yaml` to find the permission error and the SCC annotation.
- **Fix it properly:** deploy `registry.access.redhat.com/ubi9/nginx-124` instead, which listens on 8080 and runs as any UID.
- **Harden it:** add the securityContext block from this lesson and confirm with `oc rsh` and `id`.

---

## 12. Key Takeaways

- Container security is layered: image, build, admission, runtime and the node kernel.
- Build images that run as any UID by giving group 0 owner level permissions and using a numeric USER.
- restricted-v2 gives a random UID, drops all capabilities, applies RuntimeDefault seccomp and SELinux MCS labels.
- Add readOnlyRootFilesystem and emptyDir volumes so an attacker cannot write into the app.
- Scan images in CI and fail the build on fixable critical CVEs.
- Next up is **Pod security**, which explains how Pod Security Admission and SCCs decide together whether a pod may run at all.
