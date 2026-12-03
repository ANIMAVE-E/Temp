# Cluster placement

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-placement

Charvi was a platform engineer at an insurance company in Pune. The team ran nine OpenShift clusters under one Red Hat Advanced Cluster Management hub: four production clusters in Mumbai, two in Hyderabad for disaster recovery, and three for development and testing. Every app team that wanted to run on more than one cluster sent Charvi a ticket with a list of cluster names, and Charvi copied those names into the deployment config by hand.

It worked until it did not. In March, the team retired `prod-mum-2` and built `prod-mum-5` to replace it. Eleven apps still pointed at the old name. Their deployments sat in an error state for two days, and the claims service, which handled about 18,000 claim uploads a day, quietly ran on one cluster instead of two. Nobody noticed until a node pool upgrade on the remaining cluster caused 25 minutes of failed uploads on a Monday morning.

In the post incident review, Charvi wrote one sentence on the whiteboard: "We describe clusters by name, but we choose them by what they are." The fix was to stop listing names and let ACM pick clusters from rules. That feature is called cluster placement.

![Map of this topic. A black header node reads Cluster placement and points to six parts. What placement is, labels in and clusters out. Cluster sets, who may use which clusters. Predicates, labels and claims. Prioritizers, scores and weights. Taints and tolerations, skip sick clusters. Interview questions, what they really ask.](../images/openshift-cluster-placement/1796029311098-598265909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Placement Actually Is

> 💡 **In one line**
> 
> Cluster placement is the ACM feature where a Placement resource on the hub describes the kind of clusters you want, and a controller keeps turning that description into a live list of matching managed cluster names, called a PlacementDecision.

Think of it as the Kubernetes scheduler, one level up. The pod scheduler picks a node for a pod. The placement controller picks managed clusters for anything that needs a target list: governance policies, Subscription based apps, and Argo CD ApplicationSets.

Placement lives in the API group `cluster.open-cluster-management.io` at version `v1beta1`. It comes from the upstream Open Cluster Management project, which ACM is built on. The older `PlacementRule` kind from `apps.open-cluster-management.io` is deprecated, so new work should always use `Placement`.

The key word is *live*. When a new cluster gets the right labels, it joins the decision. When a cluster loses them, or becomes unreachable, it leaves. Nothing that depends on the placement needs to be edited.

---

## 2. Cluster Sets and Bindings: Who May Place Where

A Placement cannot pick from every cluster on the hub. It can only see clusters that belong to a **ManagedClusterSet** bound to the Placement's own namespace through a **ManagedClusterSetBinding**. This is the security boundary that stops a dev team from placing their app onto production by accident.

#### Create a cluster set and add clusters

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSet
metadata:
  name: prod-india
spec:
  clusterSelector:
    selectorType: ExclusiveClusterSetLabel
```

*With ExclusiveClusterSetLabel, membership comes from one label on each cluster, so a cluster belongs to exactly one set.*

```bash
oc apply -f prod-india-set.yaml
for c in prod-mum-1 prod-mum-3 prod-mum-4 prod-mum-5 prod-hyd-1 prod-hyd-2; do
  oc label managedcluster "$c" cluster.open-cluster-management.io/clusterset=prod-india --overwrite
done
```

*Adding a cluster to a set is a label. The person running this needs permission on the managedclustersets/join subresource.*

#### Bind the set to the app namespace

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: prod-india
  namespace: claims
spec:
  clusterSet: prod-india
```

*The binding name must match the cluster set name. Creating it needs the managedclustersets/bind permission.*

Now any Placement in the `claims` namespace can choose from the six production clusters, and nothing else. ACM also ships a `global` set that holds every cluster, which admins use for hub wide policies. App namespaces should not get a binding to it.

---

## 3. Writing Your First Placement

First look at what labels the clusters carry. Charvi's team agreed on two of their own: `env` and `site`. The output below is from Charvi's hub running ACM 2.14 on OpenShift 4.19; cluster names and URLs are from their setup.

```bash
oc get managedclusters -L env,site
```

```plaintext
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                          JOINED   AVAILABLE   AGE    ENV    SITE
local-cluster   true           https://api.acm-hub.corp.example:6443         True     True        410d   hub    mumbai
prod-hyd-1      true           https://api.prod-hyd-1.corp.example:6443      True     True        233d   prod   hyderabad
prod-hyd-2      true           https://api.prod-hyd-2.corp.example:6443      True     True        233d   prod   hyderabad
prod-mum-1      true           https://api.prod-mum-1.corp.example:6443      True     True        388d   prod   mumbai
prod-mum-3      true           https://api.prod-mum-3.corp.example:6443      True     True        301d   prod   mumbai
prod-mum-4      true           https://api.prod-mum-4.corp.example:6443      True     True        301d   prod   mumbai
prod-mum-5      true           https://api.prod-mum-5.corp.example:6443      True     True        12d    prod   mumbai
```

The claims team wanted two production clusters in Mumbai, preferably the ones with the most spare CPU. Here is that wish as a Placement.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: claims-prod
  namespace: claims
spec:
  clusterSets:
    - prod-india
  numberOfClusters: 2
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchLabels:
            env: prod
            site: mumbai
        claimSelector:
          matchExpressions:
            - key: platform.open-cluster-management.io
              operator: In
              values:
                - AWS
  prioritizerPolicy:
    mode: Additive
    configurations:
      - scoreCoordinate:
          type: BuiltIn
          builtIn: ResourceAllocatableCPU
        weight: 2
  tolerations:
    - key: cluster.open-cluster-management.io/unreachable
      operator: Exists
      tolerationSeconds: 300
```

*One Placement replaces a hand written list of cluster names.*

- **clusterSets:** limits the search to these bound sets. Leave it out and every set bound to the namespace counts.
- **numberOfClusters:** how many clusters to pick. Leave it out and every matching cluster is selected.
- **predicates:** hard filters. Inside one `requiredClusterSelector` the label selector and claim selector are combined with AND. Several predicates in the list are combined with OR.
- **claimSelector:** matches *ClusterClaims*, facts each cluster reports about itself, such as platform, region and Kubernetes version.
- **prioritizerPolicy:** how to rank the clusters that pass the filters.
- **tolerations:** which cluster taints this Placement is willing to accept, and for how long.

---

## 4. How the Placement Controller Decides

Every Placement goes through the same pipeline, much like a pod in the scheduler: filter first, then score, then pick.

![Placement pipeline in two rows. Top row from left to right: bound sets, the allowed clusters. Filter, using predicates and taints, highlighted in yellow. Score, each score times its weight, also yellow. Bottom row from left to right: pick the top N, set by numberOfClusters. Decision, the list of cluster names, shown in black. Consumers such as policies and apps read that list.](../images/openshift-cluster-placement/1796029311859-943258033.png)

*Filters decide who is allowed. Prioritizers decide who wins when there are more candidates than needed.*

Each prioritizer gives every cluster a score between -100 and 100. The controller multiplies each score by its weight, adds them up, and takes the highest totals. These are the built in prioritizers:

| Prioritizer | Higher score goes to | Good for |
|---|---|---|
| Balance | Clusters already chosen by fewer placements | Spreading many apps across the fleet |
| Steady | Clusters already in this placement's decision | Avoiding needless moves when clusters change |
| ResourceAllocatableCPU | Clusters with more allocatable CPU | CPU heavy services |
| ResourceAllocatableMemory | Clusters with more allocatable memory | Caches and JVM heavy apps |
| AddOn | Clusters scored by an AddOnPlacementScore | Custom scores such as cost or latency |

In `Additive` mode, Balance and Steady stay on with weight 1, and your list is added on top. In `Exact` mode only the prioritizers you list are used. Charvi kept Additive, because Steady stops the decision from flipping between clusters every time CPU numbers move a little.

> **Note**
> 
> Allocatable CPU is what the nodes offer to pods, not what is free right now. It tells you which cluster is bigger, not which one is idle. For real load based scoring, teams publish their own numbers with an AddOnPlacementScore.

---

## 5. Reading the Decision

Once the Placement is applied, check whether it found enough clusters.

```bash
oc get placement -n claims
```

```plaintext
NAME          SUCCEEDED   REASON                  SELECTEDCLUSTERS
claims-prod   True        AllDecisionsScheduled   2
```

The real answer lives in the PlacementDecision objects, which carry a label naming their Placement.

```bash
oc get placementdecisions -n claims \
  -l cluster.open-cluster-management.io/placement=claims-prod \
  -o jsonpath='{range .items[*].status.decisions[*]}{.clusterName}{"\n"}{end}'
```

```plaintext
prod-mum-5
prod-mum-1
```

The two largest Mumbai clusters on AWS won. If only one cluster had matched, `SUCCEEDED` would show `False` with the reason `NotAllDecisionsScheduled`, and the decision would still hold that one cluster. A Placement never invents clusters to reach the number you asked for.

Nothing gets deployed by the Placement itself. A Policy points at it through a `PlacementBinding`, a Subscription points at it through `placementRef`, and an ApplicationSet reads its decisions through the `clusterDecisionResource` generator. The next two topics show those in action.

---

## 6. Taints and Tolerations for Sick Clusters

Managed clusters can carry taints, just like nodes. The hub adds two on its own: `cluster.open-cluster-management.io/unavailable` when a cluster reports it is not healthy, and `cluster.open-cluster-management.io/unreachable` when its agent stops renewing its lease with the hub. Both use the `NoSelect` effect, so placements skip those clusters unless they tolerate the taint.

```bash
oc get managedcluster prod-mum-1 -o jsonpath='{.spec.taints}{"\n"}'
```

```plaintext
[{"effect":"NoSelect","key":"cluster.open-cluster-management.io/unreachable","timeAdded":"2026-11-21T08:42:10Z"}]
```

![What happens when a cluster goes dark, in two rows. Top row from left to right: the cluster goes dark because its lease is not renewed. The hub taints it as unreachable, highlighted in yellow. A grace period of 300 seconds runs, also yellow. Bottom row from left to right: the placement re runs and the cluster is dropped. The next best cluster joins. Workloads follow the new decision, shown in black.](../images/openshift-cluster-placement/1796029312560-31817719.png)

*A short toleration rides out network blips. After the window, the placement moves on.*

Charvi's toleration of 300 seconds means a two minute network blip between the hub and Mumbai does not trigger a move. If the cluster stays unreachable for more than five minutes, the placement drops it and picks `prod-mum-4` instead. Without any toleration, the swap happens as soon as the taint appears.

| Taint effect | What it does to placements that do not tolerate it |
|---|---|
| NoSelect | Cluster cannot be selected, and is removed if already selected |
| NoSelectIfNew | Cluster stays if already selected, but is never newly selected |
| PreferNoSelect | Cluster is avoided when possible, but can still be selected |

> 💡 **Why this matters**
> 
> Placement is not a one time lookup. It is a control loop. Labels, cluster sets, taints and scores can all change, and the decision follows them. That is exactly what Charvi's hand written lists could never do.

---

## 7. Charvi's Rollout, Done Properly

1. **Agree on labels:** every cluster gets `env` and `site` when it is imported, written into the import runbook.
2. **Group by trust:** create `prod-india` and `nonprod` cluster sets and label each cluster into one.
3. **Bind per team:** the claims namespace gets a binding to `prod-india`; dev namespaces only get `nonprod`.
4. **Replace names with rules:** each app's list of cluster names becomes a Placement with predicates and `numberOfClusters`.
5. **Add tolerations on purpose:** 300 seconds for unreachable on production placements, none on dev.
6. **Alert on gaps:** page when any production Placement shows `SUCCEEDED` as `False`.

In September the team retired `prod-mum-1`. Charvi labelled the new `prod-mum-6` with `env=prod` and `site=mumbai`, added it to `prod-india`, then detached the old cluster. Within a minute every placement that had used the old cluster listed the new one. The claims service stayed on two clusters the whole time, and nobody opened a single ticket.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Placement only sees clusters in sets bound to its namespace.
- Reality: the decision is recalculated whenever labels, sets, taints or scores change.
- Reality: a Placement only produces a list; policies and apps do the deploying.
- Reality: allocatable CPU measures cluster size, not current free capacity.

**❌ Cons**

- Myth: a Placement can pick any cluster the hub manages.
- Myth: placement runs once at creation, like a lookup.
- Myth: creating a Placement deploys something to the clusters.
- Myth: ResourceAllocatableCPU always picks the least busy cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the ManagedClusterSetBinding | Placement shows no clusters with reason NoManagedClusterSetBindings | Bind the set into the Placement's namespace first |
| Binding the global set to app namespaces | Dev apps can land on production clusters | Bind narrow sets per team or environment |
| Using PlacementRule in new work | Deprecated API with fewer features | Use Placement from cluster.open-cluster-management.io |
| No numberOfClusters on a large set | App lands on every matching cluster | Set the count you actually want |
| Tolerating unreachable forever | A dead cluster stays in the decision | Use tolerationSeconds, for example 300 |
| Labels that nobody owns | New clusters miss labels and never get apps | Make labels part of the cluster import runbook |

---

## 10. Interview Questions on This Topic

Placement questions come up in platform and OpenShift admin interviews whenever ACM is on the job description.

| Question | What a strong answer includes |
|---|---|
| What is a Placement in ACM? | Hub resource that selects managed clusters by rules and writes PlacementDecisions |
| Why does my Placement select nothing? | Missing ManagedClusterSetBinding, empty set, predicates too strict, or taints |
| Placement vs PlacementRule? | PlacementRule is deprecated; Placement adds cluster sets, prioritizers and tolerations |
| How are clusters ranked? | Prioritizers score from -100 to 100, multiplied by weight, Additive or Exact mode |
| What happens when a cluster goes down? | Hub adds the unreachable taint, placement drops it after any toleration window |

#### A weak answer and a strong one

> Placement is where you write which clusters your app should go to.

> A Placement is a hub resource that selects managed clusters from cluster sets bound to its namespace. It filters with label and claim predicates, ranks with prioritizers like Steady and ResourceAllocatableCPU, honours taints such as unreachable, and writes the result to PlacementDecisions that policies and ApplicationSets consume. At my last job we replaced hard coded cluster lists with placements, so retiring a cluster became a labelling task.

The strong answer explains the inputs, the ranking and the output, then shows it was used to solve a real operational problem.

---

## 11. Try This Today

You can practise placement for free on your laptop with the upstream Open Cluster Management project, which uses the same Placement API as ACM. It takes about 30 minutes.

- **Create clusters:** with kind: `kind create cluster --name hub`, then `cluster1` and `cluster2` the same way.
- **Set up OCM:** install `clusteradm`, run `clusteradm init --wait` on the hub, then `clusteradm join` with the command it prints, and `clusteradm accept --clusters cluster1,cluster2`.
- **Bind a set:** run `clusteradm clusterset bind default --namespace default` on the hub.
- **Label and place:** label `cluster1` with `env=prod`, apply a Placement with that predicate, and read its PlacementDecision.
- **Break it:** remove the label and watch the decision change within seconds.

---

## 12. Key Takeaways

- A Placement describes the clusters you want; the controller keeps a PlacementDecision with their names up to date.
- Placements only see clusters in ManagedClusterSets bound to their namespace, which keeps teams in their lane.
- Predicates filter by labels and claims; prioritizers rank with weights in Additive or Exact mode.
- The hub taints unreachable and unavailable clusters, and tolerationSeconds sets how long a placement waits.
- Placements decide where; policies, Subscriptions and ApplicationSets do the actual work.
- Next up is **Application deployment**, which uses these placements to roll one app out to many clusters from a single definition on the hub.
