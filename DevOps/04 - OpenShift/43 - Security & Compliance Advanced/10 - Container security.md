# Container security

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-container-security-2

Esha was the senior SRE at a telemedicine startup in Hyderabad. Its consult API, a Node.js service on OpenShift 4.17, handled about 40,000 video consultations a week, and patient records sat one network hop away. Before a hospital chain signed a contract, the startup paid for a penetration test. The report came back on a Thursday evening with a red first page.

The testers had used a vulnerable npm package to run code inside one consult API pod. From there they used the image's own `curl` to download a crypto miner into the app folder, and it burned all 8 cores of the worker node for 20 minutes before anyone noticed. The image was 1.1 GB, based on a full Debian image with 412 known CVEs. One line in the report gave Esha hope: every attempt to read files belonging to other pods or the host had failed. Something underneath had held. This lesson explains what held, and how Esha closed every other gap.

![Map of this topic. A black header node reads Container security and points to six parts in a dashed box. Defence layers, from process to kernel. Images for any UID, with UBI, group 0 and USER 1001. SELinux and MCS, the wall that held. Runtime hardening, read only root, limits and egress. Capabilities and seccomp, what the process may ask. Esha's pentest, replayed with fixes.](../images/openshift-container-security-2/1796028040563-565641484.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Security Means

> 💡 **In one line**
> 
> Container security is the set of controls that keep a containerised process limited to its own job, from a small trusted image, through Linux capabilities, seccomp and SELinux, down to the node kernel, so that a compromised app cannot reach the host or its neighbours.

The previous lesson covered *admission*: what a pod is allowed to request. This one covers what the running process actually experiences. On OpenShift, every container is a Linux process started by **CRI-O** through an OCI runtime (runc or crun, depending on the release) on **Red Hat Enterprise Linux CoreOS** (RHCOS) nodes. The kernel is shared, so security comes from stacking several independent limits on that process.

No single layer is enough. Attackers chain small weaknesses, so the goal is that each step they try hits a different wall.

---

## 2. The Defence Layers on an OpenShift Node

![Defence layers from top to bottom. The app process in the container, node server.js running as UID 1000700000. Capabilities, all dropped with no privilege escalation. seccomp RuntimeDefault, risky system calls refused. In yellow, SELinux container_t with a unique MCS pair per namespace. In yellow, namespaces and cgroups giving the process its own view and capped CPU and memory. At the bottom in black, the RHCOS node kernel with CRI-O on an immutable host OS.](../images/openshift-container-security-2/1796028041636-685773119.png)

*Each layer limits the process in a different way. An attacker has to beat all of them, not one.*

| Layer | What it limits | Who sets it on OpenShift |
|---|---|---|
| Image contents | Which tools an attacker finds lying around | You, in the Dockerfile |
| User ID | File ownership and root powers | restricted-v2 picks a namespace UID |
| Capabilities | Privileged kernel operations like raw sockets | SCC drops ALL by default |
| seccomp | Which system calls the process may make | RuntimeDefault profile via the SCC |
| SELinux | Which files and processes it can touch | CRI-O labels every container container_t |
| cgroups | CPU, memory and PID usage | Your resource requests and limits |
| Network | Where traffic can go | NetworkPolicy and EgressFirewall |

---

## 3. SELinux and MCS: The Wall That Held

RHCOS runs SELinux in enforcing mode. CRI-O starts every container process with the type `container_t` and a pair of MCS categories that comes from the namespace's `openshift.io/sa.scc.mcs` annotation. Files inside the container get `container_file_t` with the same pair. A process may only touch files whose categories match its own.

Esha checked this on a worker node. `oc debug` starts a privileged debug pod on the node, and `chroot /host` switches into the host file system.

```bash
oc debug node/worker-2.ocp.example.in
chroot /host
getenforce
ps -eZ | grep node
```

*Inspect SELinux mode and container process labels from a node debug shell.*

```plaintext
Enforcing
system_u:system_r:container_t:s0:c15,c26 412873 ? 00:03:12 node
system_u:system_r:container_t:s0:c7,c19  398112 ? 00:11:40 node
```

The two `node` processes belong to different namespaces, so their category pairs differ. When the testers tried to read another pod's volume, the kernel refused, and the audit log on the node recorded it.

```bash
grep denied /var/log/audit/audit.log | tail -1
```

```plaintext
type=AVC msg=audit(1795867812.402:9182): avc:  denied  { read } for  pid=412990 comm="cat" name="visit-notes.json" dev="nvme1n1" ino=2219841 scontext=system_u:system_r:container_t:s0:c15,c26 tcontext=system_u:object_r:container_file_t:s0:c7,c19 tclass=file permissive=0
```

> **Note**
> 
> Never run `setenforce 0` on a node to make a problem go away. It switches off the one control that stopped Esha's testers, for every pod on that node.

---

## 4. Capabilities and seccomp: What the Process May Ask

Root inside a container is powerful because of **Linux capabilities**, which split root's powers into pieces such as `CAP_NET_RAW` and `CAP_SYS_ADMIN`. The old consult API ran under `anyuid` as root with the runtime's default set. You can read the effective set straight from `/proc` inside the container.

```bash
oc exec deploy/consult-api -n telehealth -- grep -E 'CapEff|CapBnd|Seccomp' /proc/1/status
```

*Effective and bounding capability sets plus the seccomp mode of the main process.*

```plaintext
CapEff:	00000000000005fb
CapBnd:	00000000000005fb
Seccomp:	0
Seccomp_filters:	0
```

Decoded with `capsh --decode=5fb` on any Linux machine, that mask is chown, dac_override, fowner, fsetid, kill, setgid, setuid, setpcap and net_bind_service. Seccomp mode 0 means no system call filter at all. After the move to `restricted-v2` the same command returns this:

```plaintext
CapEff:	0000000000000000
CapBnd:	0000000000000000
Seccomp:	2
Seccomp_filters:	1
```

All capabilities are gone, even from the bounding set, so nothing can gain them later. Seccomp mode 2 means a filter is active. The `RuntimeDefault` profile blocks system calls that normal apps never need, such as loading kernel modules or creating new mount namespaces, which removes many container escape paths.

---

## 5. Building Images That Run as Any UID

Most of the old image's 412 CVEs came from packages the app never used. Esha rebuilt it on Red Hat's **Universal Base Image** (UBI) with a multi stage build, so the final image carries Node.js and the app, and nothing else.

![Image build flow in three rows. First row, left to right: the build stage on ubi9/nodejs-22 runs npm ci, then the runtime stage on nodejs-22-minimal, which has no compiler. Second row: in yellow, group 0 owns the files using chown 1001:0 and chmod g=u, then USER 1001, never root in the image. Last row, in black: on OpenShift the container runs as any namespace UID.](../images/openshift-container-security-2/1796028042466-280009683.png)

*A multi stage UBI build that works under the random UID restricted-v2 assigns.*

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-22:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --chown=1001:0 . .

FROM registry.access.redhat.com/ubi9/nodejs-22-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build --chown=1001:0 /opt/app-root/src ./
RUN mkdir -p /opt/app-root/src/uploads && chmod -R g=u /opt/app-root/src/uploads
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*Checked with hadolint. The final stage has no compiler, no package build tools and no curl.*

- **Two stages:** `npm ci` runs in the full builder image. Only the finished app folder is copied into the minimal image.
- **--chown=1001:0:** files belong to group 0. OpenShift runs the container as a random UID that is always in group 0.
- **chmod -R g=u:** gives group 0 the same rights as the owner, so the random UID can write uploads.
- **USER 1001:** a numeric non root user, so the image never defaults to root anywhere.

The new image was 180 MB, and a scan with `trivy image --severity HIGH,CRITICAL --ignore-unfixed` found nothing to fix. Across all severities, 9 low and medium findings remained, all in base packages that Red Hat had not yet patched.

---

## 6. Runtime Hardening in the Deployment

A good image still needs a careful deployment. These settings removed the testers' next steps.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: consult-api
  namespace: telehealth
spec:
  replicas: 4
  selector:
    matchLabels:
      app: consult-api
  template:
    metadata:
      labels:
        app: consult-api
    spec:
      serviceAccountName: consult-api
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: quay.example.in/telehealth/consult-api@sha256:7c1e4a9b2f0d5e8c3a6b9d2e5f8a1c4b7e0d3f6a9c2b5e8d1f4a7c0b3e6d9f2a
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              cpu: "1"
              memory: 512Mi
          volumeMounts:
            - name: tmp
              mountPath: /tmp
            - name: uploads
              mountPath: /opt/app-root/src/uploads
      volumes:
        - name: tmp
          emptyDir:
            sizeLimit: 64Mi
        - name: uploads
          emptyDir:
            sizeLimit: 512Mi
```

*Validated with kubeconform and yamllint.*

- **readOnlyRootFilesystem:** nothing can be written into the app folder or system paths. Only the two small `emptyDir` volumes are writable, and each has a size cap.
- **CPU limit of 1 core:** a miner could no longer eat all 8 cores; the cgroup throttles it.
- **automountServiceAccountToken: false:** the API never talks to Kubernetes, so a token in the pod would only help an attacker.
- **Image by digest:** the exact bytes that were scanned are the bytes that run.

The last gap was the network. The testers downloaded their tool from the internet, yet the API only needs DNS and its database. A default deny egress policy fixed that.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: consult-api-egress
  namespace: telehealth
spec:
  podSelector:
    matchLabels:
      app: consult-api
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: openshift-dns
      ports:
        - protocol: UDP
          port: 5353
        - protocol: TCP
          port: 5353
    - to:
        - podSelector:
            matchLabels:
              app: consult-db
      ports:
        - protocol: TCP
          port: 5432
```

*OpenShift DNS pods listen on port 5353 behind the service's port 53, so the policy allows 5353.*

---

## 7. Esha's Pentest, Replayed

Three weeks later the same testers came back with the same vulnerable package planted in a staging build. Here is how each step went.

1. **Remote code execution:** still possible through the planted package. That is why the layers below matter.
2. **Look for tools:** no `curl`, `wget` or shell utilities beyond the minimal set in the image.
3. **Download a miner with Node itself:** the egress policy dropped the connection.
4. **Write into the app folder:** refused by the read only root file system.
5. **Raise privileges:** no capabilities, no setuid escalation, and seccomp refused the mount and module calls.
6. **Reach another pod's files:** denied by SELinux, exactly as before.

> 💡 **The real lesson**
> 
> None of these controls is clever on its own. The win came from stacking them so that every step an attacker takes needs a different bypass. Esha's report went from a red first page to two low findings.

---

## 8. Watching Containers at Runtime

Prevention is not the whole story. Red Hat Advanced Cluster Security for Kubernetes (RHACS) can scan images, check deployments against policies and watch process activity at runtime. It ships default policies that flag things such as package managers or shells run inside a container, and with enforcement turned on it deletes a pod that breaks a runtime policy. Esha used it to alert the on call channel whenever an unexpected process started in the telehealth namespace.

Even without RHACS, two habits help: send pod and node logs to a central store, and review `oc get events` for repeated OOMKilled or CrashLoopBackOff pods, which often show a process doing something it never did before.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: containers share the node kernel, so isolation depends on stacked kernel controls.
- Reality: SELinux in enforcing mode is a key reason escapes fail on OpenShift.
- Reality: a smaller image removes tools attackers rely on and most CVEs with them.
- Reality: a non root process can still burn CPU or leak data without limits and egress rules.

**❌ Cons**

- Myth: a container is a small VM with its own kernel.
- Myth: SELinux only causes problems, so disable it when in doubt.
- Myth: image size is only about pull speed.
- Myth: once a container runs as non root, it is secure.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building on a full OS image | Hundreds of unused packages and CVEs | Use UBI minimal or micro with a multi stage build |
| Files owned only by the image user | Random UID cannot write; pod crashes | chown to group 0 and chmod g=u |
| No CPU or memory limits | One compromised pod starves the node | Set requests and limits on every container |
| Allowing all egress | Attackers download tools and send data out | Default deny egress with a NetworkPolicy |
| Running setenforce 0 on a node | Removes isolation for every pod there | Read the AVC denial and fix labels or volumes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does OpenShift isolate containers on one node? | Namespaces, cgroups, dropped capabilities, seccomp, SELinux container_t with MCS |
| Why do OpenShift images use group 0 permissions? | Pods run as a random UID that is always in group 0 |
| What does readOnlyRootFilesystem stop? | Writes to app and system paths; only mounted volumes stay writable |
| How would you check a container's capabilities? | Read CapEff and CapBnd in /proc/1/status and decode with capsh |
| A pod is compromised. What limits the damage? | Minimal image, no token, limits, egress policy, SELinux, runtime alerts |

#### A weak answer and a strong one

> Containers are isolated, so if one is hacked the others are safe. We also scan images for vulnerabilities.

> Containers share the kernel, so I stack controls. A minimal UBI image with USER 1001 and group 0 permissions, restricted-v2 so capabilities are dropped and seccomp is on, SELinux keeps the MCS labels apart, plus a read only root, CPU limits and default deny egress. In a pentest that stack turned a crypto miner incident into two low findings.

The strong answer starts from the shared kernel, names concrete controls and ends with a measured result.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which gives you an OpenShift project in the browser, or OpenShift Local on your laptop.

- **Deploy a UBI app:** `oc new-app registry.access.redhat.com/ubi9/httpd-24 --name=web`.
- **Check the user:** `oc exec deploy/web -- id` and note the UID and group 0.
- **Read the limits:** `oc exec deploy/web -- grep -E 'CapEff|Seccomp' /proc/1/status`.
- **Try to write:** `oc exec deploy/web -- touch /usr/bin/test` and read the permission error.
- **Shrink an image:** rebuild one of your own images on `ubi9/ubi-minimal` and compare sizes with `podman images`.

---

## 12. Key Takeaways

- Containers share the node kernel, so security comes from stacking capabilities, seccomp, SELinux, cgroups and network rules.
- SELinux container_t with per namespace MCS labels is what stops one pod reading another pod's files.
- Build on UBI with a multi stage Dockerfile, USER 1001 and group 0 permissions so images run as any UID.
- Add a read only root, resource limits, no service account token and default deny egress in every deployment.
- Esha's stack turned a red pentest report into two low findings.
- Next up is **Supply-chain security**, which covers how to trust the code and images that reach your cluster in the first place.
