# Security Context Constraints

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-security-context-constraints

Veer was a platform engineer at a general insurance company in Pune. The company was moving 38 microservices from a self managed Kubernetes cluster to Red Hat OpenShift Service on AWS, and Veer owned the move. The Helm charts were the same, the images were the same, and the plan said two days. On the first morning, 27 services came up fine. Eleven did not.

Seven pods were in CrashLoopBackOff with errors like `EACCES: permission denied, mkdir '/app/uploads'`. The claims upload service, which handled about 9,000 document uploads a day, was one of them. Four more workloads never got a pod at all, and their ReplicaSets and DaemonSets showed one long line: *unable to validate against any security context constraint*. A colleague in the war room suggested the fastest fix: give every service account the privileged SCC and move on. Veer did not like that idea, and this lesson is about why, and about what Veer did instead.

![Map of this topic. A black header node reads Security Context Constraints and points to six parts. What an SCC is, a gate for every pod. Why OpenShift has them, random UIDs and shared clusters. How one is picked, priority then strictness. Reading failures, forbidden or crashing. Fixing the image, Veer's 11 broken services. And interview questions, what they really ask.](../images/openshift-security-context-constraints/1796024575354-501611975.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Context Constraints Are

> 💡 **In one line**
> 
> A Security Context Constraint, or SCC, is a cluster wide OpenShift policy object that decides what a pod is allowed to ask for, such as which user ID it runs as, which Linux capabilities it gets, which volumes it can mount and whether it can touch the host, and every pod must match at least one SCC it is allowed to use before it is admitted.

An SCC is a cluster scoped resource of kind `SecurityContextConstraints` in the `security.openshift.io/v1` API group. The cluster ships with default SCCs, and administrators can add their own.

The important word is **admission**. SCCs are checked by an admission plugin inside the OpenShift API server, after authentication and RBAC, but before the pod is stored. A pod that breaks the rules is never created at all, which is why Veer saw four workloads with zero pods.

An SCC does two jobs at once. It **validates** the pod, rejecting settings like `privileged: true` that it does not allow. It also **mutates** the pod, filling in defaults such as the user ID, the SELinux label and the fsGroup when the pod does not set them. That second job is the reason Veer's seven services were admitted but then crashed.

> RBAC decides who can create a pod. An SCC decides what that pod is allowed to be.

---

## 2. Why OpenShift Adds SCCs on Top of Kubernetes

OpenShift was built for shared clusters, where many teams run workloads side by side on the same nodes. One careless pod running as root with host access can read other teams' data or break the node. SCCs came years before upstream Kubernetes had a built in answer, and they remain the main pod security control in OpenShift 4.

The biggest visible difference is the user ID. On plain Kubernetes, a container usually runs as whatever `USER` the image declares, and very often that is root. On OpenShift, the default SCC for normal users is `restricted-v2`, and it assigns each pod a high, random looking UID from a range reserved for its namespace, such as 1000720000. The image's `USER` line is ignored unless the pod is allowed a more relaxed SCC.

| Question | Plain Kubernetes | OpenShift with SCCs |
|---|---|---|
| Who does the container run as? | The image USER, often root | A UID from the namespace range, like 1000720000 |
| Which group does it run in? | Whatever the image sets | Root group, GID 0, plus a supplemental group from the range |
| Can it be privileged? | Yes, unless Pod Security Admission blocks it | Only if its SCC allows privileged containers |
| Linux capabilities | Container runtime defaults | All dropped by restricted-v2, only NET_BIND_SERVICE may be added |

OpenShift 4 also runs Kubernetes Pod Security Admission. A label sync controller sets the `pod-security.kubernetes.io` labels on user namespaces to match the SCCs their service accounts can use, so the two systems agree instead of fighting each other.

---

## 3. What an SCC Controls

Every SCC is a list of rules about the security context of a pod and its containers. These are the fields you will read most often.

| SCC field | What it controls | Typical restricted setting |
|---|---|---|
| allowPrivilegedContainer | Whether privileged: true is allowed | false |
| runAsUser | Which UIDs are allowed and how one is picked | MustRunAsRange, from the namespace range |
| seLinuxContext | The SELinux label given to the pod | MustRunAs, using the namespace MCS label |
| fsGroup | The group that owns mounted volumes | MustRunAs, from the namespace range |
| requiredDropCapabilities and allowedCapabilities | Linux capabilities removed and allowed | Drop ALL, allow NET_BIND_SERVICE |
| allowHostNetwork, allowHostPID, allowHostIPC, allowHostPorts | Sharing the node's namespaces and ports | All false |
| volumes and allowHostDirVolumePlugin | Which volume types can be mounted, including hostPath | configMap, secret, emptyDir, PVC and similar, no hostPath |

The strategy names repeat across fields. `RunAsAny` means the pod may use any value. `MustRunAs` means one fixed value. `MustRunAsRange` means a value from a range, by default the namespace range. `MustRunAsNonRoot` means any UID except 0. The next topic walks through these field by field.

---

## 4. How Admission Picks an SCC

A pod can usually use more than one SCC. OpenShift gathers every SCC that either the requesting user or the pod's service account is allowed to use, puts them in order and tries them one by one.

![Admission flow from top to bottom. A pod is created by a Deployment or a user. OpenShift collects the SCCs usable by that user and the pod's service account. It sorts the list by priority, then strictness, then name, highlighted in yellow. It tries each SCC in order and asks whether the pod spec fits, also yellow. On the first fit the pod is admitted, defaults are filled and the openshift.io/scc annotation is set, shown in black. If nothing fits the pod is forbidden with unable to validate against any SCC, shown in grey.](../images/openshift-security-context-constraints/1796024576472-327994613.png)

*The first SCC in the sorted list that fits the pod wins. Order matters.*

- **Priority first:** a higher `priority` number wins. The default `anyuid` SCC has priority 10, so once a service account can use it, it is tried before `restricted-v2`.
- **Then strictness:** among equal priorities, the most restrictive SCC is tried first.
- **Then name:** alphabetical order breaks any remaining tie.
- **Usable means RBAC:** a user or service account can use an SCC when RBAC grants the `use` verb on it. On new clusters, every authenticated user can use `restricted-v2`.

After admission, the pod carries an annotation naming the SCC that let it in.

```bash
oc get pod claims-upload-6f9c7d8b5-q2xkz -n claims \
  -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
oc get scc
```

*The first command shows which SCC admitted a running pod. The second lists the SCCs on the cluster.*

On an OpenShift 4.17 cluster the output looks like this, trimmed to four rows and the most useful columns; your list will be longer.

```plaintext
restricted-v2
NAME            PRIV    CAPS                   SELINUX     RUNASUSER          FSGROUP     SUPGROUP    PRIORITY
anyuid          false   <no value>             MustRunAs   RunAsAny           RunAsAny    RunAsAny    10
nonroot-v2      false   ["NET_BIND_SERVICE"]   MustRunAs   MustRunAsNonRoot   RunAsAny    RunAsAny    <no value>
privileged      true    ["*"]                  RunAsAny    RunAsAny           RunAsAny    RunAsAny    <no value>
restricted-v2   false   ["NET_BIND_SERVICE"]   MustRunAs   MustRunAsRange     MustRunAs   RunAsAny    <no value>
```

---

## 5. Reading an SCC Failure

Veer's eleven failures fell into two groups, and telling them apart is the first skill. If the pod exists and crashes, the SCC admitted it and then the app tripped over the assigned UID. If no pod exists, the SCC admission rejected it, and the reason lives in the events of the controller that tried to create it.

```bash
oc get events -n platform --field-selector reason=FailedCreate
oc get ns claims -o yaml | grep sa.scc
oc exec deploy/claims-upload -n claims -- id
```

*Find rejected pods, see the namespace ranges, and check which user a running container really has.*

On Veer's cluster the output looked like this. The event is trimmed; real ones list every SCC that was tried.

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                MESSAGE
2m          Warning   FailedCreate   daemonset/log-agent   Error creating: pods "log-agent-" is forbidden: unable to validate against any security context constraint: [provider "restricted-v2": .spec.volumes[0]: Invalid value: "hostPath": hostPath volumes are not allowed to be used, provider "anyuid": Forbidden: not usable by user or serviceaccount, provider "privileged": Forbidden: not usable by user or serviceaccount]
    openshift.io/sa.scc.mcs: s0:c27,c19
    openshift.io/sa.scc.supplemental-groups: 1000720000/10000
    openshift.io/sa.scc.uid-range: 1000720000/10000
uid=1000720000 gid=0(root) groups=0(root),1000720000
```

`restricted-v2` was usable but the pod asked for a hostPath volume. The others were *not usable*, because RBAC never granted them to this service account. The last line explains the crashes: the claims upload container runs as UID 1000720000 in group 0, not as root, so a folder owned by root with mode 755 is read only for it.

> **Note**
> 
> Before you apply a change, ask OpenShift which SCC would admit it: `oc adm policy scc-subject-review -f deployment.yaml` prints the SCC that would allow each resource, or nothing when none would.

---

## 6. Fixing Veer's Images the Right Way

![Decision flow from top to bottom. A black node reads pod fails on OpenShift. A yellow node asks whether the pod was created, checking pods and then events. If yes and it then crashed, the cause is permission denied because the image expects root, and the fix in yellow is to fix the image so group 0 can write and it listens on port 8080. If no and it was forbidden, the cause is that it needs host access such as hostPath or host network, and the fix in yellow is a dedicated service account plus the smallest SCC.](../images/openshift-security-context-constraints/1796024577575-676165758.png)

*Two kinds of failure, two different fixes. Neither one is the privileged SCC.*

For the seven crashing services, the problem was the image, not OpenShift. Each image assumed root would own and write its folders. The portable fix is the pattern Red Hat recommends: give the root group the same permissions as the owner, because every OpenShift container runs in group 0 whatever its UID is.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
RUN mkdir -p /app/uploads \
    && chgrp -R 0 /app \
    && chmod -R g=u /app
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*chgrp and chmod g=u let any UID in group 0 write where the owner can. USER 1001 keeps it non root on plain Kubernetes too.*

Two services were nginx frontends listening on port 80 and writing to `/var/cache/nginx`. Veer switched them to the `nginxinc/nginx-unprivileged` base image, which listens on 8080 and keeps its cache and pid file in writable places. The Deployment needed no SCC fields, only the safe settings.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-upload
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-upload
  template:
    metadata:
      labels:
        app: claims-upload
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: app
          image: quay.io/acme-insure/claims-upload:2.4.1
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: uploads
              mountPath: /app/uploads
      volumes:
        - name: uploads
          emptyDir: {}
```

*No runAsUser. OpenShift fills it from the namespace range, and plain Kubernetes uses the image USER.*

---

## 7. Granting an SCC When You Truly Need One

The four forbidden workloads were different. Three were old batch jobs that hard coded `runAsUser: 0`, and Veer removed that line after confirming the jobs did not need root. The fourth was a log agent DaemonSet reading `/var/log` on every node, which genuinely needs host access. Veer replaced it with the Red Hat OpenShift Logging operator, which manages its own collector. For anything that truly needs more, the rule is a dedicated service account and the smallest SCC that works.

```bash
oc create serviceaccount legacy-reports -n reports
oc adm policy add-scc-to-user anyuid -z legacy-reports -n reports
oc set serviceaccount deployment/legacy-reports legacy-reports -n reports
```

*-z names a service account in the namespace given by -n. Never grant an SCC to the default service account.*

```plaintext
serviceaccount/legacy-reports created
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:anyuid added: "legacy-reports"
deployment.apps/legacy-reports serviceaccount updated
```

> 💡 **Why not just use privileged?**
> 
> The privileged SCC allows every capability, host namespaces, hostPath and any UID including root. A container that breaks out with that SCC owns the node and everything scheduled on it, including other teams' pods and secrets. Veer's colleague wanted to save an afternoon. The real fix took two days and left no service with extra access.

Veer finished the migration on the fourth day. All 38 services ran under `restricted-v2` except one reporting job on `anyuid`, and the claims upload service handled the next morning's 9,000 uploads without a single error.

---

## 8. Common Myths

**✅ Pros**

- Reality: most images only need group 0 write access and an unprivileged port to run under restricted-v2.
- Reality: SCCs are enforced at admission, so a pod that breaks the rules is never created.
- Reality: the default SCC ignores the image USER and assigns a UID from the namespace range.
- Reality: granting anyuid can change behaviour for every pod using that service account, because of its priority of 10.

**❌ Cons**

- Myth: images from Docker Hub need anyuid or privileged to run on OpenShift.
- Myth: SCCs kill containers that misbehave after they start.
- Myth: if the Dockerfile says USER 1001, the pod runs as 1001 on OpenShift.
- Myth: giving a service account extra SCCs is harmless if pods do not ask for them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting privileged to fix a crash | A container escape owns the whole node | Fix the image permissions and port first |
| Adding an SCC to the default service account | Every pod in the namespace gets the extra access | Create a dedicated service account per workload |
| Hard coding runAsUser: 0 or a fixed UID | restricted-v2 rejects UIDs outside the namespace range | Leave runAsUser unset and let OpenShift fill it |
| Looking for errors in pod logs when no pod exists | Nothing to read, time wasted | Check FailedCreate events on the ReplicaSet or DaemonSet |
| Editing the default SCCs | Upgrades reset them and other workloads change | Create a custom SCC and grant it narrowly |

---

## 10. Interview Questions on This Topic

SCCs come up in almost every OpenShift interview.

| Question | What a strong answer includes |
|---|---|
| What is an SCC? | Cluster scoped policy, admission time, validates and mutates pod security settings |
| Why does my image fail on OpenShift but work on Kubernetes? | Random UID in group 0, root owned folders, ports below 1024 |
| How is an SCC chosen? | Usable SCCs via RBAC use verb, sorted by priority, strictness, name, first fit wins |
| How do you see which SCC a pod got? | The openshift.io/scc annotation on the pod |
| How do you grant an SCC safely? | Dedicated service account, smallest SCC, oc adm policy add-scc-to-user with -z |

#### A weak answer and a strong one

> SCCs are like security settings in OpenShift. If a pod fails, you give it the anyuid or privileged SCC.

> An SCC is a cluster scoped admission policy that validates a pod's security context and fills defaults like the UID. OpenShift picks the first usable SCC by priority and strictness and records it in the openshift.io/scc annotation. In a migration I fixed seven crashing services by making images group 0 writable, and only one job got anyuid, on its own service account.

The strong answer explains admission and selection, names the annotation to check, and shows least privilege judgement.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local (CRC) on your laptop. Both are free with a Red Hat account.

1. Create a project and run `oc new-app --image=docker.io/library/nginx:1.27`. Watch the pod crash with a permission error in `oc logs`.
2. Read the SCC annotation on the pod, then run `oc get project` with `-o yaml` on your project and find the UID range annotations.
3. Delete it and deploy `docker.io/nginxinc/nginx-unprivileged:1.27` instead. It should run under restricted-v2.
4. Run `oc exec` with `id` inside the new pod and note the UID and group 0.
5. Run `oc adm policy scc-subject-review` against a Deployment YAML that sets `privileged: true` and read why nothing allows it.

---

## 12. Key Takeaways

- An SCC is a cluster scoped OpenShift policy that validates and fills in a pod's security settings at admission time.
- restricted-v2 is the default for normal users, and it runs containers with a UID from the namespace range in group 0.
- OpenShift tries usable SCCs by priority, then strictness, then name, and the first fit wins.
- A crashing pod usually means the image needs fixing; a forbidden pod means no usable SCC allows what it asks for.
- Grant extra SCCs only to dedicated service accounts, and never reach for privileged to save time.
- Next up is **SCC**, which opens up an SCC object field by field and shows how to grant, review and pin SCCs with RBAC.
