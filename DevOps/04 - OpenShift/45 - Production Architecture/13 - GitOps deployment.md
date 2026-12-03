# GitOps deployment

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-gitops-deployment

Zara was a senior DevOps engineer at a payments startup in Chennai that processed about 40 lakh UPI transactions a day. The company ran three OpenShift clusters: dev, staging and production. On paper the three were identical. In reality, over two years, people had run hundreds of `oc edit` and `oc set env` commands at odd hours, and nobody knew exactly what production looked like.

At 11:20 PM on a Friday, a release that had passed every test in staging failed in production. Production had a manually added environment variable, `DB_POOL_SIZE=80`, that the new release silently dropped. Payments started timing out. Rolling back meant finding the old YAML, guessing which manual changes to keep and applying it by hand. It took 52 minutes, and about 18,000 transactions failed. On Monday the CTO asked Zara a simple question: why can nobody tell what is running in production?

![Map of this topic. A black header node, GitOps deployment, points to a dashed box with six parts. The GitOps idea: Git is the truth. Applications: sync, prune and self heal. OpenShift GitOps: Argo CD on the cluster. Promotion and rollback: pull requests and revert. Repo layout: base and overlays. Interview questions: what they really ask.](../images/openshift-gitops-deployment/1796022838936-708627715.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GitOps Deployment Means

> 💡 **In one line**
> 
> GitOps deployment means the desired state of every environment is stored as declarative files in Git, and an agent running on the cluster, Argo CD on OpenShift, keeps pulling that state and correcting the cluster until the two match.

Four principles sit underneath it. The state is **declarative**, YAML rather than scripts. It is **versioned** in Git, so every change has an author, a review and a history. It is **pulled** by an agent inside the cluster rather than pushed by a CI server holding admin credentials. And it is **continuously reconciled**, so drift is noticed and fixed.

In the previous lesson the CI pipeline ended by opening a pull request with a new image digest. GitOps is what happens after that pull request is merged.

---

## 2. Push Deployments Versus GitOps

| Question | Push from CI (oc apply in a pipeline) | GitOps with Argo CD |
|---|---|---|
| Who holds cluster credentials? | The CI system, often with wide rights | Only Argo CD, inside the cluster |
| What is the source of truth? | Whatever was applied last | The Git branch, always |
| Manual change in prod | Stays until someone notices | Shown as OutOfSync, reverted if self heal is on |
| Rollback | Rerun an old pipeline and hope | git revert, then Argo CD syncs |
| Audit question: who changed prod? | Search pipeline logs | git log on the environment folder |
| Many clusters | One pipeline step per cluster | ApplicationSet generates one Application each |

---

## 3. OpenShift GitOps: Argo CD on the Cluster

Install the **Red Hat OpenShift GitOps** operator from OperatorHub. It creates a default Argo CD instance called `openshift-gitops` in the namespace of the same name, used mostly by the platform team for cluster configuration. App teams often get their own Argo CD instance, created with an `ArgoCD` custom resource in a team namespace.

```bash
oc -n openshift-gitops get pods
oc -n openshift-gitops get route openshift-gitops-server -o jsonpath='{.spec.host}{"\n"}'
```

*List the Argo CD components, then print the URL of the web UI. Log in with your OpenShift account through the built in single sign on.*

On an OpenShift 4.19 cluster the pod list looks roughly like this; suffixes will differ.

```plaintext
NAME                                                         READY   STATUS    RESTARTS   AGE
cluster-6b8f7c9d4-p2kxm                                      1/1     Running   0          9d
gitops-plugin-7d9c6b8f5-v4qzt                                1/1     Running   0          9d
openshift-gitops-application-controller-0                    1/1     Running   0          9d
openshift-gitops-applicationset-controller-5f7d8c9b6-h3jwn   1/1     Running   0          9d
openshift-gitops-dex-server-6c8b9d7f4-qz8rt                  1/1     Running   0          9d
openshift-gitops-redis-7b6c5d8f9-l9mxs                       1/1     Running   0          9d
openshift-gitops-repo-server-8d7f6c5b4-w2npk                 1/1     Running   0          9d
openshift-gitops-server-5c9b8d7f6-t7kxv                      1/1     Running   0          9d
```

- **repo-server:** clones Git repos and renders plain YAML, Kustomize or Helm into manifests.
- **application-controller:** compares rendered manifests with the live cluster and syncs them.
- **applicationset-controller:** creates many Applications from one template.
- **server:** the API and web UI behind the route.

> **Note**
> 
> Argo CD can only change namespaces it is allowed to manage. For the default instance, label each target namespace with `argocd.argoproj.io/managed-by=openshift-gitops`, for example `oc label namespace payments-prod argocd.argoproj.io/managed-by=openshift-gitops`.

---

## 4. Laying Out the GitOps Repository

Keep deployment config in its own repository, separate from application code. Zara used Kustomize with one base and one overlay per environment.

```plaintext
payments-gitops/
  apps/
    payments-api/
      base/
        deployment.yaml
        service.yaml
        route.yaml
        kustomization.yaml
      overlays/
        dev/kustomization.yaml
        staging/kustomization.yaml
        prod/kustomization.yaml
  argocd/
    payments-project.yaml
    payments-prod-app.yaml
```

*One folder per app, one overlay per environment, and the Argo CD objects themselves also in Git.*

The production overlay changes only what is truly different: replicas, resources and the exact image. That forgotten pool size now lives here, reviewed and visible.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: payments-prod
resources:
  - ../../base
images:
  - name: payments-api
    newName: quay.io/acme-pay/payments-api
    digest: sha256:7d1f3c9a2b4e6f8091a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708
replicas:
  - name: payments-api
    count: 6
patches:
  - target:
      kind: Deployment
      name: payments-api
    patch: |-
      - op: add
        path: /spec/template/spec/containers/0/env/-
        value:
          name: DB_POOL_SIZE
          value: "80"
```

*Promotion to production is a one line change to the digest. Everything else that differs from staging is listed here.*

---

## 5. The Argo CD Application

An **Application** tells Argo CD which folder of which repo to apply to which cluster and namespace. An **AppProject** puts guard rails around it.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: payments
  namespace: openshift-gitops
spec:
  sourceRepos:
    - https://github.com/acme-pay/payments-gitops.git
  destinations:
    - server: https://kubernetes.default.svc
      namespace: payments-*
  clusterResourceWhitelist: []
---
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: payments-prod
  namespace: openshift-gitops
spec:
  project: payments
  source:
    repoURL: https://github.com/acme-pay/payments-gitops.git
    targetRevision: main
    path: apps/payments-api/overlays/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: payments-prod
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - PruneLast=true
```

*The project allows only this repo and payments namespaces, and no cluster wide objects. prune removes objects deleted from Git; selfHeal reverts manual edits.*

#### Check the result

```bash
oc -n openshift-gitops get applications
argocd app get payments-prod
```

```plaintext
NAME            SYNC STATUS   HEALTH STATUS
payments-dev    Synced        Healthy
payments-prod   Synced        Healthy

Name:               openshift-gitops/payments-prod
Project:            payments
Server:             https://kubernetes.default.svc
Namespace:          payments-prod
Sync Policy:        Automated (Prune)
Sync Status:        Synced to main (4f2c1ab)
Health Status:      Healthy

GROUP  KIND        NAMESPACE      NAME          STATUS  HEALTH   HOOK  MESSAGE
       Service     payments-prod  payments-api  Synced  Healthy        service/payments-api unchanged
apps   Deployment  payments-prod  payments-api  Synced  Healthy        deployment.apps/payments-api configured
```

*Sample output, trimmed. Synced means the cluster matches Git; Healthy means the resources are actually working.*

Sync status and health status answer different questions. An app can be Synced but Degraded, for example when the right Deployment is applied but its pods crash. Always look at both.

#### What about secrets?

The database password for the payments API cannot sit in Git as plain text, even in a private repo. Zara's team stored secrets in HashiCorp Vault and committed only an `ExternalSecret` object, which tells the External Secrets Operator which Vault path to read and which Kubernetes Secret to create. Another common choice is Sealed Secrets, where you commit an encrypted secret that only a controller in the cluster can decrypt. Either way, Git holds a reference or ciphertext, never the password itself.

---

## 6. How the Reconcile Loop Works

Argo CD polls the repo about every three minutes by default, or reacts at once to a Git webhook. It renders the manifests, compares them with what is in the cluster and fixes any difference.

![The GitOps loop from top to bottom. A pull request with a new, reviewed digest updates the GitOps repo, the desired state, in yellow. The repo feeds Argo CD, in black, which compares Git with the cluster. Argo CD applies to the cluster, the live state. When drift is found, such as a manual oc edit, it is reported back to Argo CD, which performs a self heal, back to the Git state, in yellow.](../images/openshift-gitops-deployment/1796022839718-393361752.png)

*Git is the only way in. Manual changes are detected and undone.*

Two more tools help with order and scale. A `argocd.argoproj.io/sync-wave` annotation makes, for example, a database migration Job run before the Deployment. An **ApplicationSet** generates one Application per cluster or per folder, which becomes essential when you run several clusters.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: payments-api
  namespace: openshift-gitops
spec:
  goTemplate: true
  generators:
    - list:
        elements:
          - env: dev
          - env: staging
  template:
    metadata:
      name: payments-{{.env}}
    spec:
      project: payments
      source:
        repoURL: https://github.com/acme-pay/payments-gitops.git
        targetRevision: main
        path: apps/payments-api/overlays/{{.env}}
      destination:
        server: https://kubernetes.default.svc
        namespace: payments-{{.env}}
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
```

*One template creates the dev and staging Applications. Production stays a separate, hand reviewed Application.*

---

## 7. Zara's Release, Replayed Properly

Three weeks after moving all 14 services to GitOps, the next big release went out like this.

![Promotion and rollback in two rows. First row: the pipeline pull request updates the dev overlay digest, then Argo CD syncs dev and smoke tests pass, then a promotion pull request, in yellow, moves the same digest to prod. Second row: review and merge with two approvals, then Argo CD syncs prod with a rolling update, in yellow, then the black final node, rollback if needed with git revert, which Argo CD syncs.](../images/openshift-gitops-deployment/1796022840453-580289276.png)

*Every environment change is a commit. Rollback is just another commit.*

1. **Capture the truth:** before the switch, Zara exported each live Deployment, cleaned out cluster generated fields and committed it, so drift like `DB_POOL_SIZE` was found and kept on purpose.
2. **Turn on self heal:** any `oc edit` in production now showed as OutOfSync and was reverted within minutes.
3. **Promote by digest:** the 9:30 PM release moved one digest from staging to prod through a pull request with two approvals.
4. **Watch health:** Argo CD showed the Deployment Progressing, then Healthy, with all six pods ready.
5. **Roll back fast:** a later release raised error rates, so the on call engineer ran `git revert` on the promotion commit and pushed. Argo CD synced the old digest in under three minutes.

> 💡 **What changed**
> 
> The cluster stopped being a place where people make changes. It became a mirror of a Git folder. That turned a 52 minute guessing game into a three minute revert, and the CTO's question now has a one line answer: look at the prod overlay on main.

---

## 8. Common Myths

**✅ Pros**

- Reality: secrets stay out of Git; use Sealed Secrets or the External Secrets Operator with a vault.
- Reality: GitOps works best with CI; the pipeline builds and proposes, Argo CD applies.
- Reality: emergencies are handled with a fast reviewed commit, which is also faster to roll back.
- Reality: self heal only reverts fields Argo CD manages, and you can ignore fields like HPA replicas.

**❌ Cons**

- Myth: GitOps means putting plain passwords in a Git repo.
- Myth: GitOps replaces the CI pipeline completely.
- Myth: in an outage you must bypass Git with oc edit.
- Myth: self heal will fight the autoscaler and break scaling.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App code and manifests in one repo | Every code commit triggers a sync check and noisy history | Use a separate GitOps repo |
| Using the latest tag in overlays | Git does not change, so nothing syncs | Pin the image digest |
| Auto sync without self heal | Manual edits stay and drift returns | Enable selfHeal for production |
| Forgetting the managed-by label | Sync fails with permission errors | Label target namespaces |
| Setting replicas in Git with an HPA | Argo CD and the autoscaler fight | Drop replicas or use ignoreDifferences |

---

## 10. Interview Questions on This Topic

GitOps questions now appear in most OpenShift and Kubernetes platform interviews.

| Question | What a strong answer includes |
|---|---|
| What is GitOps? | Declarative, versioned, pulled, continuously reconciled; Git is the source of truth |
| Synced versus Healthy? | Synced compares with Git; Healthy checks the resources actually work |
| How do you roll back? | git revert of the promotion commit, then Argo CD syncs |
| How do you handle secrets? | Sealed Secrets or External Secrets Operator, never plain values in Git |
| How do you deploy to many clusters? | ApplicationSet with list, cluster or Git generators |

#### A weak answer and a strong one

> GitOps means we keep our YAML files in GitHub and run oc apply from Jenkins when they change.

> We use OpenShift GitOps, which is Argo CD. A separate repo holds a Kustomize base and an overlay per environment, and the prod overlay pins an image digest. Argo CD pulls from main with prune and self heal on, so manual edits are reverted. Promotion is a pull request that changes one digest, and rollback is a git revert that syncs in about three minutes.

The strong answer shows the pull model, explains how drift and rollback are handled, and gives a concrete time.

---

## 11. Try This Today

You can practise the full loop for free in under an hour.

- **Get a cluster:** use Red Hat OpenShift Local and install the Red Hat OpenShift GitOps operator from OperatorHub.
- **Make a repo:** create a public GitHub repo with a base Deployment and Service for a small image such as `registry.access.redhat.com/ubi9/httpd-24`, plus a dev overlay.
- **Create an Application:** point it at the dev overlay with automated sync, prune and self heal, after labelling the target namespace.
- **Test drift:** run `oc scale deployment/web --replicas=5` and watch Argo CD put it back.
- **Test rollback:** change the image in Git, wait for the sync, then `git revert` and watch it return.

---

## 12. Key Takeaways

- GitOps makes Git the single source of truth, and Argo CD pulls and reconciles from inside the cluster.
- Red Hat OpenShift GitOps installs Argo CD with a default openshift-gitops instance.
- Keep a separate repo with a base and one overlay per environment, and pin image digests.
- Automated sync with prune and self heal removes drift; AppProjects limit what each team can touch.
- Promotion is a pull request and rollback is a git revert.
- Next up is **Multi-region architecture**, which shows how to run the same apps across clusters in more than one region and survive a whole region going down.
