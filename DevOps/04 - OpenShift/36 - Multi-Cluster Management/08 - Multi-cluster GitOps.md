# Multi-cluster GitOps

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-multi-cluster-gitops-2

Saanvi was a platform lead for the digital lending unit of a private bank in Mumbai. The unit ran eight OpenShift clusters: three in Mumbai for production, three in Chennai for disaster recovery and two for testing. Every cluster had its own Argo CD instance, set up by a different engineer at a different time. Eight Argo CD consoles, eight sets of Applications, eight places for things to go quietly wrong.

They went wrong during the quarterly DR drill. When traffic moved to Chennai, the `lending-api` Deployment there had 2 replicas instead of 6, because someone had scaled it down months ago to save cost and never touched Git. A ConfigMap on `dr-chn-2` still pointed at a database endpoint that had been retired in August. The drill target was 30 minutes. The failover took 2 hours and 10 minutes, and the regulator facing report had to explain why.

The real problem was not Argo CD. It was that nobody could see or control all eight clusters from one place. Saanvi's team already had a Red Hat Advanced Cluster Management hub. The plan became one Argo CD on the hub, one Git repo, and ACM deciding which clusters get what. That is multi-cluster GitOps.

![Map of this topic. A black header node reads Multi-cluster GitOps and points to six parts. What it is, Git drives the fleet. Repo layout, base and overlays. GitOpsCluster, clusters into Argo CD. ApplicationSet, one template, many apps. Push or pull, who applies changes. Interview questions, what they really ask.](../images/openshift-multi-cluster-gitops-2/1796029621437-752900816.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Cluster GitOps Actually Is

> 💡 **In one line**
> 
> Multi-cluster GitOps means Git is the single source of truth for what runs on every cluster, and one control point, here OpenShift GitOps on the ACM hub with ApplicationSets and Placements, keeps all those clusters in sync with Git.

Plain GitOps works on one cluster: Argo CD watches a repo and makes the cluster match it. Multi-cluster GitOps adds two questions. *Which clusters* should get this app? And *what differs* between those clusters? ACM answers the first with Placement. Your Git layout answers the second.

Three products work together here. **Red Hat OpenShift GitOps** is the supported Argo CD operator; installing it on the hub creates a default Argo CD instance in the `openshift-gitops` namespace. **ACM** owns the cluster inventory and placement. The **GitOpsCluster** resource connects the two.

---

## 2. How the Pieces Connect

![Multi-cluster GitOps flow in two rows. Top row from left to right: a Placement picks clusters. GitOpsCluster registers them in Argo CD, highlighted in yellow. An ApplicationSet reads the placement decisions, also yellow. Bottom row from left to right: one Application per cluster with the cluster name filled in. Argo CD syncs each one from Git. Clusters match Git and drift self heals, shown in black.](../images/openshift-multi-cluster-gitops-2/1796029622713-667250996.png)

*ACM decides where. Argo CD decides how and keeps it that way.*

- **Placement:** selects managed clusters by labels, exactly as in the cluster placement topic.
- **GitOpsCluster:** takes that Placement and creates an Argo CD cluster secret for each selected cluster, so Argo CD can deploy there.
- **ApplicationSet:** an Argo CD resource with a generator and a template. The generator here reads ACM PlacementDecisions and stamps out one Argo CD Application per cluster.
- **Argo CD Application:** syncs one path in Git to one cluster and namespace, and keeps it synced.

---

## 3. Registering Clusters with GitOpsCluster

Placements only see cluster sets bound to their namespace, so the Argo CD namespace needs a binding first. Saanvi bound the `lending` cluster set, which holds the six Mumbai and Chennai clusters.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: lending
  namespace: openshift-gitops
spec:
  clusterSet: lending
---
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: lending-all
  namespace: openshift-gitops
spec:
  clusterSets:
    - lending
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchExpressions:
            - key: env
              operator: In
              values:
                - prod
                - dr
```

```yaml
apiVersion: apps.open-cluster-management.io/v1beta1
kind: GitOpsCluster
metadata:
  name: lending-gitops
  namespace: openshift-gitops
spec:
  argoServer:
    cluster: local-cluster
    argoNamespace: openshift-gitops
  placementRef:
    kind: Placement
    apiVersion: cluster.open-cluster-management.io/v1beta1
    name: lending-all
```

*local-cluster is the hub itself, where this Argo CD runs.*

Check that Argo CD now knows the clusters. Argo CD stores each cluster as a secret with a well known label. On Saanvi's hub with OpenShift GitOps 1.18 the output looked like this; names are from their setup.

```bash
oc get secrets -n openshift-gitops -l argocd.argoproj.io/secret-type=cluster
```

```plaintext
NAME                                            TYPE     DATA   AGE
dr-chn-1-application-manager-cluster-secret     Opaque   3      4m
dr-chn-2-application-manager-cluster-secret     Opaque   3      4m
dr-chn-3-application-manager-cluster-secret     Opaque   3      4m
prod-mum-1-application-manager-cluster-secret   Opaque   3      4m
prod-mum-2-application-manager-cluster-secret   Opaque   3      4m
prod-mum-3-application-manager-cluster-secret   Opaque   3      4m
```

Six clusters, six secrets. If a seventh cluster gets `env=dr` and joins the set later, its secret appears without anyone touching Argo CD.

---

## 4. ApplicationSet: One Template, Many Apps

The ApplicationSet reads PlacementDecisions through a small ConfigMap that tells Argo CD how to read them. If `acm-placement` is not already in the namespace, create it.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: acm-placement
  namespace: openshift-gitops
data:
  apiVersion: cluster.open-cluster-management.io/v1beta1
  kind: placementdecisions
  statusListKey: decisions
  matchKey: clusterName
```

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: lending-api
  namespace: openshift-gitops
spec:
  generators:
    - clusterDecisionResource:
        configMapRef: acm-placement
        labelSelector:
          matchLabels:
            cluster.open-cluster-management.io/placement: lending-all
        requeueAfterSeconds: 180
  template:
    metadata:
      name: 'lending-api-{{name}}'
    spec:
      project: lending
      source:
        repoURL: https://github.com/example-bank/lending-deploy.git
        targetRevision: main
        path: 'apps/lending-api/overlays/{{name}}'
      destination:
        server: '{{server}}'
        namespace: lending
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
        syncOptions:
          - CreateNamespace=true
```

*{{name}} and {{server}} are filled in per cluster from the decision and the matching Argo CD cluster secret.*

| Field | What it does |
|---|---|
| clusterDecisionResource | Generator that lists clusters from ACM PlacementDecisions |
| labelSelector | Picks the decisions of one Placement by its label |
| requeueAfterSeconds | How often the generator checks for new decisions |
| template.metadata.name | Must be unique per cluster, so it includes {{name}} |
| automated.prune | Deletes resources that were removed from Git |
| automated.selfHeal | Reverts manual changes on the cluster back to Git |

```bash
oc get applications.argoproj.io -n openshift-gitops
```

```plaintext
NAME                    SYNC STATUS   HEALTH STATUS
lending-api-dr-chn-1    Synced        Healthy
lending-api-dr-chn-2    Synced        Healthy
lending-api-dr-chn-3    Synced        Healthy
lending-api-prod-mum-1  Synced        Healthy
lending-api-prod-mum-2  Synced        Healthy
lending-api-prod-mum-3  Synced        Healthy
```

---

## 5. Repo Layout: What Differs Between Clusters

The template points at `overlays/{{name}}`, so each cluster gets a folder. Shared settings live once in `base`.

```plaintext
lending-deploy/
  apps/
    lending-api/
      base/
        deployment.yaml
        service.yaml
        configmap.yaml
        kustomization.yaml
      overlays/
        prod-mum-1/kustomization.yaml
        prod-mum-2/kustomization.yaml
        prod-mum-3/kustomization.yaml
        dr-chn-1/kustomization.yaml
        dr-chn-2/kustomization.yaml
        dr-chn-3/kustomization.yaml
```

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
replicas:
  - name: lending-api
    count: 6
images:
  - name: lending-api
    newName: quay.io/example-bank/lending-api
    newTag: "5.2.1"
```

*The overlay for dr-chn-2. It is identical to the Mumbai overlays, which is exactly the point.*

> **Note**
> 
> Keep overlays small. If an overlay grows past a few lines, ask whether the difference is real. The Chennai replica count of 2 was never a real requirement, it was an accident that Git would have caught.

---

## 6. Push Model or Pull Model

ACM supports two ways for Argo CD to reach the clusters.

![Push and pull models in two rows. Top row, push model, from left to right: Argo CD runs on the hub. The hub calls each cluster API and applies manifests. The hub needs access to every cluster, highlighted in yellow. Bottom row, pull model, from left to right: the Application is sent to the cluster as a ManifestWork. Argo CD running locally on that cluster syncs from Git. Status is reported back to the hub, shown in black.](../images/openshift-multi-cluster-gitops-2/1796029623651-170196921.png)

*Push keeps one Argo CD. Pull spreads the work and removes the need for the hub to reach every API server.*

|  | Push model | Pull model |
|---|---|---|
| Where Argo CD runs | Only on the hub | On every managed cluster, plus the hub |
| Network need | Hub reaches each cluster API | Each cluster reaches Git; hub uses the ACM agent channel |
| Credentials | Cluster secrets on the hub | No managed cluster credentials in hub Argo CD |
| Scale | One controller does all the work | Work is spread over many controllers |
| Status view | Hub Argo CD UI | Aggregated back to the hub through ACM |

To use the pull model, OpenShift GitOps must run on each managed cluster, and the ApplicationSet template gets these additions:

```yaml
template:
  metadata:
    name: 'lending-api-{{name}}'
    labels:
      apps.open-cluster-management.io/pull-to-ocm-managed-cluster: 'true'
    annotations:
      argocd.argoproj.io/skip-reconcile: 'true'
      apps.open-cluster-management.io/ocm-managed-cluster: '{{name}}'
      apps.open-cluster-management.io/ocm-managed-cluster-app-namespace: openshift-gitops
  spec:
    destination:
      server: https://kubernetes.default.svc
      namespace: lending
```

*skip-reconcile stops the hub Argo CD from syncing it; ACM ships it to the named cluster instead.*

> 💡 **Choosing**
> 
> Start with push when the hub can reach every cluster and the fleet is small. Move to pull when clusters sit behind firewalls, when security does not want cluster credentials on the hub, or when one Argo CD struggles with hundreds of Applications.

---

## 7. Saanvi's Fleet, Done Properly

1. **One repo:** every lending app moved to `lending-deploy` with base and one overlay per cluster.
2. **One Argo CD:** OpenShift GitOps on the hub in push mode, since all six clusters were reachable.
3. **Clusters by label:** a Placement for `env` in prod or dr, wired in with a GitOpsCluster.
4. **Apps by template:** one ApplicationSet per app with `prune` and `selfHeal` on.
5. **Guard rails:** an Argo CD AppProject named `lending` that only allows the `lending` namespace.
6. **Retire the old:** remove the eight per cluster Argo CD instances once every Application showed Synced.

A month later, a tired engineer scaled `lending-api` on `dr-chn-1` down to 2 replicas by hand, out of old habit. Argo CD marked the app OutOfSync and self heal put it back to 6 within seconds. At the next DR drill, traffic moved to Chennai in 18 minutes, well inside the 30 minute target, and the report to leadership was one page long.

---

## 8. Common Myths

**✅ Pros**

- Reality: ApplicationSet with a placement generator gives one Application per cluster from one template.
- Reality: ACM picks the clusters and Argo CD syncs them; each does what it is good at.
- Reality: selfHeal reverts manual edits, so drift does not survive.
- Reality: the pull model avoids storing managed cluster credentials in the hub Argo CD.

**❌ Cons**

- Myth: you need a separate Argo CD Application written by hand for every cluster.
- Myth: ACM and Argo CD compete, so you must pick one.
- Myth: GitOps only matters when you deploy, not between deploys.
- Myth: multi-cluster GitOps always means the hub holds admin access to every cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No binding in openshift-gitops | Placement is empty, GitOpsCluster registers nothing | Bind the cluster set into the Argo CD namespace |
| Template name without {{name}} | Applications collide and only one cluster deploys | Always include {{name}} in the template name |
| selfHeal turned off | Manual edits drift for months unnoticed | Enable selfHeal for production apps |
| Huge overlays per cluster | Clusters drift apart inside Git | Keep differences small and intentional |
| Everything in the default project | Any app can deploy anywhere | Use AppProjects with allowed destinations |
| prune on without review | A bad merge deletes live resources | Protect main with reviews and required checks |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews for multi-cluster OpenShift often spend ten minutes here.

| Question | What a strong answer includes |
|---|---|
| How do you deploy one app to 20 clusters with GitOps? | ApplicationSet with a placement generator, one template, overlays per cluster |
| How does Argo CD learn about ACM clusters? | GitOpsCluster creates Argo CD cluster secrets from a Placement |
| Push vs pull model? | Hub reaches all APIs vs local Argo CD per cluster with status back to hub |
| How do you stop drift? | Automated sync with selfHeal and prune, plus no manual access in prod |
| How do you add a new cluster? | Import it, label it, add it to the set; placement and ApplicationSet do the rest |

#### A weak answer and a strong one

> I would install Argo CD on each cluster and point them all at the same Git repo.

> I would run OpenShift GitOps on the ACM hub, register clusters with a GitOpsCluster backed by a Placement, and write one ApplicationSet per app using the clusterDecisionResource generator, so each selected cluster gets its own Application. Git holds a base and small per cluster overlays, and automated sync with selfHeal removes drift. If the hub cannot reach the clusters, I switch to the pull model. In my last team this cut a DR failover from two hours to under twenty minutes.

The strong answer covers where clusters come from, how apps are generated, how drift is handled and when to change the model.

---

## 11. Try This Today

You can practise the ApplicationSet half for free on a kind cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name gitops`.
- **Install Argo CD:** `kubectl create namespace argocd`, then `kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml`.
- **Make a repo:** a public GitHub repo with a base and two overlays named `team-a` and `team-b` with different replica counts.
- **Generate apps:** write an ApplicationSet with a `list` generator for the two overlays, each going to its own namespace on the same cluster.
- **Test self heal:** scale one Deployment by hand and watch Argo CD put it back. Then swap the list generator for `clusterDecisionResource` in your notes, which is the only change on an ACM hub.

---

## 12. Key Takeaways

- Multi-cluster GitOps keeps every cluster matched to Git from one control point.
- Placement picks clusters, GitOpsCluster registers them in Argo CD, and ApplicationSet stamps out one Application per cluster.
- A base plus small per cluster overlays keeps differences visible and intentional.
- Automated sync with selfHeal and prune stops drift between deploys, not just during them.
- The push model uses one hub Argo CD; the pull model runs Argo CD on each cluster with status sent back to the hub.
- Next up is **Governance**, which uses the same hub and placements to enforce security and configuration policies across every cluster.
