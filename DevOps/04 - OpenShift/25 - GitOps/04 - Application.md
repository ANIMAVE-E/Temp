# Application

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application

Aarav joined a logistics startup in Gurugram as its second DevOps engineer. The company moved about 60,000 parcels a day across north India, and its order platform ran as 9 services on OpenShift. The first task was simple on paper: move the staging environment from Jenkins deployments to OpenShift GitOps. Aarav copied an Argo CD Application from a blog, changed a few names and ran `oc apply`.

Nothing deployed. The Application showed a red error about a missing path, and after that was fixed, a second error said the Argo CD service account was forbidden from creating Deployments. By Thursday it worked. On Friday Aarav wanted to rename the Application from `orders` to `orders-staging`, and ran `oc delete application orders` to recreate it. Within a minute all 9 Deployments, their Services and Routes in staging were gone. Forty QA engineers sat idle for two hours. The YAML had never been the hard part. Understanding what each field does was.

![Map of this topic. A black header node, Application, points to a dashed box with six parts in two rows. Top row: Anatomy, one YAML and four parts; Source and destination, which Git and which cluster; Sync policy, automated, prune and self heal. Bottom row: Status and commands, Synced, Healthy and history; Deleting safely, finalizers and cascade; Interview questions, what they really ask.](../images/openshift-application/1796032188153-485642872.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Application Is

> 💡 **In one line**
> 
> An Argo CD Application is a Kubernetes custom resource that connects one source of manifests, such as a folder in a Git repository, to one destination, a cluster and namespace, and tells Argo CD how to keep the two in sync.

It is the basic unit of work in Argo CD and in Red Hat OpenShift GitOps. The kind is `Application` in the `argoproj.io/v1alpha1` API group. Everything Argo CD shows in its web console, every sync, every health check and every history entry, belongs to some Application.

On OpenShift, Applications normally live in the namespace of the Argo CD instance that manages them, `openshift-gitops` for the default instance. The Application sits there, while the objects it deploys land in the destination namespace.

---

## 2. Anatomy of an Application

Here is the Application Aarav should have written on day one. Every line matters.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: orders-staging
  namespace: openshift-gitops
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: orders
  source:
    repoURL: https://github.com/dakroute/platform-gitops.git
    targetRevision: main
    path: apps/orders/overlays/staging
  destination:
    server: https://kubernetes.default.svc
    namespace: orders-staging
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=false
      - PruneLast=true
    retry:
      limit: 3
      backoff:
        duration: 10s
        factor: 2
        maxDuration: 2m
  revisionHistoryLimit: 10
```

*orders-staging.yaml. Source says where the manifests come from, destination says where they go, syncPolicy says how.*

Once applied, Argo CD components take over. The repo server clones the Git folder and renders plain YAML from it, whether it is raw manifests, Kustomize or Helm. The application controller compares that YAML with the live objects and applies differences.

![Flow from top to bottom. A black node, the Application resource in openshift-gitops, leads to the repo server, which clones Git and renders YAML. That leads to a yellow node, the application controller, which compares rendered and live objects. The controller has two outputs: the destination namespace, where objects are created or updated, and status written back to the Application, with sync and health.](../images/openshift-application/1796032189128-685085592.png)

*The Application is only a description. The repo server and the application controller do the work.*

| Field | What it controls | Typical value |
|---|---|---|
| metadata.namespace | Which Argo CD instance owns it | openshift-gitops |
| metadata.finalizers | Whether deleting it also deletes deployed objects | resources-finalizer.argocd.argoproj.io |
| spec.project | Which AppProject rules apply | orders, or default |
| spec.source | Repository, revision and path to render | Git URL, main, an overlay folder |
| spec.destination | Cluster and namespace to deploy into | https://kubernetes.default.svc and a namespace |
| spec.syncPolicy | Manual or automated sync, prune, self heal, retries | automated with prune and selfHeal |
| spec.ignoreDifferences | Fields Argo CD should not compare | replicas managed by an HPA |

---

## 3. Source, Destination and Project

#### Source

`repoURL` is the Git repository, `targetRevision` is a branch, tag or commit, and `path` is the folder inside it. Argo CD detects the tool automatically: a `kustomization.yaml` means Kustomize, a `Chart.yaml` means Helm, anything else is treated as a folder of plain manifests. For a Helm chart kept in Git, pick the values file per environment:

```yaml
source:
  repoURL: https://github.com/dakroute/platform-gitops.git
  targetRevision: main
  path: charts/orders
  helm:
    releaseName: orders
    valueFiles:
      - values-staging.yaml
```

*Argo CD runs helm template itself. There is no Tiller and no helm install on the cluster.*

#### Destination

`server: https://kubernetes.default.svc` means the same cluster Argo CD runs on. For another registered cluster you can use its API URL or `name`, never both. The namespace must carry the label `argocd.argoproj.io/managed-by=openshift-gitops`, or the controller gets a forbidden error. That was Aarav's second error.

#### Project

An AppProject limits what Applications in it may do. This one only allows the platform repository and the two orders namespaces, so a typo cannot deploy into someone else's namespace:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: orders
  namespace: openshift-gitops
spec:
  description: Order platform services
  sourceRepos:
    - https://github.com/dakroute/platform-gitops.git
  destinations:
    - server: https://kubernetes.default.svc
      namespace: orders-staging
    - server: https://kubernetes.default.svc
      namespace: orders-prod
  clusterResourceWhitelist: []
```

*An empty clusterResourceWhitelist blocks cluster scoped objects such as ClusterRoles from this project.*

---

## 4. Sync Policy

Without `syncPolicy.automated`, an Application is manual: Argo CD reports OutOfSync and waits for someone to click Sync or run `argocd app sync`. With it, every new commit is applied automatically.

- **prune: true:** objects removed from Git are deleted from the cluster. Off by default, so old objects linger.
- **selfHeal: true:** manual changes to managed objects are reverted to the Git state.
- **CreateNamespace=true:** Argo CD creates the destination namespace if missing. On OpenShift teams often create namespaces separately with quotas and labels, so keep it false there.
- **PruneLast=true:** deletions happen after everything else is applied and healthy.
- **retry:** retries a failed sync with backoff, useful when a CRD and its custom resources arrive together.

One more field saves a lot of noise. If a HorizontalPodAutoscaler changes `replicas` on the orders Deployment, Argo CD would see drift every few minutes and self heal would fight the autoscaler. Tell Argo CD to ignore that one field:

```yaml
ignoreDifferences:
  - group: apps
    kind: Deployment
    name: orders-api
    jsonPointers:
      - /spec/replicas
```

*Goes under spec in the Application. Argo CD stops comparing replicas for this Deployment only.*

---

## 5. Status and Everyday Commands

Every Application reports two separate statuses. **Sync status** is Synced, OutOfSync or Unknown. **Health status** is Healthy, Progressing, Degraded, Suspended, Missing or Unknown. A Deployment with a bad image is Synced and Degraded.

```bash
oc apply -f orders-staging.yaml
oc get applications.argoproj.io -n openshift-gitops
```

*Create or update the Application, then list Applications in the instance namespace.*

```plaintext
application.argoproj.io/orders-staging created
NAME             SYNC STATUS   HEALTH STATUS
orders-staging   Synced        Healthy
```

When something is wrong, the reason sits in the Application's conditions. This is what Aarav saw on day one, when the path said `overlay` instead of `overlays`:

```bash
oc get application orders-staging -n openshift-gitops -o jsonpath='{.status.conditions[*].message}{"\n"}'
```

```plaintext
Failed to load target state: failed to generate manifest for source 1 of 1: rpc error: code = Unknown desc = apps/orders/overlay/staging: app path does not exist
```

With the `argocd` CLI logged in to the instance route, these commands cover most daily work. The history output below is from a staging Application; your IDs and commits will differ.

```bash
argocd app get openshift-gitops/orders-staging
argocd app sync openshift-gitops/orders-staging
argocd app history openshift-gitops/orders-staging
```

*get shows every managed object with its status, sync applies now, history lists past syncs.*

```plaintext
SOURCE  https://github.com/dakroute/platform-gitops.git
ID      DATE                           REVISION
4       2026-11-20 11:42:07 +0530 IST  main (b27a6c1)
5       2026-11-24 16:05:51 +0530 IST  main (4d81e07)
6       2026-11-27 10:18:33 +0530 IST  main (9f3c2ab)
```

> **Note**
> 
> `argocd app rollback` only works when automated sync is off, because auto sync would immediately reapply Git. With GitOps, the usual rollback is `git revert` on the bad commit.

---

## 6. Deleting an Application Safely

The finalizer `resources-finalizer.argocd.argoproj.io` decides what deletion means. With it, deleting the Application deletes every object it manages. Without it, the objects stay and simply stop being managed.

![Decision flow from top to bottom. A black node, oc delete application orders-staging, leads to a yellow question, is the resources finalizer present. Yes leads to cascade, every managed object deleted. No finalizer leads to objects staying, now unmanaged. From the cascade branch, a grey node says the safe way to rename is to remove the finalizer first.](../images/openshift-application/1796032189867-873703008.png)

*The same delete command either removes one record or wipes a namespace. The finalizer decides.*

To rename or move an Application without touching the running services, remove the finalizer first, then delete and recreate it. The new Application adopts the existing objects on its first sync.

```bash
oc patch application orders -n openshift-gitops --type json -p '[{"op":"remove","path":"/metadata/finalizers"}]'
oc delete application orders -n openshift-gitops
oc apply -f orders-staging.yaml
```

*The services keep running throughout. Only the Argo CD record changes.*

---

## 7. Aarav's Week, Replayed Properly

1. **Create the project first:** an `orders` AppProject that only allows the platform repo and the two orders namespaces.
2. **Label the namespaces:** `oc label namespace orders-staging argocd.argoproj.io/managed-by=openshift-gitops`.
3. **Render locally:** `kustomize build apps/orders/overlays/staging` before committing, which catches a wrong path in seconds.
4. **Apply the Application:** start with manual sync, review the diff, then switch on automated sync with prune and selfHeal.
5. **Rename safely:** remove the finalizer, delete, recreate, and watch all 9 services stay Healthy.

The production move a week later took 25 minutes for all 9 services, with zero downtime and no surprises.

> 💡 **What changed**
> 
> Aarav stopped treating the Application as boilerplate copied from a blog. Each field became a decision: which project fences it in, which namespace is labelled, whether sync is automatic, and what deletion is allowed to do.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Application lives in openshift-gitops; its objects land in the destination namespace.
- Reality: deleting it with the finalizer removes everything it deployed.
- Reality: prune is off by default, so removed files leave objects behind until you enable it.
- Reality: Synced only means it matches Git; health is a separate check.

**❌ Cons**

- Myth: the Application must live in the same namespace as the app.
- Myth: deleting an Application only removes an Argo CD record.
- Myth: deleting a file from Git always deletes the object.
- Myth: a Synced Application is a working Application.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong path in source | ComparisonError: app path does not exist | Run kustomize build or helm template locally |
| Namespace not labelled | Forbidden errors for the controller account | Add the managed-by label |
| Everything in the default project | Any repo can deploy anywhere | Create one AppProject per team |
| Deleting to rename | Cascade deletes every running object | Remove the finalizer first |
| Using argocd app rollback with auto sync | Rollback is refused or undone | git revert the bad commit |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Argo CD Application? | A CRD linking a source to a destination with a sync policy |
| What does the finalizer do? | Cascade deletion of managed objects when the Application is deleted |
| prune versus selfHeal? | prune deletes objects removed from Git; selfHeal reverts live edits |
| Why use an AppProject? | Limits source repos, destinations and cluster scoped kinds |
| How does Argo CD handle Helm? | Repo server runs helm template; no helm install on the cluster |

#### A weak answer and a strong one

> An Application is the YAML we give Argo CD so it deploys our app.

> An Application is an argoproj.io custom resource that ties a source, a repo, revision and path, to a destination cluster and namespace, inside an AppProject that limits what it may touch. Its syncPolicy decides automated sync, prune and selfHeal. I once deleted one to rename it and the finalizer cascaded through a whole staging namespace, so now I remove the finalizer before any rename.

The strong answer names the moving parts, mentions the project boundary and shares a real mistake with the lesson learned. Interviewers often follow up on that story, so tell one you can explain in detail.

---

## 11. Try This Today

Use a free kind cluster with upstream Argo CD, or OpenShift Local with the OpenShift GitOps operator, in about 30 minutes.

- **Install:** on kind, apply the Argo CD stable manifests into an `argocd` namespace, and use that namespace instead of openshift-gitops.
- **Create:** an Application for `argoproj/argocd-example-apps`, path `guestbook`, with manual sync. Check it shows OutOfSync and Missing.
- **Break the path:** change it to `guestbok` and read the condition message.
- **Automate:** add automated sync with prune and selfHeal and watch it deploy.
- **Test deletion:** remove the finalizer, delete the Application, and confirm the guestbook pods are still running.

---

## 12. Key Takeaways

- An Application connects one source to one destination and defines how Argo CD keeps them in sync.
- The repo server renders manifests; the application controller compares and applies them.
- Projects fence what an Application may touch, and namespaces need the managed-by label on OpenShift.
- prune and selfHeal are separate switches, and prune is off unless you turn it on.
- The resources finalizer turns a delete into a cascade, so remove it before renaming.
- Next up is **ApplicationSet**, which generates many Applications from one template so you stop copying the same YAML for every environment and cluster.
