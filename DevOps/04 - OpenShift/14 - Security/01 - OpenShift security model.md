# OpenShift security model

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-security-model

Sara was a platform engineer at a health tech company in Bengaluru that processed insurance claims for about 300 hospitals. The company was moving 40 microservices from a plain Kubernetes cluster to Red Hat OpenShift, because a large hospital chain wanted a security audit before signing a contract worth ₹4.2 crore a year.

The first deployment went badly. Of the 40 services, 11 went into `CrashLoopBackOff` within minutes. The nginx front end said `bind() to 0.0.0.0:80 failed (13: Permission denied)`. A Python worker could not write to `/app/tmp`. One old billing service would not even get a pod created. On Slack, a senior developer wrote: "OpenShift is broken. Just give every service account anyuid and move on." The audit was three weeks away.

Sara knew that granting `anyuid` everywhere would throw away the exact protections the auditors were coming to check. To fix this properly, Sara first had to understand how OpenShift thinks about security as a whole.

![Map of this topic. A black header node says OpenShift security model and points to six parts in a dashed box. Secure by default, stricter than Kubernetes. Who are you, OAuth and identity. What may you do, RBAC and SCCs. Runtime isolation, UIDs, SELinux and seccomp. Sara's migration, 11 pods fixed. And interview questions, what they really ask.](../images/openshift-openshift-security-model/1796025199553-269653963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Secure by Default: What Changes From Kubernetes

> 💡 **In one line**
> 
> The OpenShift security model is a set of layers, authentication, RBAC authorization, Security Context Constraints at admission and SELinux plus random UIDs at runtime, that every request and every pod must pass, with the strictest settings applied by default instead of left to each team.

Plain Kubernetes gives you the building blocks and lets you decide how strict to be. A pod without a security context runs as whatever user the image says, often root. OpenShift flips that default. Unless someone grants more, a normal pod:

- runs as a **random high UID** picked from a range owned by its namespace, never root,
- has **all Linux capabilities dropped** except that it may add back `NET_BIND_SERVICE`,
- cannot escalate privileges, and uses the `RuntimeDefault` **seccomp** profile,
- gets a unique **SELinux** category label per namespace, so containers in different projects cannot read each other's files even if they escape,
- cannot use host networking, host paths or host ports.

These defaults come from the `restricted-v2` Security Context Constraint, which every authenticated service account can use. This is why Sara's 11 pods failed: they were built assuming root, and OpenShift said no.

---

## 2. The Layers a Request Passes Through

Every action, from `oc apply` on a laptop to a pod created by a CI pipeline, goes through the same path.

![Security layers in two rows. Top row: a user or service account, through oc apply or a pipeline, goes to authentication with OAuth and tokens, then to authorization with RBAC roles, both in yellow. Bottom row: admission with SCC and pod security in yellow, then the object is stored in etcd and then scheduled, then the runtime on RHCOS with SELinux and a random UID, shown in black.](../images/openshift-openshift-security-model/1796025200660-595436541.png)

*Each layer answers one question. Failing any one stops the request.*

| Layer | Question it answers | Main OpenShift pieces |
|---|---|---|
| Authentication | Who are you? | Built in OAuth server, identity providers (htpasswd, LDAP, OpenID Connect), service account tokens |
| Authorization | Are you allowed to do this? | RBAC: Roles, ClusterRoles, RoleBindings, default roles admin, edit and view |
| Admission | Is this object safe to run? | Security Context Constraints, Pod Security Admission, quotas |
| Runtime | If something breaks out, how far can it go? | RHCOS, CRI-O, SELinux, random UIDs, seccomp, dropped capabilities |
| Network and data | Who can talk to it and read its data? | NetworkPolicy on OVN-Kubernetes, TLS routes, optional etcd encryption |

---

## 3. Authentication: Who Are You?

OpenShift has its own OAuth server inside the cluster. Humans log in through an identity provider configured on the cluster wide `OAuth` resource, and get a token. Pods and pipelines use service account tokens instead.

```bash
oc whoami
oc whoami --show-server
oc get oauth cluster -o jsonpath='{range .spec.identityProviders[*]}{.name}{"\t"}{.type}{"\n"}{end}'
```

*Who am I, which cluster, and which identity providers are configured. The last command needs cluster admin rights.*

On Sara's cluster, a ROSA cluster in the Mumbai region, the output looked like this; your names will differ.

```plaintext
sara.k
https://api.claims-prod.x7k2.p1.openshiftapps.com:443
corp-sso	OpenID
```

> **Note**
> 
> The temporary `kubeadmin` user that a self managed install creates should be removed once a real identity provider and a cluster admin user are in place. Auditors check for it.

---

## 4. Authorization: What May You Do?

Once OpenShift knows who you are, RBAC decides what you can do. It works the same as in Kubernetes, and OpenShift ships useful default cluster roles: `admin`, `edit` and `view` for a project, and `cluster-admin` for everything.

```bash
oc adm policy add-role-to-user edit anil.m -n claims
oc auth can-i create deployments -n claims --as=anil.m
oc auth can-i get secrets -n billing --as=anil.m
```

*Give a developer edit rights in one project, then check what that allows. `--as` needs impersonation rights, which cluster admins have.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "anil.m"
yes
no
```

RBAC also controls the next layer. Using an SCC is itself a permission: the `use` verb on the `securitycontextconstraints` resource. That is how OpenShift ties who you are to what your pods may do.

---

## 5. Admission: Security Context Constraints

When a pod is created, the SCC admission plugin checks its security settings against every SCC the pod's service account (or the creating user) is allowed to use.

![SCC admission flow from top to bottom. A pod is created by a service account, shown in black. OpenShift collects the usable SCCs from RBAC use permission. It orders them by priority, then most restrictive first. A yellow decision asks: does the pod spec fit an SCC in order? On the first match the pod is admitted, defaults are applied and the SCC name is annotated on the pod. If none fit, the pod is rejected with unable to validate against any SCC, shown in grey.](../images/openshift-openshift-security-model/1796025201623-228096235.png)

*The first SCC that fits wins, and its defaults are filled into the pod.*

```bash
oc get scc restricted-v2 nonroot-v2 anyuid privileged
```

On an OpenShift 4.18 cluster the output looks like this; the full list has more SCCs.

```plaintext
NAME            PRIV    CAPS                   SELINUX     RUNASUSER          FSGROUP     SUPGROUP   PRIORITY     READONLYROOTFS   VOLUMES
restricted-v2   false   ["NET_BIND_SERVICE"]   MustRunAs   MustRunAsRange     MustRunAs   RunAsAny   <no value>   false            ["configMap","csi","downwardAPI","emptyDir","ephemeral","persistentVolumeClaim","projected","secret"]
nonroot-v2      false   ["NET_BIND_SERVICE"]   MustRunAs   MustRunAsNonRoot   RunAsAny    RunAsAny   <no value>   false            ["configMap","csi","downwardAPI","emptyDir","ephemeral","persistentVolumeClaim","projected","secret"]
anyuid          false   <no value>             MustRunAs   RunAsAny           RunAsAny    RunAsAny   10           false            ["configMap","csi","downwardAPI","emptyDir","ephemeral","persistentVolumeClaim","projected","secret"]
privileged      true    ["*"]                  RunAsAny    RunAsAny           RunAsAny    RunAsAny   <no value>   false            ["*"]
```

OpenShift also runs upstream Pod Security Admission. A label synchronizer sets each namespace's pod security labels to match the SCCs its service accounts can use, so the two systems agree. The next lesson goes deep on SCCs; for now, remember the order: the pod must pass RBAC, then an SCC, before it ever reaches a node.

---

## 6. Runtime Isolation: UID Ranges and SELinux

Each project gets its own UID range and SELinux label, written as annotations when the namespace is created.

```bash
oc get namespace claims -o yaml | grep sa.scc
oc rsh -n claims deploy/claims-web id
oc get pod -n claims -l app=claims-web -o jsonpath='{.items[0].metadata.annotations.openshift\.io/scc}{"\n"}'
```

```plaintext
    openshift.io/sa.scc.mcs: s0:c27,c19
    openshift.io/sa.scc.supplemental-groups: 1000730000/10000
    openshift.io/sa.scc.uid-range: 1000730000/10000
uid=1000730000(1000730000) gid=0(root) groups=0(root),1000730000
restricted-v2
```

The container runs as UID 1000730000, the first in the project's range, with group 0. The group detail matters: OpenShift friendly images make their writable folders owned by group 0 and group writable, so any random UID can write there.

> 💡 **Why random UIDs help**
> 
> If an attacker escapes a container in project A, they land as UID 1000730000 with SELinux label s0:c27,c19. Files belonging to project B carry a different label and UID range, so even a container breakout does not let them read B's data. Root inside a container never becomes root on the node.

---

## 7. Sara's Migration, Fixed Properly

Sara sorted the 11 failing services into three groups and fixed each at the right layer.

1. **Seven web apps bound to port 80:** switched them to listen on 8080 and pointed the Service `targetPort` at 8080. Routes still serve users on 443.
2. **Three workers wrote to root owned folders:** changed their images so writable folders belong to group 0, as in the Dockerfile below.
3. **One legacy billing service** checked that its UID was not 0 and refused random UIDs it did not recognise. Sara gave only its own service account the `nonroot-v2` SCC, never `anyuid`.
4. Added a restricted friendly security context to every Deployment, so the intent is visible in Git.
5. Ran `oc get pods -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc` to prove which SCC each pod used.

```dockerfile
FROM registry.access.redhat.com/ubi9/ubi-minimal:9.6
WORKDIR /app
COPY claims-worker /app/claims-worker
RUN chgrp -R 0 /app && chmod -R g=u /app
USER 1001
EXPOSE 8080
ENTRYPOINT ["/app/claims-worker"]
```

*An image that works under any random UID. Passes `hadolint` cleanly.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-web
  namespace: claims
spec:
  replicas: 2
  selector:
    matchLabels:
      app: claims-web
  template:
    metadata:
      labels:
        app: claims-web
    spec:
      containers:
        - name: web
          image: quay.io/example/claims-web:3.2.0
          ports:
            - containerPort: 8080
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*A Deployment that fits `restricted-v2` exactly, so nothing is left to defaults.*

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: legacy-billing
  namespace: claims
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: use-nonroot-v2
  namespace: claims
rules:
  - apiGroups: ["security.openshift.io"]
    resources: ["securitycontextconstraints"]
    resourceNames: ["nonroot-v2"]
    verbs: ["use"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: legacy-billing-nonroot-v2
  namespace: claims
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: use-nonroot-v2
subjects:
  - kind: ServiceAccount
    name: legacy-billing
    namespace: claims
```

*A dedicated service account that may use `nonroot-v2`, and nothing more. The Deployment sets `serviceAccountName: legacy-billing`.*

---

## 8. Common Myths

**✅ Pros**

- Reality: most failures are images that assume root, and fixing the image is a one time job.
- Reality: anyuid lets a pod run as root inside the container, which auditors flag.
- Reality: SCCs and RBAC work together; using an SCC is an RBAC permission.
- Reality: OpenShift is Kubernetes with stricter defaults, so the same YAML works once it is non root.

**❌ Cons**

- Myth: OpenShift is broken because normal images crash on it.
- Myth: granting anyuid is a harmless quick fix.
- Myth: SCCs replace RBAC in OpenShift.
- Myth: apps need to be rewritten to run on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding anyuid to the default service account | Every pod in the project can run as root | Fix the image or grant a narrow SCC to one dedicated service account |
| Listening on port 80 in the container | Bind fails without root or the capability | Listen on 8080 and map it in the Service |
| Hardcoding runAsUser: 1000 in YAML | Rejected, 1000 is outside the project UID range | Leave runAsUser out and let the SCC pick it |
| Keeping kubeadmin after setup | A shared all powerful login stays active | Add an identity provider and a cluster admin, then remove kubeadmin |
| Giving everyone cluster-admin | One leaked token controls the cluster | Use admin, edit or view per project |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is OpenShift security different from Kubernetes? | Secure defaults: restricted-v2, random UIDs, SELinux labels, built in OAuth |
| What is an SCC? | A cluster object that controls pod security settings, checked at admission, granted through RBAC use |
| Why does my container fail with permission denied on OpenShift? | It runs as a random non root UID; fix group 0 ownership or the port |
| How do you give one app more privilege safely? | A dedicated service account bound to the narrowest SCC that works |
| What does SELinux add? | Per project MCS labels so a breakout cannot read other projects' files |

#### A weak answer and a strong one

> OpenShift is more secure because it has SCCs. If a pod fails, you add anyuid.

> OpenShift layers authentication through its OAuth server, RBAC, Security Context Constraints at admission and runtime isolation with random UIDs, SELinux and seccomp on RHCOS. By default pods run under restricted-v2 as a non root UID from the project's range. When we migrated 40 services, 11 failed, and we fixed images and ports instead of granting anyuid. Only one legacy app got nonroot-v2 on its own service account.

The strong answer walks the layers in order and shows the candidate kept the defaults instead of weakening them.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local (CRC) on your laptop.

- **Deploy a root image:** run `oc new-app --image=docker.io/library/nginx:1.27` and watch it fail. Read the logs.
- **Deploy a friendly one:** run `oc new-app --image=docker.io/nginxinc/nginx-unprivileged:1.27`, which listens on 8080 as non root.
- **Inspect it:** run `id` inside the pod with `oc rsh` and read the `openshift.io/scc` annotation.
- **Check your rights:** try `oc auth can-i create pods` and `oc auth can-i get nodes` and explain each answer.

---

## 12. Key Takeaways

Three weeks later the hospital chain's auditors asked Sara which pods could run as root. The answer was one command and one line: none. The contract was signed, and not a single service account had `anyuid`.

- OpenShift security is layered: authentication, RBAC, SCC admission, then runtime isolation.
- By default pods run under restricted-v2 as a random non root UID with capabilities dropped and SELinux labels.
- Using an SCC is an RBAC permission, so grant it to one dedicated service account, never to everyone.
- Fix images to run as any UID with group 0 ownership instead of weakening the cluster.
- Each project gets its own UID range and SELinux label, which limits a container breakout.
- Next up is **Security Context Constraints**, which goes deep into each SCC field, how OpenShift picks one and how to write your own safely.
