# Multi-cluster GitOps

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-multi-cluster-gitops

Kartik was a platform engineer at a logistics company in Gurugram. The shipment API, which creates parcel labels through a partner courier's API, ran on six OpenShift clusters: two production clusters in Mumbai, two in Hyderabad, one staging and one dev. Each cluster had its own Argo CD, and each Argo CD pointed at its own copy of the manifests.

One Monday the courier partner asked everyone to drop their request rate from 500 to 200 calls a minute. Kartik logged in to each cluster, edited the ConfigMap in six repo folders, and synced six Argo CD consoles. It took three hours. One folder was missed: prod-hyderabad-2 kept sending 500 calls a minute for nine days. The partner finally blocked the API key, and for four hours no labels could be printed in the Hyderabad region. About 11,000 parcels went out a day late.

Nothing was wrong with GitOps on any single cluster. The problem was six separate GitOps setups pretending to be one platform. This lesson is about running a fleet of clusters from one repository and one control point.

![Map of this topic. A black header node reads Multi-cluster GitOps and points to six parts. What it is, one repo, many clusters. ApplicationSet, one app per cluster. Hub or per cluster, where Argo CD runs. Safe rollouts, dev, staging, then prod. Registering clusters, labelled cluster secrets. Interview questions, what they really ask.](../images/openshift-multi-cluster-gitops/1796031973434-465647597.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-cluster GitOps Actually Is

> 💡 **In one line**
> 
> Multi-cluster GitOps means one Git repository describes what runs on every cluster, and Argo CD generates and syncs one Application per cluster from it, so a single commit reaches the whole fleet in a controlled way.

Single cluster GitOps answers one question: does this cluster match Git? Multi-cluster GitOps adds two more. *Which clusters* should get this app? And *what is different* between them, such as replica counts, regions or hostnames?

In OpenShift GitOps, the Red Hat supported build of Argo CD, the answers come from three things you already know: cluster secrets that tell Argo CD how to reach each cluster, labels on those secrets, and an **ApplicationSet** that turns labels into Applications. Red Hat Advanced Cluster Management (ACM) can automate the first part for large fleets, but the core pattern works with plain Argo CD.

---

## 2. Two Shapes: Hub or Argo CD per Cluster

The first design choice is where Argo CD runs. In a **hub and spoke** setup, one Argo CD on a management cluster pushes to the API servers of every other cluster. In a **per cluster** setup, every cluster runs its own Argo CD that pulls from the same Git repository.

![Hub and spoke layout. The Git repository fleet-config on main feeds the hub Argo CD in the openshift-gitops namespace, shown in black. The hub deploys to prod-mumbai and prod-hyderabad, both reached through their API on port 6443 and shown in yellow, and to staging and dev, which follow the same pattern.](../images/openshift-multi-cluster-gitops/1796031974725-557720590.png)

*One Argo CD, one repository, many clusters reached through their API servers.*

|  | Hub and spoke | Argo CD per cluster |
|---|---|---|
| Where Argo CD runs | One management cluster | Every cluster |
| Network need | Hub must reach each API on 6443 | Each cluster reaches Git only |
| One view of the fleet | Yes, in one console | No, unless ACM or dashboards add it |
| Blast radius if Argo CD breaks | Deploys stop everywhere | Only that cluster is affected |
| Credentials stored | Hub holds a token for every cluster | Each cluster holds only its own |
| Good fit | Up to a few dozen clusters in one network | Air gapped or strictly separated sites |

Kartik's six clusters sat in one cloud account with private network links, so a hub fitted well. Many teams mix both: a hub for application delivery, plus a small Argo CD on each cluster for its own platform add ons.

---

## 3. Registering Clusters With Argo CD

Argo CD stores each target cluster as a Kubernetes Secret in its own namespace with the label `argocd.argoproj.io/secret-type: cluster`. The quick way to create one is the CLI. First log in to the target cluster with `oc login`, rename the long OpenShift context to something short, then add it from the machine where you are logged in to the hub Argo CD.

```bash
oc config rename-context "$(oc config current-context)" prod-hyderabad
argocd cluster add prod-hyderabad --name prod-hyderabad --label env=prod --label region=hyderabad
```

*Registers the cluster with two labels the ApplicationSet will use later.*

```plaintext
WARNING: This will create a service account `argocd-manager` on the cluster referenced by context `prod-hyderabad` with full cluster level privileges. Do you want to continue [y/N]? y
INFO[0002] ServiceAccount "argocd-manager" created in namespace "kube-system"
INFO[0002] ClusterRole "argocd-manager-role" created
INFO[0002] ClusterRoleBinding "argocd-manager-role-binding" created
INFO[0007] Created bearer token secret for ServiceAccount "argocd-manager"
Cluster 'https://api.prod-hyd.example.in:6443' added
```

Read that warning carefully. By default the service account gets cluster wide admin rights, so the hub becomes a very valuable target. For production, many teams create a narrower service account themselves and register the cluster declaratively instead:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: prod-hyderabad
  namespace: openshift-gitops
  labels:
    argocd.argoproj.io/secret-type: cluster
    env: prod
    region: hyderabad
type: Opaque
stringData:
  name: prod-hyderabad
  server: https://api.prod-hyd.example.in:6443
  config: |
    {
      "bearerToken": "<service-account-token>",
      "tlsClientConfig": {
        "caData": "<base64-ca-certificate>"
      }
    }
```

*A declarative cluster secret. Never commit the real token to Git in plain text; use Sealed Secrets, External Secrets or Vault.*

```bash
argocd cluster list
```

```plaintext
SERVER                                   NAME              VERSION  STATUS      MESSAGE  PROJECT
https://api.prod-mum.example.in:6443     prod-mumbai       1.33     Successful
https://api.prod-hyd.example.in:6443     prod-hyderabad    1.33     Successful
https://api.staging.example.in:6443      staging           1.33     Successful
https://kubernetes.default.svc           in-cluster        1.33     Successful
```

This output is from Kartik's hub after registering a few clusters; your server names and Kubernetes versions will differ. A cluster shows a version and `Successful` only after Argo CD has connected to it, usually once an app targets it.

---

## 4. One ApplicationSet, Every Cluster

An ApplicationSet has a **generator** that produces a list of parameters and a **template** that becomes one Application per item. The **cluster generator** reads the cluster secrets and keeps only those whose labels match.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: shipment-api
  namespace: openshift-gitops
spec:
  goTemplate: true
  goTemplateOptions: ["missingkey=error"]
  generators:
    - clusters:
        selector:
          matchLabels:
            env: prod
  template:
    metadata:
      name: "shipment-api-{{.name}}"
      labels:
        region: "{{.metadata.labels.region}}"
    spec:
      project: default
      source:
        repoURL: https://github.com/example-org/fleet-config.git
        targetRevision: main
        path: "apps/shipment-api/clusters/{{.name}}"
      destination:
        server: "{{.server}}"
        namespace: shipment
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
        syncOptions:
          - CreateNamespace=true
```

*One ApplicationSet for every production cluster.*

- **goTemplate:** switches to Go templates; `missingkey=error` fails loudly if a label is missing instead of producing an empty value.
- **{{.name}} and {{.server}}:** come from each matching cluster secret.
- **{{.metadata.labels.region}}:** reads any label you put on the secret.
- **path:** points each cluster at its own small overlay folder.

![ApplicationSet flow in two rows. First row: cluster secrets labelled env=prod feed the cluster generator, which matches the labels, in yellow. The generator feeds the template, which fills in name and server, also yellow. Second row: one Application per matched cluster. Each app syncs its own Git folder. The fleet matches Git and new clusters join automatically, shown in black.](../images/openshift-multi-cluster-gitops/1796031976017-289004050.png)

*Labels decide which clusters get the app. The template decides what each Application looks like.*

```bash
oc get applications.argoproj.io -n openshift-gitops -l region=hyderabad
```

```plaintext
NAME                            SYNC STATUS   HEALTH STATUS
shipment-api-prod-hyderabad     Synced        Healthy
shipment-api-prod-hyderabad-2   Synced        Healthy
```

When a new production cluster is registered with `env=prod`, the ApplicationSet creates its Application on the next reconcile. Nobody edits the ApplicationSet.

---

## 5. Repo Layout for a Fleet

Put everything that is the same in `base` and keep each cluster folder tiny. The rate limit change that cost Kartik nine days becomes one line in the base ConfigMap.

```plaintext
fleet-config/
  apps/
    shipment-api/
      base/
        deployment.yaml
        service.yaml
        kustomization.yaml
      clusters/
        prod-mumbai/kustomization.yaml
        prod-mumbai-2/kustomization.yaml
        prod-hyderabad/kustomization.yaml
        prod-hyderabad-2/kustomization.yaml
        staging/kustomization.yaml
        dev/kustomization.yaml
```

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
replicas:
  - name: shipment-api
    count: 6
configMapGenerator:
  - name: shipment-api-config
    behavior: merge
    literals:
      - REGION=hyderabad
```

*clusters/prod-hyderabad/kustomization.yaml. Only replicas and region differ; the partner rate limit lives once in base.*

> **Note**
> 
> If a cluster folder grows past a dozen lines, stop and ask whether the difference is real. Most long overlays hide accidents, not requirements.

---

## 6. Rolling Out Safely Across the Fleet

One commit reaching six clusters at once is powerful and dangerous. A bad change now breaks the whole fleet in three minutes. Teams usually control the order in one of these ways.

| Method | How it works | Trade off |
|---|---|---|
| Promote through Git | Change dev folder, then staging, then prod folders in separate pull requests | Simple and visible, but more pull requests |
| Pin targetRevision per environment | Prod clusters follow a release tag, dev follows main | Clean releases, tags must be managed |
| Progressive sync | ApplicationSet RollingSync strategy syncs labelled groups in steps | Must be enabled on the ApplicationSet controller first |
| Sync windows | AppProject windows block syncs at set hours | Good for freeze periods, not for ordering |

> 💡 **A useful rule**
> 
> Treat clusters like servers in a load balancer. Never change all of them in the same minute. One canary cluster first, watch it for a while, then the rest.

---

## 7. Kartik's Fleet, Done Properly

Kartik's team moved to one hub over two weeks. This is the order they followed.

1. **Pick the hub:** install the OpenShift GitOps operator on a small management cluster and use its `openshift-gitops` instance.
2. **Register clusters:** add all six with labels `env` and `region`, using a narrow service account for production.
3. **Merge the repos:** move six copies of manifests into one `base` and six tiny cluster folders.
4. **Create ApplicationSets:** one for prod clusters and one for staging and dev, each pointing at `clusters/{{.name}}`.
5. **Retire the old Argo CDs:** delete the per cluster Applications without cascade so running workloads stay, then let the hub adopt them.
6. **Define rollout order:** dev and staging follow `main`, prod follows a release tag promoted by pull request.

A month later the courier partner changed its limit again. Kartik edited one line in `base`, merged it to main, watched staging for an hour, then moved the prod tag. All four production clusters picked it up within ten minutes, and `oc get applications.argoproj.io` showed every one of them Synced.

---

## 8. Common Myths

**✅ Pros**

- Reality: a hub gives one view, but each cluster still needs its own small overlay.
- Reality: ApplicationSets add clusters automatically when labels match.
- Reality: the hub holds credentials for every cluster, so it needs the strongest protection.
- Reality: rollout order is a design decision you make through Git, tags or progressive sync.

**❌ Cons**

- Myth: multi-cluster means every cluster must be identical.
- Myth: every new cluster needs a new Application written by hand.
- Myth: the hub cluster is just another cluster.
- Myth: Argo CD deploys to clusters in a safe order by default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying full manifests per cluster | One folder gets missed, like Kartik's | Shared base plus tiny cluster overlays |
| Keeping the default cluster admin token | A hub breach owns every cluster | Use a scoped service account per cluster |
| Committing cluster secrets in plain text | Tokens leak to anyone with repo access | Use Sealed Secrets, External Secrets or Vault |
| Same Application name on every cluster | Apps overwrite each other on the hub | Include {{.name}} in the template name |
| Prod and dev following the same branch | A bad commit hits production at once | Promote with folders, tags or progressive sync |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews often ask how you would manage ten or fifty clusters, not just one.

| Question | What a strong answer includes |
|---|---|
| How does Argo CD know about other clusters? | Cluster secrets with the secret-type label, server URL and credentials |
| Hub and spoke vs Argo CD per cluster? | Single view versus blast radius, network reach, credential risk |
| What is the cluster generator? | ApplicationSet generator that matches cluster secret labels and fills name and server |
| How do you avoid breaking all clusters at once? | Promotion through Git, release tags, canary cluster, progressive sync |
| How do you handle per cluster differences? | Kustomize base and overlays, labels as template parameters |

#### A weak answer and a strong one

> I would install Argo CD on every cluster and point them all at Git.

> It depends on network and risk. For clusters in one network I would run a hub Argo CD with labelled cluster secrets and an ApplicationSet cluster generator, so a new cluster with env=prod gets its apps automatically. Each cluster gets a tiny Kustomize overlay, prod follows a release tag, and one canary cluster goes first. In my last role this cut a six cluster config change from three hours to one pull request.

The strong answer names a trade off, shows the mechanism, handles differences and rollout order, and gives a measurable result.

---

## 11. Try This Today

You can practise the whole pattern on a laptop for free in about 45 minutes.

- **Create clusters:** start two local clusters with kind, named `east` and `west`, or use OpenShift Local for one of them.
- **Install Argo CD:** install upstream Argo CD on `east` as your hub and log in with the `argocd` CLI.
- **Register:** run `argocd cluster add kind-west --name west --label env=prod`. With kind, the API address in your kubeconfig may need changing to one the hub can reach.
- **Generate:** apply an ApplicationSet with a cluster generator on `env: prod` that deploys a public sample app.
- **Watch it scale:** create a third kind cluster, register it with the same `env=prod` label, and see a second Application appear without touching the ApplicationSet.

---

## 12. Key Takeaways

- Multi-cluster GitOps is one repository and one pattern for the whole fleet, not many separate setups.
- Argo CD reaches other clusters through labelled cluster secrets; protect the hub and scope its tokens.
- An ApplicationSet cluster generator creates one Application per matching cluster and picks up new clusters automatically.
- Keep a shared base and tiny per cluster overlays so a change happens in one place.
- Control rollout order with Git promotion, release tags or progressive sync, and start with a canary cluster.
- Next up is **OpenShift Serverless**, which shows how OpenShift runs apps that scale to zero and wake up on demand using Knative.
