# OpenShift GitOps

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-gitops

Vanya was an SRE at a stock broking app in Mumbai that ran its trading backend on four OpenShift clusters: dev, staging, and two production clusters in Mumbai and Hyderabad. Before a regulator review, the internal audit team asked a simple question: who changed production in the last six weeks, and why? Vanya pulled the API audit logs and found 11 changes made with `oc edit` and `oc apply` from laptops. None of them were linked to a ticket or a pull request.

Worse, the two production clusters no longer matched. The `order-router` Deployment ran 10 replicas in Mumbai and 6 in Hyderabad, and a ConfigMap had a 3 second exchange timeout in one cluster and 30 seconds in the other. During market open, about 1.4% of orders routed through Hyderabad failed. Nobody had planned any of this. It had drifted, one quick fix at a time. The team decided that Git would become the only way to change production, and that started with installing OpenShift GitOps.

![Map of this topic. A black header node, OpenShift GitOps, points to a dashed box with six parts in two rows. Top row: what it is, Argo CD as an operator, in yellow. Installing it with one Subscription. The default instance in the openshift-gitops namespace. Bottom row: your first Application, Git to cluster, in yellow. Team instances, who can do what. Interview questions, what they really ask, in grey.](../images/openshift-openshift-gitops/1796032348186-61697539.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift GitOps Is

> 💡 **In one line**
> 
> Red Hat OpenShift GitOps is an operator that installs, configures and upgrades Argo CD on OpenShift, so a cluster can continuously pull its desired state from Git and report or fix any difference.

**GitOps** is a way of working: the desired state of your apps and clusters lives in Git, changes arrive through pull requests, and an agent inside the cluster keeps the live state matching Git. **Argo CD** is the open source tool that does that job. **OpenShift GitOps** is Red Hat's supported packaging of Argo CD for OpenShift, delivered as an operator, with OpenShift login, routes, monitoring and console integration already wired up.

Each OpenShift GitOps release ships a specific Argo CD version, and the release notes list it. Everything you learn about Argo CD applies here. The operator just saves you from writing and upgrading dozens of Argo CD manifests by hand.

> Pipelines push changes into a cluster. GitOps lets the cluster pull them from Git.

---

## 2. What the Operator Gives You

| Piece | What it is | Why it matters |
|---|---|---|
| Operator | Runs in the openshift-gitops-operator namespace | Creates and upgrades every Argo CD instance for you |
| ArgoCD custom resource | One YAML object that describes a whole Argo CD instance | Instances become config you can keep in Git |
| Default instance | An Argo CD named openshift-gitops in the openshift-gitops namespace | Ready for cluster configuration on day one |
| OpenShift login | Dex with the OpenShift OAuth connector | People sign in with their cluster accounts and groups |
| Route | openshift-gitops-server in openshift-gitops | The Argo CD web UI and API over HTTPS |
| Console integration | Argo CD link in the application menu and an Environments view | Developers see deployments without a new tool |
| Argo Rollouts support | A RolloutManager resource that installs Argo Rollouts | Canary and blue green delivery, covered later |

---

## 3. Installing the Operator

You can install it from the operator catalog in the web console with a few clicks. Vanya used YAML instead, so the install itself sits in Git and can be repeated on all four clusters.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-gitops-operator
  labels:
    openshift.io/cluster-monitoring: "true"
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-gitops-operator
  namespace: openshift-gitops-operator
spec:
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-gitops-operator
  namespace: openshift-gitops-operator
spec:
  channel: latest
  installPlanApproval: Manual
  name: openshift-gitops-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*Three objects: a namespace for the operator, an OperatorGroup that lets it watch all namespaces, and a Subscription to the operator from the Red Hat catalog.*

`installPlanApproval: Manual` means upgrades wait for a person to approve them. In production that is usually what you want, because an operator upgrade also upgrades Argo CD. The `latest` channel follows the newest release; versioned channels named like `gitops-1.x` let you stay on one release line.

```bash
oc apply -f gitops-operator.yaml
oc get installplan -n openshift-gitops-operator
oc patch installplan install-7xq2m -n openshift-gitops-operator --type merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-gitops-operator
```

*Apply, find the pending InstallPlan, approve it, then check the ClusterServiceVersion. Your InstallPlan name will differ.*

A few minutes later, on Vanya's OpenShift 4.19 cluster the last command showed this; your version will differ:

```plaintext
NAME                                DISPLAY                    VERSION   REPLACES   PHASE
openshift-gitops-operator.v1.19.1   Red Hat OpenShift GitOps   1.19.1               Succeeded
```

---

## 4. The Default Argo CD Instance

As soon as the operator is ready, it creates an Argo CD instance called `openshift-gitops` in the `openshift-gitops` namespace. It is meant for cluster configuration: namespaces, quotas, operators, RBAC. The picture below shows how the pieces connect.

![How OpenShift GitOps works, in two rows. Top row: the GitOps operator, in yellow, watches ArgoCD resources, then the ArgoCD resource in openshift-gitops, then the Argo CD pods: server, repo server and controller. Bottom row: the pods read the Git repository, which holds the desired state, then the controller, in yellow, compares and syncs, ending in the black node labelled namespaces that match Git.](../images/openshift-openshift-gitops/1796032348948-753724694.png)

*The operator manages Argo CD. Argo CD manages your namespaces.*

```bash
oc get pods -n openshift-gitops
oc get route openshift-gitops-server -n openshift-gitops -o jsonpath='{.spec.host}{"\n"}'
```

*List the instance's pods and print the URL of the Argo CD UI.*

```plaintext
NAME                                                          READY   STATUS    RESTARTS   AGE
cluster-6c9b8d7f5-x2k4p                                       1/1     Running   0          6m
gitops-plugin-7d8f9c6b4-q9wzt                                 1/1     Running   0          6m
openshift-gitops-application-controller-0                     1/1     Running   0          6m
openshift-gitops-applicationset-controller-5f7b9c8d6-m2n8r    1/1     Running   0          6m
openshift-gitops-dex-server-6d4c8b9f7-h5j2k                   1/1     Running   0          6m
openshift-gitops-redis-7b6c9d8f5-t4v6w                        1/1     Running   0          6m
openshift-gitops-repo-server-5c8d7b6f9-p3r7s                  1/1     Running   0          6m
openshift-gitops-server-6f9b7c8d5-k8l2m                       1/1     Running   0          6m
openshift-gitops-server-openshift-gitops.apps.prod-mum.tradekart.in
```

*Sample output; pod suffixes and the cluster domain will differ.*

#### Who gets in

Click **Log in via OpenShift** on that URL and you sign in with your cluster account. By default, members of the `cluster-admins` group get the Argo CD admin role. That group does not exist on a new cluster, so create it.

```bash
oc adm groups new cluster-admins
oc adm groups add-users cluster-admins vanya
oc extract secret/openshift-gitops-cluster -n openshift-gitops --to=-
```

*The last command prints the local `admin` password. Keep it for emergencies and use OpenShift login for daily work.*

> **Note**
> 
> The default instance cannot deploy into any namespace it likes. Each target namespace needs the label `argocd.argoproj.io/managed-by=openshift-gitops`. The operator then creates a Role and RoleBinding there for the instance's service account. Forget the label and every sync fails with a forbidden error.

---

## 5. Your First Application

Vanya started with the drifted `order-router`. The Kustomize overlays for each cluster already lived in a repo called `platform-gitops`; they just had never been applied automatically.

```bash
oc label namespace trading-prod argocd.argoproj.io/managed-by=openshift-gitops
```

*Let the default instance manage the trading-prod namespace.*

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: order-router-prod-mum
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://github.com/tradekart/platform-gitops.git
    targetRevision: main
    path: apps/order-router/overlays/prod-mumbai
  destination:
    server: https://kubernetes.default.svc
    namespace: trading-prod
```

*An Argo CD Application lives in the instance's namespace. No syncPolicy means Argo CD only reports differences until someone syncs, a safe start on a live system.*

```bash
oc apply -f order-router-prod-mum.yaml
oc get applications -n openshift-gitops
```

*Applications are normal Kubernetes objects, so `oc get` works on them.*

```plaintext
NAME                    SYNC STATUS   HEALTH STATUS
order-router-prod-mum   OutOfSync     Healthy
```

*Sample output from the Mumbai cluster on day one.*

*OutOfSync* with *Healthy* was exactly the truth: the app worked, but the live objects no longer matched Git. The Argo CD diff showed the replica count and the timeout value that someone had edited by hand. For the first time, drift was visible on a screen instead of being discovered in an incident.

---

## 6. Team Instances and Who Can Do What

The default instance is powerful, so most companies keep it for the platform team. Application teams get their own Argo CD instance in their own namespace, created with the same ArgoCD resource.

![Choosing an instance, from top to bottom. A team wants GitOps for new apps. A yellow check asks whether it needs cluster wide objects such as operators, CRDs or nodes. If yes, use the default instance owned by the platform team. If no, use a team instance, an ArgoCD resource in the team's own namespace. Both paths end in the black node: label the target namespaces as managed by that instance.](../images/openshift-openshift-gitops/1796032349647-618644752.png)

*Cluster wide changes go through the platform instance. Everything else stays inside a team's own instance.*

```yaml
apiVersion: argoproj.io/v1beta1
kind: ArgoCD
metadata:
  name: payments-argocd
  namespace: payments-gitops
spec:
  server:
    route:
      enabled: true
      tls:
        termination: reencrypt
  sso:
    provider: dex
    dex:
      openShiftOAuth: true
  rbac:
    defaultPolicy: ""
    scopes: "[groups]"
    policy: |
      g, system:cluster-admins, role:admin
      g, payments-leads, role:admin
      g, payments-devs, role:readonly
  controller:
    resources:
      requests:
        cpu: 250m
        memory: 1Gi
      limits:
        memory: 2Gi
  notifications:
    enabled: true
```

*A namespace scoped Argo CD for the payments team. Leads are admins, developers get read only access, and sign in uses OpenShift groups.*

The team then labels its namespaces with `argocd.argoproj.io/managed-by=payments-gitops`, and this instance can deploy there and nowhere else. Two more controls are worth knowing:

- **Disable the default instance:** set the environment variable `DISABLE_DEFAULT_ARGOCD_INSTANCE=true` in the Subscription's `spec.config.env` if you manage every instance yourself.
- **Grant a team instance cluster scope:** list its namespace in `ARGOCD_CLUSTER_CONFIG_NAMESPACES` on the Subscription. Do this rarely and on purpose.

> 💡 **Two layers of access**
> 
> OpenShift RBAC decides what each Argo CD instance's service account may touch in the cluster. Argo CD RBAC, in the ArgoCD resource, decides which people may view, sync or delete Applications. A safe setup keeps both narrow.

---

## 7. Vanya's Audit, Replayed Properly

1. **Install the same way everywhere:** the operator YAML was applied to all four clusters and upgrades approved in a change window.
2. **Fix the source of truth:** the team agreed on 10 replicas and a 3 second timeout, merged that to `platform-gitops`, and synced both prod clusters.
3. **Remove laptop access:** developers lost edit rights in `trading-prod`; only Argo CD's service account could change it.
4. **Turn on automatic sync** two weeks later, once diffs had stayed clean.
5. **Answer the next audit:** every production change was a merged pull request with a reviewer, a ticket ID in the title and a sync record in Argo CD.

Order failures in Hyderabad at market open dropped from 1.4% to the same 0.05% as Mumbai, because the two clusters finally ran the same configuration.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift GitOps is Argo CD, packaged and supported, so upstream Argo CD knowledge transfers directly.
- Reality: the default instance only deploys into namespaces labelled for it.
- Reality: GitOps and Tekton work together; Tekton builds and tests, Argo CD deploys.
- Reality: you can start with manual sync and turn on automation once diffs are clean.

**❌ Cons**

- Myth: OpenShift GitOps is a different tool from Argo CD.
- Myth: once installed, Argo CD can deploy anywhere in the cluster.
- Myth: GitOps replaces CI pipelines completely.
- Myth: you must turn on auto sync from the first day.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Every team uses the default instance | One mistake by any team can change cluster wide config | Give app teams their own namespace scoped instance |
| Forgetting the managed-by label | Syncs fail with forbidden errors | Label every target namespace for its instance |
| Automatic operator upgrades in prod | Argo CD changes version in the middle of a busy day | Use Manual approval and a change window |
| Daily logins with the admin password | No record of who did what | Use OpenShift login and group based RBAC |
| Leaving edit rights for people in prod | Drift comes back through oc edit | Let only Argo CD change prod namespaces |

---

## 10. Interview Questions on This Topic

For OpenShift roles, interviewers often start GitOps questions here before going deep into Argo CD.

| Question | What a strong answer includes |
|---|---|
| What is OpenShift GitOps? | Red Hat's operator for Argo CD, ArgoCD resource, OpenShift login, support |
| What does the default instance do? | openshift-gitops namespace, cluster config, cluster-admins group gets admin |
| Why does a sync fail with forbidden? | Missing managed-by label, so the instance has no Role in that namespace |
| How do you give teams GitOps safely? | Namespace scoped instances, Argo CD RBAC by group, narrow OpenShift RBAC |
| GitOps or Tekton for deploys? | Tekton builds and tests, updates Git; Argo CD applies Git to clusters |

#### A weak answer and a strong one

> OpenShift GitOps is Argo CD. You install it and it deploys from Git.

> OpenShift GitOps is an operator that runs Argo CD on OpenShift. It creates a default instance in openshift-gitops for cluster config, and we give each app team its own ArgoCD instance with group based RBAC. Namespaces opt in with the managed-by label. After we moved prod to it, drift between our two prod clusters became a visible diff instead of a 1.4% order failure rate.

The strong answer names the operator, the default instance, the access model and a real outcome.

---

## 11. Try This Today

OpenShift Local is free with a Red Hat developer account and runs a single node cluster on a laptop with at least 4 CPU cores and about 11 GB of free memory.

- **Start a cluster:** `crc setup`, `crc start`, then `eval $(crc oc-env)` and log in as `kubeadmin` with the password `crc start` prints.
- **Install the operator:** apply the three objects from section 3, with `installPlanApproval: Automatic` to keep it simple.
- **Get in:** create the `cluster-admins` group, add `kubeadmin` or your user, and open the route URL.
- **Deploy:** create a namespace, label it for `openshift-gitops`, and point an Application at `https://github.com/argoproj/argocd-example-apps.git` with path `guestbook`.
- **Watch drift:** sync it, then run `oc scale deployment/guestbook-ui --replicas=3` in that namespace and see the app turn OutOfSync.

---

## 12. Key Takeaways

- OpenShift GitOps is Red Hat's supported operator for running Argo CD on OpenShift.
- Install it with a Namespace, an OperatorGroup and a Subscription, and approve upgrades on purpose.
- The default openshift-gitops instance is for cluster configuration; teams get their own ArgoCD instances.
- Namespaces opt in with the managed-by label, and two layers of RBAC control machines and people.
- Start with manual sync, read the diffs, then automate once the drift is gone.
- Next up is **Argo CD**, which opens up the engine itself: its components, the reconcile loop, and the CLI you use every day.
