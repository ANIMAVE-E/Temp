# Kind

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kind

Advik was a platform engineer at an edtech company in Noida. On a Thursday evening the results of a national mock test were due at 6 PM for about 3 lakh students. The results service was moving to a new cluster managed by Argo CD, and Advik had prepared 22 manifests for it: Deployments, Services, ConfigMaps, an Ingress and a few monitoring objects. Everything had passed review.

At 5:10 PM the sync failed. One file said `kind: Configmap` with a small m. Another declared a `ServiceMonitor`, but the new cluster did not have the Prometheus Operator installed yet, so that kind did not exist there. A third had `kind: Deployment` with `apiVersion: v1`. Three different mistakes, one field. Advik fixed them one by one under pressure, and results went live 50 minutes late while the support inbox filled with 1,800 emails. This lesson is about that one field, `kind`, and how to never lose an evening to it.

![Map of this topic. In the centre is Kind. Around it are six parts: what kind is, the type of object. Kind versus resource, singular versus plural. Kinds you write, apps, config and access. Wrong kind, casing, group or a missing CRD. Custom kinds, where CRDs add new types. And interview questions, what they really ask.](../images/kubernetes-kind/1796029772766-58690078.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kind Actually Is

> 💡 **In one line**
> 
> kind is the field right below apiVersion that names the type of object a manifest describes, such as Pod, Deployment or Service; together with apiVersion it tells the API server exactly which schema and which controller the object belongs to.

Every Kubernetes object you write starts with the same pair of lines. `apiVersion` picks the API group and version. `kind` picks the type inside that group.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: results-config
  namespace: exams
data:
  RESULTS_PAGE_SIZE: "50"
```

*The core group v1 serves ConfigMap. The kind is written in PascalCase, singular, exactly as Kubernetes defines it.*

Kubernetes calls the combination of group, version and kind a **GVK**. For this ConfigMap the GVK is the core group, version v1, kind ConfigMap. Change any one of the three and you are talking about a different thing, or about nothing the cluster knows.

> apiVersion says which book to open. kind says which chapter to read.

---

## 2. Kind, Resource and Short Name

Beginners often mix up the kind with the name kubectl uses on the command line. They are related but not the same.

| Kind (in YAML) | Resource (in URLs) | Short name (kubectl) | Scope |
|---|---|---|---|
| Pod | pods | po | Namespaced |
| Deployment | deployments | deploy | Namespaced |
| ConfigMap | configmaps | cm | Namespaced |
| PersistentVolumeClaim | persistentvolumeclaims | pvc | Namespaced |
| HorizontalPodAutoscaler | horizontalpodautoscalers | hpa | Namespaced |
| Namespace | namespaces | ns | Cluster |
| PersistentVolume | persistentvolumes | pv | Cluster |
| ClusterRole | clusterroles | none | Cluster |

- **Kind:** PascalCase and singular. It goes in YAML and is matched exactly, so case matters.
- **Resource:** lowercase plural. It appears in the API URL, like `/api/v1/namespaces/exams/configmaps`.
- **kubectl names:** kubectl is forgiving. `kubectl get cm`, `kubectl get configmaps` and `kubectl get ConfigMap` all work. The API server is not forgiving about kind in a manifest.

The kind also decides scope. A Namespace, a PersistentVolume or a ClusterRole is **cluster scoped**, so it has no namespace. A Pod or ConfigMap always lives inside one.

---

## 3. How kind Turns Into an API Call

When you run `kubectl apply`, kubectl has to turn the GVK from your file into a URL. It uses a component called the **RESTMapper**, which reads the API server's discovery data to find which resource serves that kind.

![Path of a kind through the system from top to bottom. Your manifest has apiVersion apps/v1 and kind Deployment. The RESTMapper in kubectl maps the kind to a resource using discovery, highlighted in yellow. The resource found is deployments in apps/v1. kubectl sends an HTTP request, POST to /apis/apps/v1/namespaces/x/deployments. Finally the controller for that kind, the Deployment controller, acts on the object, shown in black.](../images/kubernetes-kind/1796029774521-740828028.png)

*kind picks the resource, the URL and the controller that will look after your object.*

You can see that same discovery data. The output below is from an EKS 1.34 cluster; your clusters will list the same built in kinds.

```bash
kubectl api-resources --api-group=apps
```

*Every kind served by the apps group, with its resource name, short name and scope.*

```plaintext
NAME                  SHORTNAMES   APIVERSION   NAMESPACED   KIND
controllerrevisions                apps/v1      true         ControllerRevision
daemonsets            ds           apps/v1      true         DaemonSet
deployments           deploy       apps/v1      true         Deployment
replicasets           rs           apps/v1      true         ReplicaSet
statefulsets          sts          apps/v1      true         StatefulSet
```

```bash
kubectl api-resources --namespaced=false | head -6
```

*Cluster scoped kinds only. These never take a namespace.*

```plaintext
NAME                                SHORTNAMES   APIVERSION                        NAMESPACED   KIND
componentstatuses                   cs           v1                                false        ComponentStatus
namespaces                          ns           v1                                false        Namespace
nodes                               no           v1                                false        Node
persistentvolumes                   pv           v1                                false        PersistentVolume
mutatingwebhookconfigurations                    admissionregistration.k8s.io/v1   false        MutatingWebhookConfiguration
```

---

## 4. The Kinds You Will Write Every Week

A typical application repo uses a small, predictable set of kinds. Knowing which group each belongs to saves most lookups.

| Area | Kinds | apiVersion |
|---|---|---|
| Workloads | Deployment, StatefulSet, DaemonSet | apps/v1 |
| Batch work | Job, CronJob | batch/v1 |
| Basics | Pod, Service, ConfigMap, Secret, ServiceAccount, PersistentVolumeClaim | v1 |
| Traffic | Ingress, NetworkPolicy | networking.k8s.io/v1 |
| Scaling and safety | HorizontalPodAutoscaler / PodDisruptionBudget | autoscaling/v2 / policy/v1 |
| Access | Role, RoleBinding, ClusterRole, ClusterRoleBinding | rbac.authorization.k8s.io/v1 |
| Limits | ResourceQuota, LimitRange | v1 |

> **Note**
> 
> Not every `kind` you meet is a cluster object. A `kustomization.yaml` has `kind: Kustomization` and a kubelet config file has `kind: KubeletConfiguration`. Tools read these files locally; you never `kubectl apply` them. And `kind` is also the name of a tool, Kubernetes IN Docker, which you will use in Try This Today. Same word, different thing.

---

## 5. When kind Is Wrong

All three of Advik's mistakes produce almost the same error, which is why they are confusing. Here they are side by side.

#### Wrong casing

```plaintext
error: resource mapping not found for name: "results-config" namespace: "exams" from "k8s/configmap.yaml": no matches for kind "Configmap" in version "v1"
ensure CRDs are installed first
```

#### Right kind, wrong group

```plaintext
error: resource mapping not found for name: "results-api" namespace: "exams" from "k8s/deployment.yaml": no matches for kind "Deployment" in version "v1"
ensure CRDs are installed first
```

#### Kind from a CRD that is not installed

```plaintext
error: resource mapping not found for name: "results-api" namespace: "exams" from "k8s/servicemonitor.yaml": no matches for kind "ServiceMonitor" in version "monitoring.coreos.com/v1"
ensure CRDs are installed first
```

Read the message as a question: *does this cluster serve this kind in this group and version?* Only the third case is really about CRDs. The first two are typos in your file. Advik now runs a check that compares every kind in the repo against the exact KIND column of the target cluster:

```bash
#!/usr/bin/env bash
set -euo pipefail

dir="${1:-k8s}"

echo "== Kinds in the repo =="
grep -rh '^kind:' "$dir" | sort | uniq -c | sort -rn

echo "== Kinds this cluster does not know =="
known="$(kubectl api-resources --no-headers | awk '{print $NF}' | sort -u)"
grep -rh '^kind:' "$dir" | awk '{print $2}' | sort -u | while read -r k; do
  grep -qx "$k" <<<"$known" || echo "UNKNOWN: $k"
done
```

*check-kinds.sh: exact, case sensitive match, because kubectl explain and kubectl get accept the wrong casing and would hide the typo.*

```plaintext
== Kinds in the repo ==
      6 kind: Deployment
      6 kind: Service
      4 kind: ConfigMap
      2 kind: ServiceMonitor
      1 kind: Ingress
      1 kind: HorizontalPodAutoscaler
      1 kind: Configmap
      1 kind: Secret
== Kinds this cluster does not know ==
UNKNOWN: Configmap
UNKNOWN: ServiceMonitor
```

The group mismatch, `Deployment` in `v1`, passes this check because the kind exists. A server side dry run, `kubectl apply --dry-run=server -R -f k8s`, catches that one.

---

## 6. Custom Kinds With CRDs

The list of kinds is not fixed. A **CustomResourceDefinition** teaches the API server a brand new kind. This is how cert-manager adds `Certificate`, how the Prometheus Operator adds `ServiceMonitor`, and how Argo CD adds `Application`. Here is a small CRD Advik's team wrote for database backups, followed by an object of the new kind.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.ops.example.in
spec:
  group: ops.example.in
  scope: Namespaced
  names:
    kind: Backup
    listKind: BackupList
    plural: backups
    singular: backup
    shortNames:
      - bk
  versions:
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
                - database
                - schedule
              properties:
                database:
                  type: string
                schedule:
                  type: string
                retainDays:
                  type: integer
                  minimum: 1
---
apiVersion: ops.example.in/v1
kind: Backup
metadata:
  name: results-db-nightly
  namespace: exams
spec:
  database: results-postgres
  schedule: "30 1 * * *"
  retainDays: 14
```

*names.kind defines the new PascalCase kind. The CRD's own name must be plural.group. The Backup object then uses the group and version the CRD declared.*

![Life of a custom kind in two rows. First row from left to right: install the CRD with names.kind set to Backup, highlighted in yellow. The API server adds an endpoint. Discovery now lists backups. Second row: apply an object with kind Backup, highlighted in yellow. It is stored after a schema check, then in etcd. Finally an operator runs the backup, shown in black.](../images/kubernetes-kind/1796029776097-356427659.png)

*A CRD only adds the kind. Something still has to watch it and act.*

Two things to remember. First, the CRD must exist before any object of its kind is applied, which is exactly what broke the ServiceMonitor. Helm installs files from a chart's `crds/` folder first, and in Argo CD you can order CRDs earlier with sync waves. Second, a CRD with no controller watching it just stores data. Nothing happens until an operator acts on it.

---

## 7. kind Inside Other Objects

kind does not only appear at the top of a file. Whenever one object points at another, it names the target's kind too.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: results-api-read-config
  namespace: exams
subjects:
  - kind: ServiceAccount
    name: results-api
    namespace: exams
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: config-reader
```

*subjects and roleRef both carry a kind. Writing Role where the target is a ClusterRole is a very common RBAC bug.*

- **scaleTargetRef:** in an HPA names `kind: Deployment` or `StatefulSet`.
- **ownerReferences:** set by controllers, for example a ReplicaSet owned by `kind: Deployment`. This is how garbage collection knows what to delete.
- **List responses:** `kubectl get pods -o yaml` returns a top level `kind: List` holding many items.

---

## 8. Advik's Release, Replayed Properly

The next results day, another service moved to the same cluster with 26 manifests. Nothing failed.

1. **Inventory kinds:** check-kinds.sh lists 8 kinds and flags none as unknown.
2. **Check custom kinds:** `kubectl get crd servicemonitors.monitoring.coreos.com` confirms the operator is installed.
3. **Order dependencies:** CRDs and the operator sit in an earlier Argo CD sync wave than the app.
4. **Dry run on the server:** `kubectl apply --dry-run=server -R -f k8s` catches group mismatches.
5. **Review references:** every roleRef and scaleTargetRef is checked against the real target kind.
6. **Sync:** Argo CD goes green at 4:30 PM, with 90 minutes to spare.

> 💡 **What changed**
> 
> Advik stopped trusting eyes to catch a capital letter. The cluster is the source of truth for which kinds exist, so the pipeline now asks it before every sync. Results went live at 6:00 PM sharp and the support inbox stayed quiet.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: kind in a manifest is case sensitive and must match exactly.
- Reality: the same kind can exist in different groups, so apiVersion must match too.
- Reality: CRDs let anyone add kinds, so the list differs between clusters.
- Reality: a CRD alone only stores data; an operator gives it behaviour.

**❌ Cons**

- Myth: kubectl accepts configmap, so YAML will too.
- Myth: kind alone is enough to identify an object type.
- Myth: every cluster has the same set of kinds.
- Myth: installing a CRD makes the feature work.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing Configmap or deployment | no matches for kind at apply time | Copy the KIND column from kubectl api-resources |
| Pairing Deployment with apiVersion v1 | Kind exists but not in that group | Check APIVERSION for the kind in api-resources |
| Applying custom resources before CRDs | The kind is unknown and sync fails | Install CRDs first, using crds/ or sync waves |
| roleRef kind Role for a ClusterRole | Binding points at nothing and access fails | Match roleRef kind to the real target |
| Setting a namespace on cluster scoped kinds | Confusing manifests and wrong assumptions | Check NAMESPACED before adding namespace |

---

## 10. Interview Questions on This Topic

Kind questions look basic, but interviewers use them to check whether you understand how the API is organised.

| Question | What a strong answer includes |
|---|---|
| What is the difference between kind and resource? | PascalCase singular in YAML versus lowercase plural in URLs, GVK and GVR |
| How do you list every kind a cluster supports? | kubectl api-resources, KIND and NAMESPACED columns, CRDs included |
| no matches for kind: what are the causes? | Casing typo, wrong group or version, CRD not installed |
| How do you add a new kind? | CustomResourceDefinition with names.kind, plus a controller to act on it |
| Where else does kind appear? | roleRef, subjects, scaleTargetRef, ownerReferences, List |

#### A weak answer and a strong one

> kind is the type of the object, like Pod or Deployment.

> kind names the object type inside an API group, so apiVersion and kind together form the GVK the API server maps to a resource like deployments. It is PascalCase and matched exactly. When I see no matches for kind, I check casing, then the group in kubectl api-resources, then whether a CRD is missing. We added a check in CI that compares repo kinds with the cluster, and it caught a ServiceMonitor applied before the Prometheus Operator.

The strong answer goes beyond the definition, shows a debugging order and ends with a real check the candidate built.

---

## 11. Try This Today

About 20 minutes on a free local cluster. Install the kind tool and run `kind create cluster`.

- **List kinds:** run `kubectl api-resources` and count how many kinds are cluster scoped.
- **Break casing:** apply a ConfigMap with `kind: Configmap` and read the error, then fix it.
- **Break the group:** apply a Deployment with `apiVersion: v1` and compare the message.
- **Add a kind:** apply the Backup CRD above, run `kubectl api-resources | grep backups`, then create the Backup object and run `kubectl get bk -n exams`.
- **Clean up:** delete the CRD and notice that every Backup object disappears with it.

---

## 12. Key Takeaways

- kind names the object type; with apiVersion it forms the GVK the API server understands.
- Kinds are PascalCase and singular in YAML; resources are lowercase plural in URLs and kubectl.
- kubectl api-resources is the source of truth for which kinds a cluster serves and their scope.
- no matches for kind means casing, wrong group or a missing CRD, in that order of likelihood.
- CRDs add new kinds, and operators give them behaviour; install CRDs before their objects.
- Next up is **Metadata**, which covers the name, namespace, labels and annotations block that comes right after kind in every manifest.
