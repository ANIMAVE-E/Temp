# Application deployment

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-deployment-2

Aarav was an SRE at an online marketplace in Hyderabad. The storefront ran on five OpenShift clusters, three in Mumbai and two in Hyderabad, all managed from one Red Hat Advanced Cluster Management hub. Even so, every release of the `catalog` service went out through a bash script: log in to a cluster, run `oc apply -k`, log in to the next one, repeat. On a good night it took 50 minutes.

During the festival sale week, the script failed silently on `prod-hyd-2` because its login token had expired. Four clusters ran catalog 3.9, which had the new discount rules, and one cluster kept serving 3.8. For about a fifth of the traffic, the product page showed one price and the cart showed another. Support handled more than 1,200 complaints before Aarav found the stale cluster at 1 AM by comparing image tags by hand.

The hub already knew all five clusters, their health and their labels. What Aarav needed was a way to describe the app once on the hub and let ACM put it on every cluster that should run it. That is what ACM application deployment does.

![Map of this topic. A black header node reads Application deployment and points to six parts. Two ways to deploy, Subscription or ApplicationSet. Channels, where manifests live. Subscriptions, what, where and when. Time windows, deploy only at night. Checking a rollout, reports and topology. Interview questions, what they really ask.](../images/openshift-application-deployment-2/1796029464490-569849133.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Deployment in ACM Is

> 💡 **In one line**
> 
> ACM application deployment means you define an app once on the hub, point it at a source such as a Git repo, attach a Placement, and ACM deploys and keeps that app on every managed cluster the Placement selects.

ACM gives you two ways to do this, and both use the same Placement you met in the last topic.

|  | Subscription model | Argo CD ApplicationSet model |
|---|---|---|
| Engine | ACM application manager add-on on each cluster | OpenShift GitOps (Argo CD) |
| Main resources | Channel, Subscription, Application | GitOpsCluster, ApplicationSet |
| Sources | Git, Helm repositories, object storage buckets | Git, Helm, OCI and more |
| Built in deploy windows | Yes, time windows on the Subscription | Sync windows on the Argo CD project |
| Status view | ACM console topology and SubscriptionReport | Argo CD UI plus the ACM console |
| Typical use | Existing ACM setups, simple Git or Helm rollouts | Teams already using Argo CD and GitOps |

This topic covers the Subscription model in depth, because it is built into ACM and shows the moving parts clearly. Many teams now prefer the Argo CD route for new apps, and the next topic covers it. Check the release notes of your ACM version for the current support status of each model before you standardise.

---

## 2. How a Subscription Deployment Flows

![Subscription flow in two rows. Top row from left to right: a Git channel, manifests in a repo. The hub Subscription with a branch and path, highlighted in yellow. The Placement that picks clusters, also yellow. Bottom row from left to right: the hub sends a copy of the Subscription to each selected cluster. The app manager add-on on that cluster pulls from Git. Resources are applied and status is sent back, shown in black.](../images/openshift-application-deployment-2/1796029465217-339438542.png)

*The hub decides where. Each managed cluster pulls and applies the manifests itself.*

- **Channel:** points at the source: a Git repo, a Helm repository or an object storage bucket.
- **Subscription:** says which part of that source to deploy: branch, path, Helm chart and version.
- **Placement:** says which clusters get it.
- **Application:** groups one or more Subscriptions so the ACM console can show them as one app with a topology view.

The hub copies the Subscription to each chosen cluster. The `application-manager` add-on running there clones the repo, applies the manifests and reports back. Because each cluster pulls on its own, nothing depends on someone's laptop or an expiring login token.

---

## 3. Channels: Where the Manifests Live

Aarav kept the deployment manifests in a private GitHub repo, with one folder per app. First a token secret, then the channel.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: git-catalog-token
  namespace: catalog-ch
type: Opaque
stringData:
  user: catalog-deploy-bot
  accessToken: REPLACE_WITH_READ_ONLY_TOKEN
```

*A read only token is enough. In a real setup this secret comes from a vault, not from a file in Git.*

```yaml
apiVersion: apps.open-cluster-management.io/v1
kind: Channel
metadata:
  name: storefront-git
  namespace: catalog-ch
spec:
  type: Git
  pathname: https://github.com/example-shop/storefront-deploy.git
  secretRef:
    name: git-catalog-token
```

*Keep channels in their own namespace so many apps can share one repo connection.*

| Channel type | pathname points to | Common use |
|---|---|---|
| Git | A Git repo URL | Plain YAML or Kustomize folders |
| HelmRepo | A Helm repository URL | Vendor charts or an internal chart repo |
| ObjectBucket | An S3 compatible bucket | Air gapped sites that sync files into storage |

---

## 4. Subscriptions: What, Where and When

The cluster set binding and Placement come first. All five production clusters carry `env=prod`, so no `numberOfClusters` is set and every one of them is selected.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: prod-storefront
  namespace: catalog
spec:
  clusterSet: prod-storefront
---
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: catalog-prod
  namespace: catalog
spec:
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchLabels:
            env: prod
```

Now the Subscription that ties source and placement together.

```yaml
apiVersion: apps.open-cluster-management.io/v1
kind: Subscription
metadata:
  name: catalog-sub
  namespace: catalog
  labels:
    app: catalog
  annotations:
    apps.open-cluster-management.io/git-branch: main
    apps.open-cluster-management.io/git-path: apps/catalog/overlays/prod
    apps.open-cluster-management.io/reconcile-option: merge
spec:
  channel: catalog-ch/storefront-git
  placement:
    placementRef:
      kind: Placement
      name: catalog-prod
  timewindow:
    windowtype: active
    location: Asia/Kolkata
    daysofweek:
      - Monday
      - Tuesday
      - Wednesday
      - Thursday
    hours:
      - start: "10:00PM"
        end: "11:59PM"
```

*channel is written as namespace/name. The time window limits when changes are applied.*

| Annotation | What it controls |
|---|---|
| apps.open-cluster-management.io/git-branch | Which branch to follow |
| apps.open-cluster-management.io/git-path | Which folder inside the repo to deploy |
| apps.open-cluster-management.io/git-tag | Deploy a fixed tag instead of the branch head |
| apps.open-cluster-management.io/git-desired-commit | Pin an exact commit, handy for rollback |
| apps.open-cluster-management.io/reconcile-option | merge, mergeAndOwn or replace for existing resources |
| apps.open-cluster-management.io/reconcile-rate | How often Git is checked: low, medium, high or off |

Finally the Application, which the console uses to draw the topology.

```yaml
apiVersion: app.k8s.io/v1beta1
kind: Application
metadata:
  name: catalog
  namespace: catalog
spec:
  componentKinds:
    - group: apps.open-cluster-management.io
      kind: Subscription
  descriptor: {}
  selector:
    matchExpressions:
      - key: app
        operator: In
        values:
          - catalog
```

*It selects Subscriptions by label, which is why the Subscription carries app: catalog.*

---

## 5. Time Windows: Deploying Only When It Is Safe

The marketplace had a rule: no production changes between 9 AM and 9 PM, when most orders come in. Earlier that rule depended on people remembering it. With a time window it lives in the Subscription.

![Time window decision in two rows. Top row from left to right: a commit for catalog 4.0 is merged. The change is detected as a new commit on main. A time window check against the Asia/Kolkata clock, highlighted in yellow. Bottom row shows two outcomes side by side. Inside the window, the change is applied now, shown in black. Outside the window, the subscription waits and checks again, shown in grey.](../images/openshift-application-deployment-2/1796029465839-871191274.png)

*Merging is allowed any time. Applying only happens inside the window.*

- **windowtype: active:** changes are applied only inside the listed days and hours.
- **windowtype: blocked:** changes are applied any time except the listed days and hours, good for a sale freeze.
- **location:** an IANA time zone name. Without it, times are read as UTC, which would put a 10 PM window at 3:30 AM in India.

> **Note**
> 
> A time window controls when ACM applies changes from the source. It is not a maintenance mode for the cluster. Pods that crash still restart, and HPAs still scale, at any hour.

---

## 6. Checking a Rollout

Aarav no longer had to log in to five clusters. The hub tells the story. These outputs are from the marketplace hub on ACM 2.14; names and counts are from their setup.

```bash
oc get appsub catalog-sub -n catalog -o jsonpath='{.status.phase}{"\n"}'
oc get placementdecisions -n catalog -l cluster.open-cluster-management.io/placement=catalog-prod -o jsonpath='{range .items[*].status.decisions[*]}{.clusterName}{" "}{end}{"\n"}'
```

*appsub is the short name for ACM subscriptions, which avoids clashing with OLM operator subscriptions.*

```plaintext
Propagated
prod-hyd-1 prod-hyd-2 prod-mum-1 prod-mum-2 prod-mum-3
```

For a per cluster summary, read the SubscriptionReport that has the same name as the Subscription.

```bash
oc get subscriptionreport catalog-sub -n catalog -o yaml
```

```plaintext
apiVersion: apps.open-cluster-management.io/v1alpha1
kind: SubscriptionReport
metadata:
  name: catalog-sub
  namespace: catalog
reportType: Application
summary:
  clusters: "5"
  deployed: "5"
  failed: "0"
  inProgress: "0"
  propagationFailed: "0"
```

This output is trimmed; the full report also lists every resource the Subscription manages. Five clusters, five deployed, zero failed. In the ACM console, **Applications** shows the same data as a topology: the Subscription, the Placement, each cluster and the Deployments, Services and Routes, each with a status icon.

> 💡 **Why this beats the script**
> 
> The script pushed from one place and hoped. A Subscription is a control loop on every cluster. If someone deletes the catalog Deployment on prod-hyd-2 by mistake, the add-on puts it back on its next reconcile, and the report shows the problem on the hub.

---

## 7. Aarav's Release, Done Properly

1. **Move manifests to Git:** one Kustomize folder per app with a `prod` overlay.
2. **Create the channel once:** a read only token and one Git Channel in `catalog-ch`.
3. **Select clusters by label:** a Placement for `env=prod` instead of five names.
4. **Add the window:** active from 10 PM to midnight, Monday to Thursday, Asia/Kolkata.
5. **Release by merge:** a pull request bumps the image tag; merging is the release.
6. **Roll back by Git:** revert the commit, or set `git-desired-commit` to the last good one.

At the next sale, catalog 4.0 was merged at 9:30 PM. At 10 PM the window opened, and within six minutes the SubscriptionReport showed five deployed and zero failed. Every cluster ran the same image tag. Aarav spent release night watching a dashboard instead of typing passwords, and the support queue had no pricing complaints that week.

---

## 8. Common Myths

**✅ Pros**

- Reality: each managed cluster pulls and applies on its own, so the hub is not a single push script.
- Reality: a Placement can select many clusters, so one Subscription can reach all of them.
- Reality: time windows only gate changes from the source; workloads keep self healing.
- Reality: ACM supports both Subscriptions and Argo CD ApplicationSets with the same placements.

**❌ Cons**

- Myth: the hub pushes manifests, so a hub outage breaks running apps.
- Myth: you need one Subscription per cluster.
- Myth: outside the time window, nothing on the cluster can change.
- Myth: you must pick between ACM and Argo CD.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running oc get subscription | You may see OLM operator subscriptions, not apps | Use oc get appsub or the full resource name |
| Time window without location | Hours are read as UTC and deploys happen at odd times | Set location: Asia/Kolkata or your zone |
| Writable Git token in the channel secret | A leaked token can change production | Use a read only token or deploy key |
| Application label not on the Subscription | Console shows an empty app with no topology | Match the Application selector to Subscription labels |
| Editing resources by hand on clusters | The next reconcile undoes the change | Change Git and let the Subscription apply it |
| Using replace without thinking | Fields other tools set are wiped | Start with merge, the default |

---

## 10. Interview Questions on This Topic

Expect these when a role mentions ACM, multi-cluster OpenShift or fleet operations.

| Question | What a strong answer includes |
|---|---|
| How do you deploy one app to many clusters with ACM? | Channel, Subscription, Placement and Application, or ApplicationSet with Placement |
| Where are manifests applied? | Hub propagates the Subscription; the add-on on each cluster pulls and applies |
| How do you stop deploys during business hours? | Subscription time window, active or blocked, with a time zone |
| How do you check rollout status? | appsub status, SubscriptionReport summary, console topology |
| How do you roll back? | Revert in Git or pin git-desired-commit; the clusters follow |

#### A weak answer and a strong one

> I create the YAML on the hub and ACM copies it to all clusters.

> On the hub I define a Git Channel, a Subscription with branch and path annotations, and a Placement that selects clusters by labels like env=prod. The hub propagates the Subscription to each selected cluster, where the application manager add-on pulls from Git and applies it, so clusters converge on their own. I add a time window in Asia/Kolkata for change control and read the SubscriptionReport to confirm every cluster deployed. Rollback is a Git revert.

The strong answer names each resource, explains that clusters pull, and covers change control, status and rollback.

---

## 11. Try This Today

The upstream Open Cluster Management project includes the same Subscription engine and runs free on kind. Plan for about 40 minutes.

- **Start:** set up a hub and one managed cluster with kind and `clusteradm`, as in the last topic.
- **Install the add-on:** run `clusteradm install hub-addon --names application-manager`, then `clusteradm addon enable --names application-manager --clusters cluster1`.
- **Make a repo:** a public GitHub repo with one Deployment and one Service in a folder.
- **Deploy:** apply a Channel, a Placement and a Subscription pointing at that folder, then check `oc get appsub` or `kubectl get appsub` on the hub.
- **Watch it heal:** delete the Deployment on cluster1 and see it return after the next reconcile.

---

## 12. Key Takeaways

- ACM deploys an app defined once on the hub to every cluster a Placement selects.
- The Subscription model uses a Channel for the source, a Subscription for what and when, and an Application for the console view.
- Each managed cluster pulls and applies through the application manager add-on, so clusters self heal.
- Time windows with a time zone turn change control rules into configuration.
- SubscriptionReport and the console topology show rollout status across all clusters in one place.
- Next up is **Multi-cluster GitOps**, which does the same job with OpenShift GitOps, Argo CD ApplicationSets and ACM placements together.
