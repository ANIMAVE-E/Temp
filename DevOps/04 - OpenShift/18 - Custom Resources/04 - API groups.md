# API groups

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-groups

Atharv was the only DevOps engineer at an edtech company in Indore. The company ran 35 microservices on an OpenShift 4.18 cluster, and Atharv was moving their deploy step to a pipeline that ran as a service account called `deployer` in a `ci` namespace. The rule from the security team was clear: the pipeline gets only the permissions it needs, in the `shop` namespace, nothing more.

Atharv wrote a Role listing services, configmaps, deployments and routes, applied it and started the pipelines. Every single one failed with *Forbidden*. Over two days 120 runs failed, and releases piled up. Finally a senior engineer gave the service account `cluster-admin` "just for now" and everything went green. Three weeks later an internal audit found a CI account that could delete the whole cluster. The Role had one small mistake, and it was about API groups.

![Map of this topic. A black header node labelled API groups points to six parts in two rows. Top row: what a group is, a family of kinds, in yellow; core versus named groups, /api/v1 and /apis; and OpenShift's groups such as route, config and operator. Bottom row: groups in RBAC, the apiGroups field, in yellow; same name twice, the resource.group form; and interview questions, what they ask, in grey.](../images/openshift-api-groups/1796024262878-119229621.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Group Is

> 💡 **In one line**
> 
> An API group is a named family of related resource kinds, such as apps for Deployments or route.openshift.io for Routes, that is versioned and served together under its own URL path, and every apiVersion and every RBAC rule names one.

The Kubernetes API has hundreds of kinds. Putting them all in one flat list would make versioning impossible: changing Deployment would force a new version of Pod too. So kinds are split into **groups**. Each group can add new versions, like `v1beta1` to `v1`, without touching the others.

You meet the group every time you write YAML. In `apiVersion: apps/v1`, the part before the slash is the group, `apps`, and the part after is the version. The next topic covers versions in depth; this one is about the group half.

> Kind tells you what an object is. Group tells you which part of the API owns it.

---

## 2. The Core Group and Named Groups

![Layout of the API. A black node, the API server at api.cluster port 6443, has two yellow children. The first is /api/v1, the core group whose name is the empty string. The second is /apis, the named groups. Under /apis is a dashed box with three nodes: Kubernetes groups such as apps, batch and networking.k8s.io; OpenShift groups such as route, config and operator; and, in grey, your own groups such as platform.example.com.](../images/openshift-api-groups/1796024263621-765901081.png)

*One legacy path for the core group, and one path per named group under /apis.*

- **Core group:** the oldest kinds, such as Pod, Service, ConfigMap, Secret, Namespace and PersistentVolumeClaim. Its name is the empty string, its path is `/api/v1` and its apiVersion is just `v1`.
- **Named groups:** everything else, served at `/apis/GROUP/VERSION`. Examples are `apps`, `batch`, `networking.k8s.io` and `rbac.authorization.k8s.io`.
- **OpenShift groups:** end in `openshift.io`, such as `route.openshift.io` and `config.openshift.io`. OLM and monitoring use `operators.coreos.com` and `monitoring.coreos.com`.
- **Your groups:** a subdomain you own, like `platform.example.com`. Groups ending in `k8s.io` or `kubernetes.io` are reserved for the Kubernetes project.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: web
  namespace: shop
spec:
  to:
    kind: Service
    name: web
  port:
    targetPort: 8080
  tls:
    termination: edge
```

*A Route belongs to route.openshift.io, so its apiVersion is route.openshift.io/v1, not route/v1 or v1.*

Get the group wrong and the API server cannot even find the kind. Applying a Route with `apiVersion: route/v1` fails like this:

```plaintext
error: resource mapping not found for name: "web" namespace: "shop" from "route.yaml": no matches for kind "Route" in version "route/v1"
ensure CRDs are installed first
```

---

## 3. Exploring Groups on Your Cluster

Two commands answer almost every group question. The outputs below are from an OpenShift 4.18 cluster; yours will list more or fewer groups depending on installed operators.

```bash
oc api-versions | grep -E '^(v1|apps|batch|route|config\.openshift)'
oc api-resources --api-group=route.openshift.io
oc api-resources --api-group='' | head -5
```

*api-versions lists every group and version. api-resources lists kinds, optionally for one group; the empty string selects the core group.*

```plaintext
apps.openshift.io/v1
apps/v1
batch/v1
config.openshift.io/v1
route.openshift.io/v1
v1
NAME     SHORTNAMES   APIVERSION              NAMESPACED   KIND
routes                route.openshift.io/v1   true         Route
NAME                     SHORTNAMES   APIVERSION   NAMESPACED   KIND
bindings                              v1           true         Binding
componentstatuses        cs           v1           false        ComponentStatus
configmaps               cm           v1           true         ConfigMap
endpoints                ep           v1           true         Endpoints
```

Notice `apps.openshift.io/v1` next to `apps/v1`. They are different groups. The first holds the older OpenShift DeploymentConfig, deprecated since OpenShift 4.14, and the second holds the standard Deployment you should use for new work.

---

## 4. OpenShift's Own Groups

| API group | Example kinds | What you use it for |
|---|---|---|
| route.openshift.io | Route | Exposing apps through the OpenShift router |
| project.openshift.io | Project, ProjectRequest | Self service namespaces with access rules |
| build.openshift.io, image.openshift.io | BuildConfig, Build, ImageStream | Source to image builds and image tracking |
| security.openshift.io | SecurityContextConstraints | What pods are allowed to do |
| config.openshift.io | ClusterVersion, Ingress, OAuth | Cluster wide settings |
| operator.openshift.io | IngressController, Console | Settings for core operators |
| machine.openshift.io | Machine, MachineSet | Worker machines on cloud and bare metal |
| operators.coreos.com | Subscription, ClusterServiceVersion | Installing operators through OLM |

The naming tells you who owns a kind. Anything under `config.openshift.io` is a cluster setting, anything under `operator.openshift.io` configures an operator, and `coreos.com` groups come from projects Red Hat took over from CoreOS.

---

## 5. Same Name, Different Groups

Because groups are separate, two kinds can share a name. OpenShift has a famous pair: `ingresses` in `networking.k8s.io` for app traffic, and `ingresses` in `config.openshift.io` for the cluster's ingress settings.

```bash
oc api-resources | grep -w ingresses
oc get ingresses.config.openshift.io cluster -o jsonpath='{.spec.domain}{"\n"}'
```

*Use the full resource.group form to pick the exact one you mean.*

```plaintext
ingresses                ing          networking.k8s.io/v1                   true         Ingress
ingresses                             config.openshift.io/v1                 false        Ingress
apps.prod.example.com
```

A plain `oc get ingress` picks one of them by priority, which is the Kubernetes Ingress. In scripts, runbooks and RBAC, always write the fully qualified `resource.group` form. The same rule applies to `networks.config.openshift.io` versus `networks.operator.openshift.io`, and `builds.config.openshift.io` versus `builds.build.openshift.io`.

> **Note**
> 
> oc treats deployments, deployments.apps and deployment.apps as the same thing. When a name is ambiguous or you are writing automation, the dotted form removes all guessing.

---

## 6. API Groups in RBAC

This is where groups matter most in daily work. An RBAC rule matches on three things together: the verb, the API group and the resource.

![Authorization flow for one request, top to bottom. A black node: the pipeline calls the API to get route web. The API server builds the request attributes: verb, group and resource. Then, in yellow, it tries to match Role rules on apiGroups and resources. A yellow decision asks whether a rule matches. If yes, the request is allowed and continues, shown in black. If no, the result is 403 Forbidden, and the message names the group, shown in grey.](../images/openshift-api-groups/1796024264339-43086387.png)

*A rule must match the group as well as the resource. The right resource in the wrong group grants nothing.*

Atharv's original Role put everything under the core group:

```yaml
rules:
  - apiGroups: [""]
    resources: ["services", "configmaps", "deployments", "routes"]
    verbs: ["get", "list", "create", "update", "patch"]
```

*Deployments are not in the core group and Routes are not either, so these two entries match nothing.*

The API server does not warn about this. Kubernetes allows rules for resources that do not exist, because a CRD might add them later. The mistake only shows up as a 403 when the pipeline runs:

```plaintext
Error from server (Forbidden): deployments.apps "catalog" is forbidden: User "system:serviceaccount:ci:deployer" cannot get resource "deployments" in API group "apps" in the namespace "shop"
```

The error tells you exactly what is missing: resource `deployments` in API group `apps`. Here is the corrected Role and its binding, one rule per group.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: shop
rules:
  - apiGroups: [""]
    resources: ["services", "configmaps"]
    verbs: ["get", "list", "create", "update", "patch"]
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "create", "update", "patch"]
  - apiGroups: ["route.openshift.io"]
    resources: ["routes"]
    verbs: ["get", "list", "create", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer
  namespace: shop
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: deployer
subjects:
  - kind: ServiceAccount
    name: deployer
    namespace: ci
```

*Core kinds use the empty group, Deployments use apps and Routes use route.openshift.io.*

---

## 7. Atharv's Pipeline, Fixed Properly

With the group rule understood, the real fix took about 20 minutes.

1. **Read the 403 closely:** note the resource and the API group named in the message.
2. **Look up the group:** `oc api-resources | grep -w routes` confirms route.openshift.io.
3. **Rewrite the Role:** one rule each for the core group, apps and route.openshift.io, with only the verbs the pipeline uses.
4. **Test before running pipelines:** check access with `oc auth can-i` as the service account.
5. **Remove the shortcut:** delete the ClusterRoleBinding that gave cluster-admin to the CI account.
6. **Run one pipeline, then all:** deploy one service, then roll out to the other 34.

```bash
oc apply -f deployer-role.yaml
oc auth can-i --list --as=system:serviceaccount:ci:deployer -n shop | grep -E 'deployments|routes|services|configmaps'
oc delete clusterrolebinding ci-deployer-admin
```

*Check the effective permissions, then remove the over broad grant.*

```plaintext
role.rbac.authorization.k8s.io/deployer created
rolebinding.rbac.authorization.k8s.io/deployer created
configmaps                                []                  []               [get list create update patch]
services                                  []                  []               [get list create update patch]
deployments.apps                          []                  []               [get list watch create update patch]
routes.route.openshift.io                 []                  []               [get list create update patch]
clusterrolebinding.rbac.authorization.k8s.io "ci-deployer-admin" deleted
```

> 💡 **What changed**
> 
> The resource names in the Role were right from day one. What was missing was the group each one lives in. Once every rule named the correct apiGroup, the pipeline needed no more than four small rules, and cluster-admin could go.

All 35 services deployed that afternoon, and the audit finding was closed with a link to the new Role in Git.

---

## 8. Common Myths

**✅ Pros**

- Reality: the core group has an empty name, written as "" in RBAC and just v1 in apiVersion.
- Reality: groups with the same kind name are completely separate APIs.
- Reality: RBAC never checks that a group or resource exists, so typos fail silently.
- Reality: the group comes from whoever defines the kind, including your own CRDs.

**❌ Cons**

- Myth: the core group is called core or v1 in RBAC rules.
- Myth: ingresses means the same thing in every group.
- Myth: if a Role applied without errors, its rules must be correct.
- Myth: only Kubernetes itself can create API groups.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting deployments under apiGroups [""] | 403 on every deploy | Use apiGroups ["apps"] for Deployments |
| Writing apiVersion: route/v1 | no matches for kind Route | Use route.openshift.io/v1 |
| Using a wildcard "*" group to make errors go away | The account gets far more than it needs | Name each group the job really uses |
| Using oc get ingress in a cluster script | Reads app Ingresses, not cluster settings | Use ingresses.config.openshift.io |
| Naming your CRD group example.k8s.io | Reserved suffix, rejected without special approval | Use a subdomain your company owns |

---

## 10. Interview Questions on This Topic

RBAC questions in OpenShift interviews almost always lead here.

| Question | What a strong answer includes |
|---|---|
| What is an API group? | A family of kinds versioned together, served at /apis/group/version |
| What is the core group? | Empty name, /api/v1, apiVersion v1, written as "" in RBAC |
| Which group does Route belong to? | route.openshift.io, so apiVersion route.openshift.io/v1 |
| Why do I get forbidden with a Role that lists the resource? | The rule names the wrong apiGroup; read the group in the 403 message |
| How do you list kinds in one group? | oc api-resources --api-group, and oc api-versions for all groups |

#### A weak answer and a strong one

> API groups organise the resources in Kubernetes. For example apps/v1 is a group.

> An API group is a family of kinds that are versioned together. The core group has an empty name and lives at /api/v1, and named groups live at /apis/group/version, so in apps/v1 the group is apps. In OpenShift, Routes are in route.openshift.io and cluster settings are in config.openshift.io. Groups matter most in RBAC: I once fixed a pipeline whose Role listed deployments under the core group, and the 403 told me the group was apps.

The strong answer explains the structure, separates group from version, names OpenShift groups correctly and ties it to a real RBAC fix.

---

## 11. Try This Today

The Red Hat Developer Sandbox gives you a free OpenShift project, which is enough for everything here except cluster scoped settings. OpenShift Local works too.

- **Map the groups:** run `oc api-versions` and sort the output into core, Kubernetes, OpenShift and operator groups.
- **Find a kind:** run `oc api-resources | grep -w routes` and `oc explain route --api-version=route.openshift.io/v1`.
- **Break a Role on purpose:** create a Role with deployments under `apiGroups: [""]`, bind it to a service account and run `oc auth can-i get deployments.apps --as=system:serviceaccount:YOUR_PROJECT:NAME`.
- **Fix it:** move deployments to `apps` and run the same check until it prints yes.

---

## 12. Key Takeaways

- An API group is a family of kinds versioned together; apiVersion is group slash version.
- The core group has an empty name, path /api/v1 and apiVersion v1; all others live under /apis.
- OpenShift kinds live in groups like route.openshift.io, config.openshift.io and operator.openshift.io.
- Use the resource.group form when names clash, such as ingresses.config.openshift.io.
- RBAC rules must name the right apiGroup; the 403 message tells you which one is missing.
- Next up is **API versions**, which explains v1alpha1, v1beta1 and v1, how a group serves several versions at once and how to move off deprecated ones.
