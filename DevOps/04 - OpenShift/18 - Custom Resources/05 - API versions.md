# API versions

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-versions

Kiara was a platform engineer at a logistics company in Hyderabad. The team ran an OpenShift 4.20 cluster where 23 product teams asked for Redis caches through a custom resource called `CacheCluster`. It had lived as `platform.example.in/v1alpha1` for a year, and about 140 of these objects existed across namespaces. The schema was stable, so Kiara decided it was time for a proper `v1`.

On a Tuesday afternoon the new CRD went out through Argo CD. It added `v1` and, to keep things tidy, set `v1alpha1` to `served: false`. Within ten minutes 31 Argo CD applications turned red with *no matches for kind CacheCluster in version platform.example.in/v1alpha1*. Deploys were blocked for two and a half hours during the evening dispatch peak. When Kiara tried to delete `v1alpha1` from the CRD completely, the API server refused that too. Nothing was lost, but nobody understood why a version bump had hurt so much.

![Map of this topic. A black header node, API versions, points to six parts. What a version means, a contract for clients. Served versus storage, many in and one on disk. Alpha, beta and GA, the promise behind the names. Deprecation and migration, Kiara's CacheCluster rollout. Reading versions with oc api-versions and oc explain. And interview questions, what they really ask.](../images/openshift-api-versions/1796023683993-981439114.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Version Actually Is

> 💡 **In one line**
> 
> An API version, like `v1alpha1` or `v1`, is a named contract for how clients read and write a resource inside an API group, and one CRD can offer several versions at once while the cluster stores every object in exactly one of them.

Every object you apply starts with `apiVersion`. For a custom resource it has two parts: the API group you met in the last topic and the version, joined by a slash, as in `platform.example.in/v1`. The group says who owns the API. The version says which shape of the API the client is speaking.

Versions exist so that an API can change without breaking the people already using it. A field can be renamed, a default can be added, validation can get stricter, and old clients keep working against the old version while new clients move to the new one. The catch is that the cluster must keep both working at the same time, and that is where Kiara's afternoon went wrong.

> A version is a promise to your users. Removing it is breaking that promise, so it needs a plan.

---

## 2. Reading Versions on a Live Cluster

Before changing anything, look at what the cluster already offers. The outputs below are from an OpenShift 4.20 cluster with Kiara's CRD after the fix; your list will be longer.

```bash
oc api-versions | grep platform.example.in
oc api-resources --api-group=platform.example.in
```

*`oc api-versions` lists every served group and version. `oc api-resources` shows the preferred version for each resource.*

```plaintext
platform.example.in/v1
platform.example.in/v1alpha1
NAME            SHORTNAMES   APIVERSION               NAMESPACED   KIND
cacheclusters   cc           platform.example.in/v1   true         CacheCluster
```

Both versions are served, but `oc api-resources` shows only `v1`. That is the **preferred version**, the one `oc get cacheclusters` uses when you do not name a version. To read through a specific version, spell it out.

```bash
oc get cacheclusters.v1alpha1.platform.example.in -n orders
oc explain cachecluster.spec --api-version=platform.example.in/v1
```

*The full form resource.version.group pins the version. `oc explain` shows the schema of one version.*

```bash
oc get crd cacheclusters.platform.example.in -o jsonpath='{range .spec.versions[*]}{.name}{" served="}{.served}{" storage="}{.storage}{"\n"}{end}'
```

*A quick view of every version in the CRD and its two flags.*

```plaintext
v1alpha1 served=true storage=false
v1 served=true storage=true
```

---

## 3. Alpha, Beta and GA: The Promise Behind Each Name

Kubernetes version names follow a pattern, and OpenShift uses the same rules for its own APIs and for the CRDs you write. The name tells users how much they can trust the API.

| Version name | What it promises | Kubernetes built in APIs | Good use for your CRD |
|---|---|---|---|
| v1alpha1, v1alpha2 | Nothing stable; may change or vanish | Usually behind a feature gate, off by default | Early internal experiments |
| v1beta1, v2beta1 | Shape mostly settled, may still change | Must stay at least 9 months or 3 releases after deprecation | Real users, but you still expect changes |
| v1, v2 | Stable; no breaking change inside it | Not removed within a major version | Production contracts many teams depend on |

When several versions are served, the cluster sorts them to pick the preferred one: GA before beta, beta before alpha, and a higher number before a lower one. So `v1` beats `v1beta2`, which beats `v1alpha1`. Names that do not follow the pattern, such as `version1`, sort after all of these.

> **Note**
> 
> OpenShift also protects you during cluster upgrades. When a minor upgrade removes built in APIs, the cluster flags it and an administrator must acknowledge it in the `admin-acks` ConfigMap in `openshift-config` before the upgrade can continue.

---

## 4. Served Versions and the Storage Version

Each entry in `spec.versions` has two flags, and they mean very different things.

- **served:** the API server accepts requests at this version. Many versions can be served together.
- **storage:** objects are written to etcd in this version. Exactly one version must have `storage: true`.
- **deprecated and deprecationWarning:** the version still works, but every request gets a warning that clients print.

Here is the CRD Kiara should have shipped first. Both versions are served, `v1` is the storage version, and `v1alpha1` is marked deprecated with a clear message.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: cacheclusters.platform.example.in
spec:
  group: platform.example.in
  scope: Namespaced
  names:
    kind: CacheCluster
    plural: cacheclusters
    singular: cachecluster
    shortNames:
      - cc
  conversion:
    strategy: None
  versions:
    - name: v1alpha1
      served: true
      storage: false
      deprecated: true
      deprecationWarning: "platform.example.in/v1alpha1 CacheCluster is deprecated; use platform.example.in/v1"
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              properties:
                engine:
                  type: string
                memoryGi:
                  type: integer
                replicas:
                  type: integer
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required:
                - engine
                - memoryGi
              properties:
                engine:
                  type: string
                  enum:
                    - redis
                    - valkey
                memoryGi:
                  type: integer
                  minimum: 1
                  maximum: 64
                replicas:
                  type: integer
                  default: 2
      subresources:
        status: {}
      additionalPrinterColumns:
        - name: Engine
          type: string
          jsonPath: .spec.engine
        - name: Memory
          type: integer
          jsonPath: .spec.memoryGi
```

*Two served versions, one storage version, and conversion strategy None because the shape did not change.*

![Diagram of one CRD with two versions. At the top, an old pipeline applies v1alpha1 and a new pipeline applies v1. Both arrows reach the API server, highlighted in yellow, which serves both versions. The API server passes the object to conversion, which uses the None strategy or a webhook. At the bottom, in black, etcd stores the object once, as v1.](../images/openshift-api-versions/1796023684720-774441938.png)

*Clients can speak either version. The cluster converts and stores every object in one version.*

---

## 5. Conversion Between Versions

When a client sends `v1alpha1` and storage is `v1`, the API server must convert. A CRD offers two strategies.

| Strategy | What happens | When it works | Cost |
|---|---|---|---|
| None | Only the apiVersion string changes; fields pass through | Both versions have the same shape | Nothing extra to run |
| Webhook | The API server calls your HTTPS service to convert | Fields were renamed, split or restructured | A highly available service to build and run |

Kiara's `v1` kept the same fields, so `None` is correct. If the team had renamed `memoryGi` to `memory` with a string like `8Gi`, `None` would silently drop data, because the API server prunes fields that the target schema does not know. That case needs a conversion webhook, which a later topic in this module covers.

> 💡 **Why storage matters**
> 
> Clients choose a version per request, but etcd holds bytes in whatever version was the storage version when each object was last written. Changing `storage: true` does not rewrite old objects. They stay in the old version until something updates them.

---

## 6. Deprecating a Version Without Breaking Teams

With the deprecated flag set, every apply at the old version still succeeds but prints a warning. Teams see it in pipelines and terminals without anything failing.

```bash
oc apply -f orders-cache.yaml
```

*orders-cache.yaml still says apiVersion platform.example.in/v1alpha1.*

```plaintext
Warning: platform.example.in/v1alpha1 CacheCluster is deprecated; use platform.example.in/v1
cachecluster.platform.example.in/orders-cache configured
```

Next, measure who still uses the old version. OpenShift keeps an `APIRequestCount` object for API resources, named resource.version.group, counting requests per hour and per user.

```bash
oc get apirequestcounts cacheclusters.v1alpha1.platform.example.in
oc get apirequestcounts cacheclusters.v1alpha1.platform.example.in -o jsonpath='{range .status.last24h..byUser[*]}{.username}{" "}{.userAgent}{"\n"}{end}' | sort -u
```

*The first command shows totals. The second lists which service accounts and tools sent those requests.*

```plaintext
NAME                                         REMOVEDINRELEASE   REQUESTSINCURRENTHOUR   REQUESTSINLAST24H
cacheclusters.v1alpha1.platform.example.in                      14                      388
system:serviceaccount:openshift-gitops:openshift-gitops-argocd-application-controller argocd-application-controller/v0.0.0
system:serviceaccount:billing:deployer oc/4.20.0
```

Now Kiara has names. The platform team can message the billing team and the Argo CD owners directly instead of guessing. When the 24 hour count stays at zero for a few weeks, the old version can stop being served.

---

## 7. Kiara's Rollout, Replayed Properly

The fix was not to remove `v1alpha1` faster. It was to remove it in the right order. This is the plan the team followed over the next six weeks.

![Six step migration in two rows. Top row: add v1 as served and storage. Deprecate v1alpha1, still served but warning, highlighted in yellow. Watch usage with APIRequestCount. Bottom row: rewrite objects with oc replace as v1. Trim storedVersions so only v1 is left, highlighted in yellow. Finally, in black, stop serving and then remove v1alpha1.](../images/openshift-api-versions/1796023685509-254253803.png)

*Retire an old version in this order and no client or stored object is left behind.*

1. **Serve both:** roll back to `v1alpha1` served, add `v1` as served and storage, mark `v1alpha1` deprecated. Argo CD turns green in minutes.
2. **Tell the teams:** the warning appears in every pipeline log, and a pull request bot updates the 23 repos to `v1`.
3. **Watch the numbers:** `REQUESTSINLAST24H` for `v1alpha1` falls from 388 to 0 over three weeks.
4. **Rewrite stored objects:** read every CacheCluster as `v1` and replace it, so etcd holds only `v1` bytes.
5. **Trim storedVersions:** patch the CRD status so it lists only `v1`.
6. **Stop serving, then remove:** set `v1alpha1` to `served: false` for one release, then delete it from the CRD.

Steps 4 and 5 are this small script, run by a cluster admin. On Kiara's cluster it replaced 140 objects in under a minute.

```bash
#!/usr/bin/env bash
set -euo pipefail
crd=cacheclusters.platform.example.in
oc get cacheclusters.v1.platform.example.in -A -o json | oc replace -f -
oc patch crd "$crd" --subresource=status --type=merge -p '{"status":{"storedVersions":["v1"]}}'
oc get crd "$crd" -o jsonpath='{.status.storedVersions}{"\n"}'
```

*Rewrite every object in the storage version, then tell the CRD that no old bytes remain.*

```plaintext
cachecluster.platform.example.in/orders-cache replaced
cachecluster.platform.example.in/billing-cache replaced
...
customresourcedefinition.apiextensions.k8s.io/cacheclusters.platform.example.in patched
["v1"]
```

This is also why the API server refused Kiara's first attempt. `status.storedVersions` still listed `v1alpha1`, so deleting that version would have left objects in etcd that nobody could decode. The error said it plainly.

```plaintext
The CustomResourceDefinition "cacheclusters.platform.example.in" is invalid: status.storedVersions[0]: Invalid value: "v1alpha1": must appear in spec.versions
```

---

## 8. Common Myths

**✅ Pros**

- Reality: changing the storage flag only affects new writes; old objects need a rewrite.
- Reality: served: false breaks every client still on that version immediately.
- Reality: conversion None is safe only when both versions have the same fields.
- Reality: v1 is a promise to users, so its shape should not break later.

**❌ Cons**

- Myth: switching storage to v1 converts every object in etcd at once.
- Myth: setting served: false is a gentle first step before removal.
- Myth: conversion None works for any schema change.
- Myth: v1 is just a bigger number with no special meaning.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Stopping service of the old version in the same release | Every pipeline still on it fails with no matches for kind | Serve both and deprecate first |
| Marking two versions as storage | The API server rejects the CRD | Exactly one version gets storage: true |
| Renaming fields with conversion None | Fields are pruned and data silently disappears | Use a conversion webhook for shape changes |
| Deleting a version still in storedVersions | The CRD update is refused | Rewrite objects, then trim storedVersions |
| Guessing who uses the old version | Someone you did not warn breaks | Check APIRequestCount by user |

---

## 10. Interview Questions on This Topic

Platform and OpenShift interviews ask about versions once you mention writing CRDs or operators.

| Question | What a strong answer includes |
|---|---|
| Served versus storage version? | Many served, exactly one storage; storage is what etcd holds |
| How do you retire an old CRD version? | Deprecate, measure usage, rewrite objects, trim storedVersions, stop serving, remove |
| When do you need a conversion webhook? | When fields are renamed or restructured between versions |
| What does v1beta1 promise compared to v1? | Beta may still change; v1 is stable for the major version |
| How do you find who calls an old API on OpenShift? | APIRequestCount objects with per user and user agent counts |

#### A weak answer and a strong one

> I add the new version to the CRD and remove the old one so everybody moves to the new API.

> I add v1 as served and storage, keep v1alpha1 served but deprecated with a warning, and track usage with APIRequestCount on OpenShift. Once usage is zero I rewrite stored objects as v1, patch status.storedVersions to only v1, stop serving the old version for a release and then delete it. If fields changed shape I use a conversion webhook instead of None.

The strong answer shows the order of steps, knows why storedVersions exists and names the tool that turns a guess into data.

---

## 11. Try This Today

Practise a full version migration in about 30 minutes on a free local cluster.

- **Get a cluster:** OpenShift Local with `crc start` (free with a Red Hat developer account) or a kind cluster with `kind create cluster`; on kind, use `kubectl` wherever this lesson says `oc`.
- **Start old:** apply the CRD with only `v1alpha1` as served and storage, then create three CacheCluster objects.
- **Add v1:** apply the two version CRD from section 4 and run `oc get crd cacheclusters.platform.example.in -o jsonpath='{.status.storedVersions}'`. You should see both versions.
- **Migrate:** run the script from section 7 and check that storedVersions shows only `v1`.
- **Break it on purpose:** set `v1alpha1` to `served: false` and apply an old manifest to see the exact error your users would see.

---

## 12. Key Takeaways

- An API version is a contract; one CRD can serve several versions at the same time.
- Many versions can be served, but exactly one is the storage version in etcd.
- Alpha, beta and GA names tell users how much the API may still change.
- Deprecate first, measure with APIRequestCount, rewrite objects, trim storedVersions, then stop serving.
- Conversion None only works when versions share the same fields; shape changes need a webhook.
- Next up is **Schema validation**, which shows how OpenAPI schemas and CEL rules stop bad custom resources before they ever reach etcd.
