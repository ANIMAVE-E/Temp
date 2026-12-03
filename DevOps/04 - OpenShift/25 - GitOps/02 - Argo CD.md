# Argo CD

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-argo-cd

Kartik was a DevOps engineer at a food delivery company in Gurugram that ran about 140 Argo CD Applications on OpenShift GitOps, one per service per environment, all from a single Git repo called `deploy-config`. On the evening of a big cricket final, the marketing team launched a 40% off coupon at 8 PM. At 8:06 PM checkout started rejecting the coupon because of a rounding bug, and a one line hotfix was merged within ten minutes.

Then nothing happened. Every tile in the Argo CD UI turned grey with the status *Unknown* and a `ComparisonError`. Nobody could sync, not even by hand. For 25 minutes Kartik restarted pods at random while about 4,800 orders failed at checkout. The cause turned out to be one component: the repo server, which renders manifests, was being `OOMKilled` every time all 140 Applications tried to render after the merge. Kartik had used Argo CD daily for a year, but had never needed to know what was inside it.

![Map of this topic. A black header node, Argo CD, points to a dashed box with six parts in two rows. Top row: what Argo CD is, pull based delivery, in yellow. The components, server, repo and controller. The reconcile loop, every 3 minutes. Bottom row: repos and Applications, AppProject guard rails, in yellow. Daily CLI, history and rollback. Interview questions, what they really ask, in grey.](../images/openshift-argo-cd/1796032483741-587473545.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Argo CD Is

> 💡 **In one line**
> 
> Argo CD is an open source, declarative continuous delivery tool for Kubernetes that runs inside the cluster, continuously compares the live state with manifests in Git, and syncs the cluster to match.

Argo CD is a graduated project of the Cloud Native Computing Foundation. It is **pull based**: nothing outside the cluster needs credentials to push changes in. Argo CD reads Git, works out the difference, and applies it from the inside. On OpenShift you normally run it through the OpenShift GitOps operator, which you met in the last lesson, so pod names start with the instance name, such as `openshift-gitops-repo-server`.

It understands plain YAML, Kustomize, Helm charts and Jsonnet, plus custom plugins. To Argo CD, a Helm chart is just another way to produce manifests. It renders the chart itself and applies the result, so `helm list` will not show releases deployed this way.

> Argo CD does not run your pipeline. It makes the cluster look like Git, over and over.

---

## 2. The Components and What Each Does

When something breaks, the first question is which component is unhappy. Here is the full cast.

| Component | Runs as | Its job | When it hurts |
|---|---|---|---|
| API server (argocd-server) | Deployment | Web UI, API and CLI endpoint, receives Git webhooks | UI or CLI cannot connect |
| Repo server | Deployment | Clones Git, runs Helm or Kustomize, returns plain manifests | Apps show Unknown or ComparisonError |
| Application controller | StatefulSet | Compares rendered and live state, runs syncs, works out health | Syncs hang, status stops updating |
| Redis | Deployment | Caches rendered manifests and cluster state | Everything gets slow after restarts |
| Dex | Deployment | Single sign on, on OpenShift through OpenShift login | Log in via OpenShift fails |
| ApplicationSet controller | Deployment | Generates many Applications from one template | New apps do not appear |
| Notifications controller | Deployment | Sends Slack, email or webhook messages on events | No alerts on failed syncs |

Two of these do the heavy lifting. The **repo server** spends CPU and memory on rendering, and the **application controller** spends them on watching every object in every managed namespace. Those are the two you size and scale.

---

## 3. The Reconcile Loop

Argo CD runs the same loop forever. By default every Application is refreshed about every 3 minutes, with a little random jitter so they do not all fire together. A Git webhook makes the refresh happen right away instead.

![The Argo CD reconcile loop in two rows. Top row: the Git repository with Helm, Kustomize or YAML, then the repo server, in yellow, clones and renders, then the Redis cache stores rendered manifests. Bottom row: the application controller, in yellow, compares them with live objects read from the cluster API, ending in the black node status in the UI, Synced or OutOfSync.](../images/openshift-argo-cd/1796032484507-161015051.png)

*Rendering and comparing are separate steps, so a sick repo server stops comparisons even when the cluster is fine.*

- **Render:** the repo server checks out the target revision and turns the source into plain manifests. Results are cached by commit, so an unchanged commit is cheap.
- **Compare:** the controller diffs those manifests with the live objects it watches through the Kubernetes API.
- **Report:** the Application gets a sync status and a health status.
- **Sync:** only when a person asks, or when automated sync is on, the controller applies the difference.

This explains Kartik's evening. One merge changed the commit for all 140 Applications at once, so all 140 asked the repo server to render at the same moment. The cache was useless for a new commit, memory went past the 1 GiB limit, the pod was killed, and every comparison failed.

---

## 4. Repositories, Projects and Applications

#### Connecting a repository

Argo CD stores repository credentials as Kubernetes Secrets with a special label. Keeping them declarative means a new cluster can be set up from files, with the real token coming from your secret store.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: deploy-config-repo
  namespace: openshift-gitops
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: git
  url: https://github.com/zaika-eats/deploy-config.git
  username: zaika-argocd-bot
  password: REPLACE_WITH_READ_ONLY_TOKEN
```

*The label is what makes Argo CD treat this Secret as a repository. Use a read only token; Argo CD never needs to push.*

```bash
argocd login openshift-gitops-server-openshift-gitops.apps.prod.zaika.in --sso --grpc-web
argocd repo list
```

*`--sso` opens the OpenShift login in a browser. `--grpc-web` helps when the CLI talks through an OpenShift route.*

```plaintext
TYPE  NAME  REPO                                             INSECURE  OCI    LFS    CREDS  STATUS      MESSAGE  PROJECT
git         https://github.com/zaika-eats/deploy-config.git  false     false  false  true   Successful
```

*Sample output; the exact columns can change a little between Argo CD versions.*

#### Guard rails with an AppProject

An **AppProject** limits what its Applications may do: which repos they read, which clusters and namespaces they deploy to, and which kinds of objects they may create. Every Application belongs to exactly one project.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: checkout
  namespace: openshift-gitops
spec:
  description: Checkout team services
  sourceRepos:
    - https://github.com/zaika-eats/deploy-config.git
  destinations:
    - server: https://kubernetes.default.svc
      namespace: checkout-*
  clusterResourceWhitelist: []
  namespaceResourceBlacklist:
    - group: ""
      kind: ResourceQuota
```

*Checkout apps may only deploy to namespaces starting with `checkout-`, may not create any cluster scoped object, and may not touch ResourceQuotas set by the platform team.*

#### The Application

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: coupon-service-prod
  namespace: openshift-gitops
  annotations:
    argocd.argoproj.io/manifest-generate-paths: .
spec:
  project: checkout
  source:
    repoURL: https://github.com/zaika-eats/deploy-config.git
    targetRevision: main
    path: charts/coupon-service
    helm:
      valueFiles:
        - values-prod.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: checkout-prod
```

*A Helm chart rendered with prod values. The `manifest-generate-paths` annotation tells Argo CD that only changes under this app's own path matter when a webhook arrives.*

> **Note**
> 
> Argo CD Applications usually live in the Argo CD instance's own namespace, here `openshift-gitops`, not in the namespace they deploy to. The target namespace goes in `spec.destination`, and on OpenShift GitOps it also needs the managed-by label.

---

## 5. The CLI You Use Every Day

Most daily Argo CD work is reading status, checking history and, now and then, rolling back. On Kartik's cluster these look like this; your names and hashes will differ.

```bash
argocd app list -p checkout
argocd app history coupon-service-prod
```

*List the checkout project's apps, then see which Git revisions were deployed and when.*

```plaintext
NAME                                  CLUSTER                         NAMESPACE      PROJECT   STATUS  HEALTH   SYNCPOLICY  CONDITIONS
openshift-gitops/cart-service-prod    https://kubernetes.default.svc  checkout-prod  checkout  Synced  Healthy  Manual      <none>
openshift-gitops/coupon-service-prod  https://kubernetes.default.svc  checkout-prod  checkout  Synced  Healthy  Manual      <none>

SOURCE  https://github.com/zaika-eats/deploy-config.git
ID      DATE                           REVISION
12      2026-11-14 19:42:10 +0530 IST  main (4e7a1c9)
13      2026-11-21 20:17:55 +0530 IST  main (b91d0f2)
```

*Trimmed; the list also has REPO, PATH and TARGET columns.*

To go back to the state of history ID 12:

```bash
argocd app rollback coupon-service-prod 12
argocd app wait coupon-service-prod --health --timeout 300
```

*Rollback redeploys exactly what was synced at that history ID. It is refused while automated sync is on, because Argo CD would immediately sync back to Git.*

After a rollback the app shows *OutOfSync*, which is honest: the cluster no longer matches Git. The real fix is a revert commit in Git, so the next sync does not bring the bad change back.

---

## 6. Keeping Argo CD Healthy on OpenShift

When every tile turns grey, follow the same path each time instead of restarting things at random.

![Troubleshooting flow from top to bottom. An app shows Unknown with a ComparisonError. A yellow check asks whether the repo server is running, using oc get pods. If no, a grey node says check lastState, OOMKilled needs memory. If yes, another yellow check asks whether the repo connection is OK, using argocd repo list. If no, fix credentials in the repository Secret. If yes, look for a render error in the message from argocd app get. All three paths end in the black node: hard refresh with argocd app get and the --hard-refresh flag.](../images/openshift-argo-cd/1796032485327-372507438.png)

*Unknown almost always means rendering failed. Start at the repo server.*

```bash
oc get pods -n openshift-gitops | grep repo-server
oc get pod openshift-gitops-repo-server-5c8d7b6f9-p3r7s -n openshift-gitops -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```

*The second command prints why the container last died.*

```plaintext
openshift-gitops-repo-server-5c8d7b6f9-p3r7s   0/1     CrashLoopBackOff   6 (41s ago)   12d
OOMKilled
```

*What Kartik saw that evening.*

Sizing is set on the ArgoCD resource, and the operator rolls it out. Kartik gave the repo server two replicas and more memory:

```yaml
spec:
  repo:
    replicas: 2
    resources:
      requests:
        cpu: 500m
        memory: 1Gi
      limits:
        memory: 3Gi
```

*Saved as `repo-scale.yaml`. Two replicas share rendering work and keep comparisons going if one pod restarts.*

```bash
oc patch argocd openshift-gitops -n openshift-gitops --type merge --patch-file repo-scale.yaml
```

*Never edit the repo server Deployment directly; the operator would undo it.*

- **Many clusters or thousands of objects:** enable controller sharding on the ArgoCD resource so several controller replicas split the work.
- **Monorepos:** use a webhook plus the `manifest-generate-paths` annotation so one commit refreshes only the apps it touched.
- **Watch it:** Argo CD exposes Prometheus metrics, so alert on repo server restarts before users notice.

> 💡 **Why the UI goes grey and the apps stay up**
> 
> Argo CD sits beside your workloads, not in front of them. When the repo server dies, Argo CD loses the ability to compare and deploy, but every running pod keeps serving. The outage is in your ability to change things, which is exactly what hurts during an incident.

---

## 7. Kartik's Evening, Replayed Properly

A month later, during the next big match, the team shipped another urgent fix with the new setup.

1. **Merge:** a one line fix to `charts/coupon-service` was merged at 8:12 PM.
2. **Webhook:** GitHub called the Argo CD API server, and thanks to `manifest-generate-paths` only 2 Applications refreshed, not 140.
3. **Render:** the two repo server replicas peaked at 900 MiB, well under the 3 GiB limit.
4. **Diff and sync:** Kartik ran `argocd app diff coupon-service-prod`, saw only the expected change, and synced.
5. **Verify:** `argocd app wait --health` returned in 70 seconds; the fix was live 4 minutes after the merge.

---

## 8. Common Myths

**✅ Pros**

- Reality: Argo CD renders Helm charts itself and applies plain manifests, so helm list does not show them.
- Reality: an Argo CD outage stops deployments, not running apps.
- Reality: rollback is a short term fix; a revert commit in Git is the real one.
- Reality: OpenShift GitOps and upstream Argo CD use the same engine and the same CLI.

**❌ Cons**

- Myth: Argo CD runs helm install for every Helm based app.
- Myth: if Argo CD goes down, the apps it manages go down too.
- Myth: argocd app rollback permanently undoes a bad change.
- Myth: Argo CD on OpenShift needs a different CLI and different skills.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default resources for 100 plus apps | The repo server gets OOMKilled after big commits | Size and scale the repo server on the ArgoCD resource |
| Editing Argo CD Deployments directly | The operator reverts the change minutes later | Change the ArgoCD custom resource |
| Every app in the default project | Any app can deploy anywhere and create cluster objects | Use AppProjects with narrow repos and destinations |
| Rollback without a Git revert | The next sync brings the bad change back | Roll back, then revert the commit in Git |
| Restarting pods at random in an incident | Lost time and no root cause | Follow repo server, repo connection, render error |

---

## 10. Interview Questions on This Topic

Argo CD is one of the most common tools in DevOps interviews for Kubernetes and OpenShift roles.

| Question | What a strong answer includes |
|---|---|
| Explain Argo CD's architecture. | API server, repo server, application controller, Redis, Dex, what each does |
| Push versus pull deployment? | Argo CD pulls from Git inside the cluster; no outside credentials into the cluster |
| How often does Argo CD check Git? | About every 3 minutes by default, or at once on a webhook |
| What is an AppProject for? | Limits source repos, destinations and allowed kinds for a group of apps |
| Apps show Unknown. What do you check? | Repo server health and OOMKilled, repo credentials, render errors |

#### A weak answer and a strong one

> Argo CD is a GitOps tool. It deploys our YAML from Git to Kubernetes and has a nice UI.

> Argo CD runs in the cluster. The repo server renders Helm or Kustomize from Git, the application controller compares that with live objects about every 3 minutes or on a webhook, and syncs when asked. We limit teams with AppProjects. Once our repo server was OOMKilled when 140 apps rendered after one commit, so we scaled it to two replicas and added manifest-generate-paths.

The strong answer walks through the components in the order they work and backs it with a real failure and fix.

---

## 11. Try This Today

Upstream Argo CD is the same engine, so you can explore its internals for free on a laptop in about 30 minutes.

- **Create a cluster and install:** `kind create cluster --name argo`, `kubectl create namespace argocd`, then `kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml`.
- **Meet the components:** `kubectl get deploy,statefulset -n argocd` and match each one to the table in section 2.
- **Log in:** `kubectl -n argocd port-forward svc/argocd-server 8080:443`, `argocd admin initial-password -n argocd`, then `argocd login localhost:8080 --insecure`.
- **Deploy and inspect:** create the guestbook app from `https://github.com/argoproj/argocd-example-apps.git`, sync it, then run `argocd app history guestbook`.
- **Watch rendering:** run `kubectl -n argocd logs deploy/argocd-repo-server --tail=20` right after a hard refresh and find the line where it generates manifests.

---

## 12. Key Takeaways

- Argo CD is a pull based delivery tool that keeps the cluster matching Git.
- The repo server renders, the application controller compares and syncs, and the API server serves the UI, CLI and webhooks.
- Every app refreshes about every 3 minutes, or at once on a webhook.
- AppProjects are the guard rails; rollback is a short term fix and Git revert is the real one.
- When apps show Unknown, check the repo server first and size it on the ArgoCD resource.
- Next up is **GitOps principles**, which steps back from the tool to the four ideas behind it: declarative, versioned, pulled automatically and continuously reconciled.
