# Sync

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-sync

Advik was a DevOps engineer at a logistics startup in Pune whose app told about 9,000 delivery riders where to go next. The team had moved its OpenShift deployments to Argo CD a month earlier and everyone loved the green tiles in the dashboard. On a Thursday evening a release needed a new database column, `eta_window`, and a new version of the dispatch API that read it. Advik merged the pull request, opened the Argo CD console and clicked **Sync**.

Argo CD applied everything at once. The new dispatch pods started in 40 seconds, but the migration Job that added the column took almost 3 minutes on a 60 GB table. For 17 minutes the API threw errors, about 6,200 rider updates failed, and an old ConfigMap that was removed from Git months ago was still sitting in the namespace, confusing the next engineer who debugged it. Nothing was wrong with Git. What was missing was an understanding of what a sync actually does, in what order, and with which options.

![Map of this topic. A black header node, Sync, points to a dashed box with six parts in two rows. Top row: sync and health status, Synced, OutOfSync and Healthy, in yellow. How a sync runs, compare, plan and apply. Syncing by hand with argocd app sync. Bottom row: phases, waves and hooks, what runs first, in yellow. Options and windows, prune, retry and freezes. Interview questions, what they really ask, in grey.](../images/openshift-sync/1796031891359-989242612.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Sync Means in Argo CD

> 💡 **In one line**
> 
> A sync is the Argo CD operation that takes the manifests rendered from a Git revision and applies them to the cluster, in a defined order, so the live state matches the desired state in Git.

On OpenShift, the **Red Hat OpenShift GitOps** operator runs Argo CD, so everything in this lesson applies to OpenShift GitOps and to upstream Argo CD alike. Argo CD does two separate jobs. **Refresh** compares Git with the cluster and only reports the difference. **Sync** actually changes the cluster. Many beginners mix the two up and expect a refresh to deploy something.

A sync can be started by a person (the Sync button, the `argocd` CLI) or by Argo CD itself when the Application has an automated sync policy. Either way the mechanics are the same, and that is what this lesson covers.

> Refresh asks the question. Sync changes the answer.

---

## 2. Sync Status and Health Status

Every Application shows two independent statuses. Reading them correctly is half of day to day GitOps work.

| Status | Value | What it means |
|---|---|---|
| Sync status | Synced | Live objects match what Git renders at the target revision |
| Sync status | OutOfSync | At least one object differs, is missing, or exists only in the cluster |
| Sync status | Unknown | Argo CD could not compare, often a repo or render error |
| Health status | Healthy | Resources are working, for example all Deployment replicas ready |
| Health status | Progressing | A rollout is still in progress |
| Health status | Degraded | Something failed, such as pods in CrashLoopBackOff |
| Health status | Missing | The resource is in Git but not in the cluster |
| Health status | Suspended | Paused, for example a suspended CronJob or paused rollout |

The two are independent. An app can be *Synced* and *Degraded*: the right YAML was applied, but the new image crashes. It can also be *OutOfSync* and *Healthy*: production still runs the old version perfectly while Git has moved ahead.

---

## 3. How a Sync Runs

By default Argo CD checks each Application roughly every three minutes, or immediately when a Git webhook arrives. The repo server clones the repository and renders plain YAML, Kustomize or Helm into final manifests. The application controller compares those with the live objects. When you sync, the controller builds a plan and applies it.

![How a sync runs, in two rows. Top row: a Git commit holds the desired state, the repo server renders Kustomize or Helm, then the controller compares rendered manifests with the live cluster, in yellow. Bottom row: OutOfSync, a diff is found, then the sync operation, in yellow, applies resources wave by wave, ending in the black node Synced and Healthy, where the cluster matches Git.](../images/openshift-sync/1796031892421-96998553.png)

*Comparing is automatic and constant. Applying only happens during a sync operation.*

The plan sorts every resource by **phase** (PreSync, Sync, PostSync), then by **sync wave**, then by kind (Namespaces and CRDs before the things that use them), then by name. Inside a wave Argo CD applies everything, then waits until those resources are healthy before moving to the next wave. That waiting is exactly what Advik's release needed.

---

## 4. Syncing by Hand With the argocd CLI

The web console is fine for a look. For real work, the CLI is faster and leaves a clear trail in your terminal history. First check what is different.

```bash
oc -n openshift-gitops get applications
argocd app get dispatch-api --refresh
argocd app diff dispatch-api
```

*`--refresh` forces a fresh comparison with Git. `argocd app diff` prints a normal diff of every object that would change.*

On an OpenShift 4.19 cluster with OpenShift GitOps the output looks like this, trimmed; your names and hashes will differ.

```plaintext
NAME           SYNC STATUS   HEALTH STATUS
dispatch-api   OutOfSync     Healthy
rider-web      Synced        Healthy

Name:               openshift-gitops/dispatch-api
Project:            dispatch
Server:             https://kubernetes.default.svc
Namespace:          dispatch-prod
Sync Policy:        Manual
Sync Status:        OutOfSync from main (8c41e7a)
Health Status:      Healthy

GROUP  KIND        NAMESPACE      NAME             STATUS     HEALTH   HOOK  MESSAGE
       ConfigMap   dispatch-prod  dispatch-config  OutOfSync
       ConfigMap   dispatch-prod  legacy-routing   OutOfSync
apps   Deployment  dispatch-prod  dispatch-api     OutOfSync  Healthy

===== apps/Deployment dispatch-prod/dispatch-api ======
27c27
<         image: quay.io/fastroute/dispatch-api:2.13.0
---
>         image: quay.io/fastroute/dispatch-api:2.14.0
```

Notice `legacy-routing`. It exists in the cluster but not in Git, and Argo CD will not delete it unless you ask for pruning. Now sync, previewing first.

```bash
argocd app sync dispatch-api --dry-run
argocd app sync dispatch-api --prune --timeout 600
argocd app wait dispatch-api --sync --health --timeout 600
```

*`--dry-run` shows the plan without applying. `--prune` deletes objects removed from Git. `app wait` blocks until the app is both Synced and Healthy, which is handy in scripts.*

```plaintext
Operation:          Sync
Sync Revision:      8c41e7a5d2f0b19c4e6a7d3f8b2c5e1a9d0f4b72
Phase:              Succeeded
Duration:           3m12s
Message:            successfully synced (all tasks run)

GROUP  KIND        NAMESPACE      NAME             STATUS     HEALTH   HOOK     MESSAGE
batch  Job         dispatch-prod  db-migrate       Succeeded           PreSync  job.batch/db-migrate created
       ConfigMap   dispatch-prod  dispatch-config  Synced                       configmap/dispatch-config configured
       ConfigMap   dispatch-prod  legacy-routing   Succeeded  Pruned            pruned
apps   Deployment  dispatch-prod  dispatch-api     Synced     Healthy           deployment.apps/dispatch-api configured
```

*Sample output from the replayed release later in this lesson. The PreSync migration ran first, and the stale ConfigMap was pruned.*

#### Syncing only part of an app

```bash
argocd app sync dispatch-api --resource :ConfigMap:dispatch-config
argocd app sync dispatch-api --revision 5b7d2e9
```

*`--resource GROUP:KIND:NAME` syncs a single object; the core group is empty, hence the leading colon. `--revision` syncs an older commit, but only works when automated sync is off.*

> **Note**
> 
> For the default `openshift-gitops` instance, every target namespace needs the label `argocd.argoproj.io/managed-by=openshift-gitops`. Without it the sync fails with a forbidden error, because the Argo CD service account has no rights there.

---

## 5. Sync Options, Windows and Retries

Sync behaviour is tuned in the Application under `spec.syncPolicy`. Here is the Application Advik ended up with.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: dispatch-api
  namespace: openshift-gitops
spec:
  project: dispatch
  source:
    repoURL: https://github.com/fastroute/dispatch-gitops.git
    targetRevision: main
    path: apps/dispatch-api/overlays/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: dispatch-prod
  syncPolicy:
    syncOptions:
      - PruneLast=true
      - ApplyOutOfSyncOnly=true
      - ServerSideApply=true
    retry:
      limit: 3
      backoff:
        duration: 10s
        factor: 2
        maxDuration: 2m
```

*No automated block, so syncs are still started by a person. The retry block applies to both manual and automated syncs.*

| Option | Where | Effect |
|---|---|---|
| Prune (CLI --prune) | Sync call or automated policy | Deletes objects that are in the cluster but no longer in Git |
| PruneLast=true | syncOptions | Pruning happens after all other waves are healthy |
| ApplyOutOfSyncOnly=true | syncOptions | Only changed objects are applied, faster on big apps |
| ServerSideApply=true | syncOptions | Uses Kubernetes server side apply, avoids size limits of the last applied annotation |
| CreateNamespace=true | syncOptions | Creates the destination namespace if it is missing |
| Prune=false | Annotation on one resource | Protects that object, such as a PVC, from ever being pruned |
| Replace=true | syncOptions or annotation | Uses replace instead of apply; can recreate objects, so use carefully |

A per resource option goes in the `argocd.argoproj.io/sync-options` annotation, for example `Prune=false` on a PersistentVolumeClaim that holds data.

#### Sync windows

Sync windows live in the **AppProject** and decide when syncs may run. Advik's company blocked deployments during the evening delivery peak.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: dispatch
  namespace: openshift-gitops
spec:
  sourceRepos:
    - https://github.com/fastroute/dispatch-gitops.git
  destinations:
    - server: https://kubernetes.default.svc
      namespace: dispatch-*
  syncWindows:
    - kind: deny
      schedule: "0 18 * * *"
      duration: 4h
      timeZone: Asia/Kolkata
      applications:
        - "*"
      manualSync: true
```

*No syncs from 6 PM to 10 PM IST. `manualSync: true` still lets a person sync by hand during an incident.*

---

## 6. Phases, Waves and Hooks

This is the part that would have saved Advik's Thursday. A **hook** is a resource, usually a Job, that runs at a specific phase. A **wave** is a number on any resource that orders it within a phase. Lower waves go first, the default is 0, and negative numbers are allowed.

![Order of one sync from top to bottom. A PreSync hook, the database migration Job, in yellow, runs first. If it fails, a grey SyncFail hook runs and alerts the team. If it succeeds, wave minus 1 applies the ConfigMap and Secret, then wave 0 applies the Deployment and Service, then wave 1 makes the Route go live. Last, in black, a PostSync hook runs a smoke test Job.](../images/openshift-sync/1796031893382-673500810.png)

*Each step waits for the one before it to be healthy. A failed PreSync stops the whole sync.*

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migrate
  namespace: dispatch-prod
  annotations:
    argocd.argoproj.io/hook: PreSync
    argocd.argoproj.io/hook-delete-policy: BeforeHookCreation
spec:
  backoffLimit: 1
  activeDeadlineSeconds: 900
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: quay.io/fastroute/dispatch-migrations:2.14.0
          args:
            - migrate
            - up
          envFrom:
            - secretRef:
                name: dispatch-db
```

*The migration runs before anything else. `BeforeHookCreation` deletes the previous run's Job just before creating the new one, so logs of the last run stay available for debugging.*

Waves are set with one annotation. The ConfigMap goes before the Deployment so new pods never start with old settings.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: dispatch-config
  namespace: dispatch-prod
  annotations:
    argocd.argoproj.io/sync-wave: "-1"
data:
  ETA_MODE: window
  MAX_STOPS: "18"
```

- **PreSync:** runs before any normal resource, ideal for schema migrations and backups.
- **Sync:** runs alongside normal resources, after PreSync finishes.
- **PostSync:** runs after all resources are healthy, ideal for smoke tests and notifications.
- **SyncFail:** runs only when the sync fails, ideal for alerts and cleanup.

> 💡 **Why waiting matters**
> 
> Argo CD does not just apply waves in order, it waits for each wave to become healthy before the next one starts. A Job is healthy only when it completes. That single rule turns a race between a migration and new pods into a guaranteed sequence.

---

## 7. Advik's Release, Replayed Properly

Two weeks later the team shipped the next schema change, adding a 40 million row index, using the same pattern.

1. **Prepare in Git:** the migration Job got the PreSync hook annotation, the ConfigMap got wave -1, and the Route got wave 1.
2. **Label the namespace:** `dispatch-prod` already had the managed-by label, so no forbidden errors.
3. **Preview:** `argocd app diff dispatch-api` showed exactly two changed objects and one hook.
4. **Sync outside the window:** at 3 PM, before the 6 PM freeze, Advik ran `argocd app sync dispatch-api --prune`.
5. **Watch the order:** the migration ran for 2 minutes 40 seconds while old pods kept serving riders, then the ConfigMap and Deployment rolled out.
6. **Confirm:** the PostSync smoke test passed and `argocd app wait` returned Synced and Healthy. Errors during the release: zero.

The forgotten `legacy-routing` ConfigMap was pruned in the same sync, and the team added `Prune=false` to the one PVC they never want Argo CD to delete.

---

## 8. Common Myths

**✅ Pros**

- Reality: Synced only means the YAML matches Git; check health to know it works.
- Reality: pruning is off by default, so deleted files leave objects behind until you prune.
- Reality: waves wait for health, so order is guaranteed, not just suggested.
- Reality: refresh only compares; nothing changes until a sync runs.

**❌ Cons**

- Myth: a green Synced tile means the release is working.
- Myth: deleting a file from Git always deletes the object from the cluster.
- Myth: sync waves are only a hint and objects still race each other.
- Myth: clicking Refresh deploys the latest commit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Migration Job without a hook | New pods start before the schema exists | Make it a PreSync hook |
| Wave numbers as numbers in YAML | Annotations must be strings, the manifest is rejected | Quote them, like "-1" |
| Pruning without looking | A PVC or Secret gets deleted with its data | Run a diff first and protect with Prune=false |
| Named hook Job with no delete policy | The old finished Job can stop the migration from running again | Set BeforeHookCreation or use generateName |
| Missing managed-by label | Sync fails with forbidden errors | Label every target namespace |

---

## 10. Interview Questions on This Topic

Sync questions are how interviewers check whether you have actually run Argo CD in production.

| Question | What a strong answer includes |
|---|---|
| Refresh versus sync? | Refresh compares and reports; sync applies changes to the cluster |
| Synced versus Healthy? | Synced compares with Git; Healthy checks the resources actually work |
| How do you run a DB migration safely? | PreSync hook Job, waits for completion, SyncFail for alerts |
| How do sync waves work? | Annotation, lower first, default 0, waits for health between waves |
| How do you block deploys during peak hours? | Deny sync window on the AppProject with manualSync for incidents |

#### A weak answer and a strong one

> Sync means Argo CD deploys the code from Git. If something goes wrong we sync again.

> A sync renders the target revision and applies it in order: PreSync hooks, then each wave of normal resources, waiting for health between waves, then PostSync. We run schema migrations as a PreSync Job, put ConfigMaps in wave -1, prune only after a diff, and protect PVCs with Prune=false. A deny window on the AppProject blocks syncs during our 6 PM peak.

The strong answer explains order and waiting, names the exact annotations and options, and ties them to a real release practice.

---

## 11. Try This Today

Upstream Argo CD and OpenShift GitOps behave the same, so you can practise for free on a local cluster in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name gitops`.
- **Install Argo CD:** `kubectl create namespace argocd` then `kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml`.
- **Log in:** `kubectl -n argocd port-forward svc/argocd-server 8080:443`, get the password with `argocd admin initial-password -n argocd`, then `argocd login localhost:8080 --insecure`.
- **Create an app:** `argocd app create guestbook --repo https://github.com/argoproj/argocd-example-apps.git --path guestbook --dest-server https://kubernetes.default.svc --dest-namespace default`.
- **Practise:** run `argocd app diff`, `argocd app sync --dry-run`, a real sync, then fork the repo, add a PreSync Job and a wave annotation, and watch the order in `argocd app get`.

---

## 12. Key Takeaways

- A sync applies the manifests rendered from Git to the cluster; a refresh only compares.
- Sync status and health status are independent, so always read both.
- Order is phase, then wave, then kind, and Argo CD waits for health between waves.
- Use PreSync hooks for migrations, waves for dependencies, and prune only after a diff.
- Sync windows on the AppProject keep deployments away from peak hours.
- Next up is **Automated deployment**, which shows how to let Argo CD sync on its own with automated sync, prune and self heal.
