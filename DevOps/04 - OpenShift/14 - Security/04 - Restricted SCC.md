# Restricted SCC

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-restricted-scc

Yuvan worked on the platform team at a logistics company in Chennai. Its shipment tracking API answered about 1.2 lakh lookups a day from delivery partners and customers. The company was moving the API from an Amazon EKS cluster to a new Azure Red Hat OpenShift cluster, and the cutover was booked for a Saturday release window from 1 AM to 3 AM.

At 1:20 AM the Helm install finished, but the Deployment showed 0 of 4 pods ready. The ReplicaSet events said the pods were forbidden, with three separate complaints about `runAsUser`, `fsGroup` and `allowPrivilegeEscalation`. The platform rule on the new cluster was clear: application teams run under the restricted SCC, with no anyuid exceptions. Yuvan rolled back to EKS at 1:45 AM, and spent the next week learning exactly what restricted means. This lesson is what Yuvan learned.

![Map of this topic. A black header node reads Restricted SCC and points to six parts. What it is, the default for every app. restricted versus v2, what changed in 4.11. Every setting, read line by line. Yuvan's chart, three rejected settings. Making apps pass, the pod spec and the image. And interview questions, what they really ask.](../images/openshift-restricted-scc/1796024959280-59535368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Restricted SCC Is

> 💡 **In one line**
> 
> The restricted SCC, today named restricted-v2, is the default and most locked down SCC that normal OpenShift workloads run under: it assigns a non root UID from the namespace range, drops every Linux capability, blocks privilege escalation and host access, and requires the runtime default seccomp profile.

On a new OpenShift 4 cluster, every authenticated user and therefore every service account can use `restricted-v2`. Unless someone grants more, this is the SCC that admits your pods. The previous topics explained how SCCs are chosen and granted. This one is about living inside restricted-v2, because the best outcome for an app team is to never need anything else.

Think of restricted-v2 as the contract between the platform team and every app team. The platform promises a working pod. The app promises not to need root, host access or special powers. Most modern apps can keep that promise with small changes.

> If your app runs under restricted-v2, it will run almost anywhere, including plain Kubernetes with Pod Security Admission set to restricted.

---

## 2. restricted vs restricted-v2

OpenShift 4.11 added `restricted-v2` to line up with the Kubernetes Pod Security Admission *restricted* profile. The older `restricted` SCC still exists. On clusters upgraded from 4.10 or earlier, authenticated users keep access to it; on fresh installs they only get restricted-v2.

| Setting | restricted (old) | restricted-v2 (current default) |
|---|---|---|
| Capabilities removed | KILL, MKNOD, SETUID, SETGID | ALL |
| Capabilities a pod may add | None | NET_BIND_SERVICE |
| allowPrivilegeEscalation | Allowed | Not allowed, set to false |
| seccomp profile | Not required | runtime/default required |
| runAsUser | MustRunAsRange | MustRunAsRange |
| SELinux and fsGroup | MustRunAs from namespace | MustRunAs from namespace |
| Host network, PID, IPC, hostPath | Not allowed | Not allowed |

So restricted-v2 is stricter in three ways: it drops every capability, it switches off privilege escalation, and it insists on a seccomp profile. If a pod is fine under restricted-v2 it is fine under restricted, but not always the other way round.

---

## 3. Every Setting of restricted-v2

```bash
oc get scc restricted-v2 -o yaml
```

*Read the SCC itself. Every line below matters to your pods.*

On an OpenShift 4.16 cluster the output looks like this, trimmed of metadata annotations; it should match yours closely.

```plaintext
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
allowedCapabilities:
- NET_BIND_SERVICE
apiVersion: security.openshift.io/v1
defaultAddCapabilities: null
fsGroup:
  type: MustRunAs
groups: []
kind: SecurityContextConstraints
metadata:
  name: restricted-v2
priority: null
readOnlyRootFilesystem: false
requiredDropCapabilities:
- ALL
runAsUser:
  type: MustRunAsRange
seLinuxContext:
  type: MustRunAs
seccompProfiles:
- runtime/default
supplementalGroups:
  type: RunAsAny
users: []
volumes:
- configMap
- csi
- downwardAPI
- emptyDir
- ephemeral
- persistentVolumeClaim
- projected
- secret
```

- **runAsUser: MustRunAsRange:** the UID must come from the namespace range, for example 1000650000 to 1000659999. A fixed UID like 1001 is rejected.
- **fsGroup: MustRunAs:** volume group ownership must come from the namespace range too, so `fsGroup: 1001` is rejected as well.
- **seLinuxContext: MustRunAs:** every pod gets the project's MCS label, which keeps projects apart on the same node.
- **requiredDropCapabilities: ALL:** the container starts with no Linux capabilities. Only NET_BIND_SERVICE may be added back.
- **allowPrivilegeEscalation: false:** a process cannot gain more privileges than its parent, so `sudo` and setuid binaries stop working.
- **seccompProfiles: runtime/default:** the container runtime's default system call filter is applied.
- **volumes:** only configMap, csi, downwardAPI, emptyDir, ephemeral, persistentVolumeClaim, projected and secret. No hostPath.
- **readOnlyRootFilesystem: false:** the root filesystem may stay writable. You can still choose read only in your own pod spec.

---

## 4. What It Does to Your Pod

restricted-v2 both checks your pod and fills in what you left out. A Deployment with no security settings at all is usually admitted, and comes out looking quite different.

![Flow from top to bottom. A white node: a pod with no security settings, a plain Deployment YAML. A yellow node: restricted-v2 validates, no root UID, no host access, no escalation. Another yellow node: restricted-v2 fills defaults, the UID, fsGroup, SELinux level and seccomp profile. A black node at the end: a running container that is non root with zero capabilities.](../images/openshift-restricted-scc/1796024960224-441285229.png)

*Validate first, then fill in. The pod you get is not quite the pod you wrote.*

```bash
oc exec deploy/tracking-api -n tracking -- id
oc exec deploy/tracking-api -n tracking -- grep -E '^(CapEff|CapBnd|NoNewPrivs|Seccomp):' /proc/1/status
```

*Check the user and the kernel level security state of the main process.*

Inside a pod admitted by restricted-v2 the output looks like this; your UID will differ.

```plaintext
uid=1000650000 gid=0(root) groups=0(root),1000650000
CapEff:	0000000000000000
CapBnd:	0000000000000000
NoNewPrivs:	1
Seccomp:	2
```

Zero effective and bounding capabilities, `NoNewPrivs` set to 1 because escalation is off, and `Seccomp: 2`, which means a filter is active. The process runs as a high UID in group 0. That is restricted-v2 at the kernel level.

---

## 5. Why Yuvan's Chart Was Rejected

The chart had been written for EKS, where a security minded developer had hard coded a non root user. On EKS that was good practice. On OpenShift it broke admission.

```bash
oc get events -n tracking --field-selector reason=FailedCreate -o custom-columns=MESSAGE:.message --no-headers | head -1
```

The event looked like this, trimmed to the restricted-v2 part.

```plaintext
Error creating: pods "tracking-api-6b8f9d7c5-" is forbidden: unable to validate against any security context constraint: [provider "restricted-v2": .spec.securityContext.fsGroup: Invalid value: []int64{1001}: 1001 is not an allowed group, provider "restricted-v2": .containers[0].runAsUser: Invalid value: 1001: must be in the ranges: [1000650000, 1000659999], provider "restricted-v2": .containers[0].allowPrivilegeEscalation: Invalid value: true: Allowing privilege escalation for containers is not allowed]
```

| Chart setting | Why restricted-v2 rejects it | Fix |
|---|---|---|
| runAsUser: 1001 | Outside the namespace UID range | Leave it unset on OpenShift |
| fsGroup: 1001 | Outside the namespace group range | Leave it unset on OpenShift |
| allowPrivilegeEscalation: true | Escalation is never allowed | Set it to false everywhere |
| containerPort: 80 | Allowed, but a non root process usually cannot bind it | Listen on 8080 |

---

## 6. Writing a Pod Spec That Passes

Yuvan rewrote the chart's values so the security settings say only what is true on every platform, and leave the UID to the platform.

```yaml
replicaCount: 4
image:
  repository: acr-logistics.azurecr.io/tracking-api
  tag: "3.8.2"
service:
  port: 80
  targetPort: 8080
podSecurityContext:
  runAsNonRoot: true
  seccompProfile:
    type: RuntimeDefault
containerSecurityContext:
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: ["ALL"]
```

*values-openshift.yaml: no runAsUser and no fsGroup. The Service still exposes port 80 and forwards to 8080.*

Every line here is either something restricted-v2 would set anyway or something stricter. `runAsNonRoot: true` is safe because OpenShift assigns a non zero UID. `readOnlyRootFilesystem: true` is optional, so the app needs an `emptyDir` mounted wherever it writes temporary files. The rendered Deployment template is plain Kubernetes.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: tracking
spec:
  replicas: 4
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
          image: acr-logistics.azurecr.io/tracking-api:3.8.2
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*The same spec passes restricted-v2 on OpenShift and the restricted Pod Security profile on plain Kubernetes.*

> **Note**
> 
> restricted-v2 lists NET_BIND_SERVICE as an allowed capability, but for a process that is not root, adding it in the pod spec usually does not let it bind port 80 on its own. Listening on 8080 and letting the Service or Route map port 80 is the simple, reliable choice.

---

## 7. Making the Image Fit

![Readiness checklist in two rows. Top row from left to right: no fixed UID, drop runAsUser. Port 8080, not 80 or 443. Group 0 writable using chmod g=u, in yellow. Bottom row from left to right: no sudo or setuid because escalation is off. Allowed volumes only, such as PVC, emptyDir and secret. Finally, in black, the app passes restricted-v2 and needs no SCC grant.](../images/openshift-restricted-scc/1796024961184-819503746.png)

*Six checks that let almost any app run under restricted-v2.*

The pod spec was half the work. The image also had to stop assuming root. Yuvan's Dockerfile for the Node.js API ended up like this.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
RUN chgrp -R 0 /app \
    && chmod -R g=u /app
ENV PORT=8080
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*USER 1001 is ignored under restricted-v2 but keeps the image non root elsewhere. Group 0 gets the owner's permissions.*

> 💡 **The one idea behind all of this**
> 
> Under restricted-v2 you never know your UID in advance, but you always know your group: 0. So write images that trust the group, not the user. Make writable paths group 0 owned and group writable, listen on a high port, and never rely on sudo. Do that and the platform's random UID stops being a problem.

The next Saturday, Yuvan ran `oc adm policy scc-subject-review -f` on the rendered manifests before the window opened, and every resource showed restricted-v2. The install finished at 1:12 AM, all 4 pods were ready a minute later, and the tracking API served its first lookups from OpenShift before 1:30 AM, with no SCC exception requested.

---

## 8. Common Myths

**✅ Pros**

- Reality: restricted-v2 assigns a UID from the namespace range, and a fixed UID outside it is rejected.
- Reality: most apps need no capabilities at all, so dropping ALL changes nothing for them.
- Reality: restricted-v2 allows PVCs, and fsGroup makes the volume writable for the pod.
- Reality: a spec that passes restricted-v2 usually passes the Kubernetes restricted Pod Security profile too.

**❌ Cons**

- Myth: setting a non root runAsUser like 1001 makes a pod OpenShift friendly.
- Myth: dropping all capabilities breaks normal web applications.
- Myth: you need anyuid to use persistent storage.
- Myth: OpenShift friendly manifests only work on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding runAsUser or fsGroup | Admission rejects values outside the namespace range | Leave them unset and let OpenShift fill them |
| Setting allowPrivilegeEscalation: true | restricted-v2 forbids it, so the pod is never created | Set it to false explicitly |
| Listening on port 80 in the container | The non root process fails to bind | Listen on 8080 and map 80 in the Service |
| Using sudo in an entrypoint script | No new privileges blocks it at runtime | Do privileged setup at image build time |
| Asking for anyuid at the first error | Weaker security and a platform exception to track | Read the event and fix the spec or image |

---

## 10. Interview Questions on This Topic

This topic tests whether a candidate can make real applications run securely on OpenShift, not just name SCCs.

| Question | What a strong answer includes |
|---|---|
| What does restricted-v2 enforce? | Namespace UID range, drop ALL, no escalation, runtime/default seccomp, no host access |
| How does it differ from restricted? | v2 drops all capabilities, forbids escalation and requires seccomp; added in 4.11 |
| Why does runAsUser: 1001 fail? | MustRunAsRange only accepts UIDs from the namespace annotation |
| How do you make an image work? | Group 0 writable paths, high port, no sudo, no fixed UID |
| Can one manifest work on EKS and OpenShift? | Yes, with runAsNonRoot, seccomp, drop ALL and no fixed UID |

#### A weak answer and a strong one

> restricted-v2 is the strict SCC. If the app does not run under it, we ask the admin for anyuid.

> restricted-v2 gives a UID from the namespace range, drops every capability, blocks escalation and requires runtime/default seccomp. When a Helm chart with runAsUser 1001 and fsGroup 1001 was rejected, I removed both, set escalation to false, moved the app to port 8080 and made its paths group 0 writable. It then passed with no SCC grant.

The strong answer lists the real settings, explains the most common rejection and shows how to fix the app rather than weaken the platform.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local (CRC).

1. Write a Deployment that sets `runAsUser: 1001` and `allowPrivilegeEscalation: true`, apply it and read the FailedCreate event.
2. Remove both lines, apply again and confirm the pod's `openshift.io/scc` annotation says restricted-v2.
3. Run the `id` and `/proc/1/status` commands from Section 4 inside the pod and explain each value.
4. Add `readOnlyRootFilesystem: true` and an `emptyDir` at `/tmp`, then confirm the app still starts.
5. Apply the same manifest to a local kind cluster with a namespace labelled `pod-security.kubernetes.io/enforce=restricted` and see it pass there too.

---

## 12. Key Takeaways

- restricted-v2 is the default SCC on new OpenShift 4 clusters and the one every app should aim to run under.
- It uses the namespace UID range, drops ALL capabilities, forbids privilege escalation and requires runtime/default seccomp.
- Hard coded runAsUser and fsGroup values are the most common reason pods are rejected.
- Images should be group 0 writable, listen on a high port and never rely on sudo.
- A spec built for restricted-v2 also passes the Kubernetes restricted Pod Security profile.
- Next up is **Privileged SCC**, which looks at the opposite end: what privileged allows, who really needs it and how to keep it contained.
