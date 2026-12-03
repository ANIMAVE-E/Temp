# API Version

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-api-version

Saanvi was a DevOps engineer at a logistics company in Chennai. The company was moving its parcel tracking platform from an old on premises Kubernetes 1.21 cluster to a fresh Amazon EKS 1.34 cluster. The plan looked simple: point the existing GitLab pipeline at the new cluster and apply the same 64 manifests that had worked for three years. A new live tracking feature for about 2 lakh daily users was supposed to go out the same evening.

At 7:40 PM the pipeline went red. Eleven of the 64 manifests failed with errors like `no matches for kind "HorizontalPodAutoscaler" in version "autoscaling/v2beta2"`. The Ingress, two CronJobs, a PodDisruptionBudget and several autoscalers were all written against API versions that no longer existed. Saanvi spent four hours editing YAML by hand, guessing at field names, and the release slipped to the next morning. Every one of those failures came from a single line at the top of each file: `apiVersion`.

![Map of this topic. In the centre is API Version. Around it are six parts: what it is, group plus version. Core and named groups, v1 versus apps/v1. Alpha, beta, stable and the removal clock. Your cluster's list, using api-versions and explain. Migrating old YAML, scan, rewrite and validate. And interview questions, what they really ask.](../images/kubernetes-api-version/1796029579100-6988866.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What apiVersion Actually Is

> 💡 **In one line**
> 
> apiVersion is the first field of every Kubernetes manifest; it names the API group and the version of that group's schema, so the API server knows which endpoint and which set of fields to use for your object.

The value has the shape `group/version`. For a Deployment it is `apps/v1`: the group is `apps` and the version is `v1`. A few of the oldest objects, like Pod, Service and ConfigMap, live in the **core group**, which has no name, so their apiVersion is just `v1`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
```

*apiVersion and kind together tell the API server exactly what this object is.*

The version is not your app's version and not the cluster's version. It is the version of the *API schema* for that kind of object. A cluster running Kubernetes 1.34 serves `apps/v1`, and so did a cluster running 1.16.

> apiVersion answers one question: which contract are you writing this object against?

---

## 2. Core Group and Named Groups

Kubernetes splits its objects into groups so each area can evolve on its own schedule. Here are the apiVersions a working engineer uses every week, all current as of late 2026.

| Kind | apiVersion | Group |
|---|---|---|
| Pod, Service, ConfigMap, Secret, Namespace | v1 | core (no name) |
| PersistentVolume, PersistentVolumeClaim, ServiceAccount | v1 | core (no name) |
| Deployment, StatefulSet, DaemonSet, ReplicaSet | apps/v1 | apps |
| Job, CronJob | batch/v1 | batch |
| HorizontalPodAutoscaler | autoscaling/v2 | autoscaling |
| Ingress, IngressClass, NetworkPolicy | networking.k8s.io/v1 | networking.k8s.io |
| PodDisruptionBudget | policy/v1 | policy |
| Role, ClusterRole, RoleBinding, ClusterRoleBinding | rbac.authorization.k8s.io/v1 | rbac.authorization.k8s.io |
| StorageClass | storage.k8s.io/v1 | storage.k8s.io |
| CustomResourceDefinition | apiextensions.k8s.io/v1 | apiextensions.k8s.io |

The group also decides the URL. Core objects live under `/api/v1`, while everything in a named group lives under `/apis/GROUP/VERSION`. You can see this yourself with verbose kubectl output.

```bash
kubectl get deployments -n tracking -v=6 2>&1 | grep GET
```

*Verbosity level 6 prints each HTTP request kubectl makes to the API server.*

```plaintext
I1130 19:42:08.114203   41872 round_trippers.go:632] "Response" verb="GET" url="https://4F1C2A9E7B.gr7.ap-south-1.eks.amazonaws.com/apis/apps/v1/namespaces/tracking/deployments?limit=500" status="200 OK" milliseconds=58
```

![Path of a manifest through the API server from top to bottom. Your manifest says apiVersion apps/v1. API server discovery checks whether group apps, version v1 is served, highlighted in yellow. The request goes to the REST endpoint /apis/apps/v1/namespaces/x/deployments. The API server validates the object and converts it to the storage version. Finally the object is stored once in etcd and can be read through any served version, shown in black.](../images/kubernetes-api-version/1796029579850-714747606.png)

*The apiVersion picks the endpoint and the schema. etcd keeps one stored copy.*

---

## 3. Alpha, Beta and Stable

Every API version carries a maturity level in its name. This decides how safe it is to build on.

| Level | Example | Enabled by default? | What you can expect |
|---|---|---|---|
| Alpha | v1alpha1 | No, needs a feature gate | May change or vanish in any release |
| Beta | v1beta1, v2beta2 | New beta APIs are off by default since 1.24 | Fields can still change; removed after deprecation |
| Stable (GA) | v1, v2 | Yes | Not removed within Kubernetes 1.x |

The **deprecation policy** is the clock that hurt Saanvi. When a beta version is deprecated, it keeps working for at least 9 months or 3 releases, whichever is longer, and then it is removed. Removed means the API server stops serving it, so manifests using it fail outright.

| Old apiVersion | Kind | Removed in | Use instead |
|---|---|---|---|
| extensions/v1beta1, apps/v1beta2 | Deployment, DaemonSet | 1.16 | apps/v1 |
| networking.k8s.io/v1beta1 | Ingress | 1.22 | networking.k8s.io/v1 |
| batch/v1beta1 | CronJob | 1.25 | batch/v1 |
| policy/v1beta1 | PodDisruptionBudget | 1.25 | policy/v1 |
| autoscaling/v2beta2 | HorizontalPodAutoscaler | 1.26 | autoscaling/v2 |
| flowcontrol.apiserver.k8s.io/v1beta3 | FlowSchema | 1.32 | flowcontrol.apiserver.k8s.io/v1 |

> **Note**
> 
> Before removal, the API server warns you. On Saanvi's old 1.21 cluster every apply of the Ingress printed: `Warning: networking.k8s.io/v1beta1 Ingress is deprecated in v1.19+, unavailable in v1.22+; use networking.k8s.io/v1 Ingress`. The pipeline logs had shown it for months. Nobody read them.

---

## 4. Asking Your Cluster What It Serves

Never guess. The cluster you are deploying to can tell you exactly which group versions it serves. The outputs below are from an EKS 1.34 cluster; your list will include extra groups from add ons.

```bash
kubectl api-versions | grep -E '^(v1|apps/|batch/|autoscaling/|networking\.k8s\.io/|policy/)'
```

*List served group versions, filtered to the groups most app manifests use.*

```plaintext
apps/v1
autoscaling/v1
autoscaling/v2
batch/v1
networking.k8s.io/v1
policy/v1
v1
```

Notice `autoscaling/v2beta2` is simply not there. To see which version is preferred for each kind, use `api-resources`:

```bash
kubectl api-resources --api-group=autoscaling
```

```plaintext
NAME                       SHORTNAMES   APIVERSION       NAMESPACED   KIND
horizontalpodautoscalers   hpa          autoscaling/v2   true         HorizontalPodAutoscaler
```

And `kubectl explain` tells you the group and version for a kind, then walks its fields so you can see the exact schema the cluster expects.

```bash
kubectl explain cronjob | head -3
kubectl explain hpa.spec.metrics.resource.target --api-version=autoscaling/v2 | head -4
```

```plaintext
GROUP:      batch
KIND:       CronJob
VERSION:    v1
GROUP:      autoscaling
KIND:       HorizontalPodAutoscaler
VERSION:    v2

```

One more trick. Because the API server stores an object once and converts on read, you can fetch the same autoscaler through an older served version, like `kubectl get horizontalpodautoscalers.v1.autoscaling`. The object is the same; only the shape of the response differs.

---

## 5. It Is Not Always Just the Version String

Changing `v1beta1` to `v1` is enough for some kinds, like CronJob and PodDisruptionBudget. For others the schema changed too. Ingress is the classic example. Here is the old manifest Saanvi inherited:

```yaml
apiVersion: networking.k8s.io/v1beta1
kind: Ingress
metadata:
  name: tracking
  namespace: tracking
  annotations:
    kubernetes.io/ingress.class: nginx
spec:
  rules:
    - host: track.example.in
      http:
        paths:
          - path: /
            backend:
              serviceName: tracking-api
              servicePort: 8080
```

*Removed in 1.22. A 1.34 cluster rejects this file.*

And the same Ingress written for `networking.k8s.io/v1`, targeting the AWS Load Balancer Controller on the new cluster:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: tracking
  namespace: tracking
spec:
  ingressClassName: alb
  rules:
    - host: track.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: tracking-api
                port:
                  number: 8080
```

*pathType is now required, the backend became a nested service block, and ingressClassName replaces the old annotation.*

The autoscaler moved from `autoscaling/v2beta2` to `autoscaling/v2` with the same field layout, so only the first line changed:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: tracking-api
  namespace: tracking
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: tracking-api
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*Note the second apiVersion inside scaleTargetRef. References to other objects carry their own apiVersion too.*

---

## 6. Finding Old apiVersions Before They Bite

Saanvi now runs a small script in the pipeline before every apply. It lists every apiVersion in the repo, flags deprecated or removed ones with Pluto, an open source tool from Fairwinds, and finishes with a server side dry run against the real cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail

dir="${1:-k8s}"

echo "== apiVersions in use =="
grep -rhoE '^apiVersion: *[^ ]+' "$dir" | sort | uniq -c | sort -rn

echo "== Deprecated or removed for 1.34 =="
pluto detect-files -d "$dir" --target-versions k8s=v1.34.0 || echo "pluto found APIs to fix"

echo "== Server side dry run =="
kubectl apply --dry-run=server -R -f "$dir"
```

*check-api.sh: Pluto exits non zero when it finds problems, so the script prints a message and carries on to the dry run.*

Against the old repo, the Pluto part printed a table roughly like this; exact columns depend on the Pluto version:

```plaintext
NAME            KIND                      VERSION                     REPLACEMENT            REMOVED   DEPRECATED
tracking        Ingress                   networking.k8s.io/v1beta1   networking.k8s.io/v1   true      true
tracking-api    HorizontalPodAutoscaler   autoscaling/v2beta2         autoscaling/v2         true      true
label-cleanup   CronJob                   batch/v1beta1               batch/v1               true      true
tracking-pdb    PodDisruptionBudget       policy/v1beta1              policy/v1              true      true
```

And this is the exact error kubectl gives when a removed version reaches the cluster:

```plaintext
error: resource mapping not found for name: "tracking-api" namespace: "tracking" from "k8s/hpa.yaml": no matches for kind "HorizontalPodAutoscaler" in version "autoscaling/v2beta2"
ensure CRDs are installed first
```

The last line confuses many beginners. kubectl suggests CRDs because the same error appears when a custom resource's definition is missing. For built in kinds, it almost always means the apiVersion is wrong or removed.

![Migration pipeline in two rows. First row from left to right: scan manifests with pluto or grep, list removed APIs for the target version, highlighted in yellow, and rewrite the apiVersion and any changed fields. Second row: validate with kubeconform and a server dry run, highlighted in yellow, apply through the pipeline, and finally upgrade safely with no surprises left, shown in black.](../images/kubernetes-api-version/1796029580711-385073761.png)

*Fix the manifests first, then move the cluster.*

---

## 7. Saanvi's Migration, Replayed Properly

A month later another team moved 38 manifests to the same EKS cluster. This time it took 40 minutes and nothing failed in production.

1. **Inventory:** the grep step showed 9 distinct apiVersions across 38 files.
2. **Flag:** Pluto with `--target-versions k8s=v1.34.0` listed 6 removed versions.
3. **Check the schema:** `kubectl explain` on the new cluster confirmed fields for each replacement.
4. **Rewrite:** simple kinds got a one line change; the two Ingresses were rewritten to the v1 shape.
5. **Validate:** `kubeconform -strict` in CI, then `kubectl apply --dry-run=server` against the real cluster.
6. **Ship:** the normal pipeline applied everything on the first attempt.

> 💡 **What changed**
> 
> Saanvi did not memorise every removal. The new habit was to ask the target cluster what it serves and let tools compare the manifests against it before any real apply. The first migration cost four hours and a delayed release; the second cost 40 minutes.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: apiVersion is the schema version of one API group, not the cluster version.
- Reality: stable v1 APIs stay for all of Kubernetes 1.x; betas get removed.
- Reality: some moves change fields too, as Ingress v1 shows.
- Reality: deprecation warnings appear on every apply, months before removal.

**❌ Cons**

- Myth: apiVersion should match the Kubernetes version, like 1.34.
- Myth: once a manifest works, it works forever.
- Myth: upgrading a manifest only means changing the first line.
- Myth: a removal always comes as a surprise.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying YAML from old blog posts | Removed betas like extensions/v1beta1 fail at apply | Check kubectl api-resources on your cluster |
| Writing apps/v1 for a Pod | Pod lives in the core group, so apply fails | Use v1 for Pod, Service, ConfigMap |
| Ignoring Warning lines in CI logs | The upgrade breaks the pipeline later | Fail CI on deprecated APIs with Pluto |
| Upgrading the cluster first | Live Helm releases still reference removed APIs | Fix manifests and charts before the upgrade |
| Trusting client side validation only | kubectl on a laptop does not know the server | Use kubectl apply --dry-run=server |

---

## 9. Interview Questions on This Topic

This shows up in Kubernetes interviews as a warm up, and again in any question about cluster upgrades.

| Question | What a strong answer includes |
|---|---|
| What does apiVersion mean? | group/version, core group is just v1, schema version not cluster version |
| Why is Pod v1 but Deployment apps/v1? | Core group versus named groups, different REST paths |
| What are alpha, beta and stable? | Defaults, stability promise, beta removal after deprecation |
| How do you prepare for a cluster upgrade? | Scan with Pluto or kubent, deprecated API metric, fix manifests first |
| no matches for kind in version: what next? | Check api-resources, removed version or missing CRD |

#### A weak answer and a strong one

> apiVersion is the version of Kubernetes the YAML is for.

> apiVersion is the API group and version of the schema, like apps/v1 for a Deployment or plain v1 for core objects like Pod. Beta versions are deprecated and then removed after at least three releases, so before every upgrade I scan manifests with Pluto, check kubectl api-resources on the target cluster and do a server side dry run. In one EKS migration that caught six removed APIs, including an Ingress that also needed field changes.

The strong answer explains the structure, knows the lifecycle and describes a repeatable upgrade habit with a real result.

---

## 10. Try This Today

This takes about 20 minutes on a free local cluster made with kind or minikube.

- **List what is served:** run `kubectl api-versions` and `kubectl api-resources -o wide` and find the group for CronJob, Ingress and Role.
- **Break it on purpose:** apply a Deployment with `apiVersion: extensions/v1beta1` and read the error.
- **Read a schema:** run `kubectl explain ingress.spec.rules.http.paths --recursive` and find `pathType`.
- **Convert an old Ingress:** rewrite the v1beta1 Ingress above to v1 and check it with `kubectl apply --dry-run=server -f`.
- **Scan a repo:** install Pluto and run `pluto detect-files -d` on any old manifests folder you have.

---

## 11. Key Takeaways

- apiVersion is group/version; core objects use plain v1, everything else names its group.
- It is the version of the object's schema, not the version of Kubernetes.
- Alpha is off by default, beta can be removed after deprecation, stable v1 stays for Kubernetes 1.x.
- Ask the cluster with kubectl api-versions, api-resources and explain instead of guessing.
- Scan manifests with Pluto and do a server side dry run before every cluster upgrade.
- Next up is **Kind**, which explains the field that sits right below apiVersion and names exactly what type of object you are creating.
