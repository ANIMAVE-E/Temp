# GitOps principles

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-gitops-principles

Charvi was a site reliability engineer at an edtech company in Pune that ran board exam results for three state boards. The platform had 22 microservices on two OpenShift clusters, staging and production. On results day in May, about 3.5 lakh students hit the results page within the first 15 minutes. To survive the spike, an engineer ran `oc scale` to push the results API from 4 to 12 pods and `oc set env` to raise a cache timeout. It worked, and everyone went home relieved.

The following Tuesday, a routine Jenkins job ran `oc apply` with the old YAML. Replicas dropped back to 4, the cache setting vanished, and when a supplementary result went live that evening, page load times climbed to 9 seconds for 35 minutes. Two weeks later a security audit flagged something worse: Jenkins stored a token with cluster admin rights on both clusters. The odd part was that the team had installed Red Hat OpenShift GitOps a month earlier. They had the tool. What they did not have were the principles behind it.

![Map of this topic. A black header node, GitOps principles, points to a dashed box with six parts in two rows. Top row: Declarative, describe the end state; Versioned and immutable, Git history and pinned digests; Pulled automatically, an agent inside the cluster. Bottom row: Continuously reconciled, drift gets corrected; Principles at work, Charvi's results day fix; Interview questions, what they really ask.](../images/openshift-gitops-principles/1796032015248-573450556.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the GitOps Principles Are

> 💡 **In one line**
> 
> GitOps is a way of running systems where the desired state is declared in files, stored with full version history, pulled automatically by software agents and continuously reconciled against what is actually running.

Those four ideas come from **OpenGitOps**, a project of the CNCF GitOps Working Group that published the principles as version 1.0.0 in 2021. They are deliberately tool neutral. Argo CD, which OpenShift GitOps ships, and Flux both follow them, and you can judge any setup by asking whether each principle is really true for it.

- **Declarative:** the system's desired state is expressed declaratively, as data, not as a list of steps.
- **Versioned and immutable:** that desired state is stored so that it keeps a complete history and old versions cannot be quietly changed.
- **Pulled automatically:** software agents fetch the desired state from the source on their own.
- **Continuously reconciled:** agents keep observing the actual state and work to make it match the desired state.

Charvi's team broke at least three of these. Manual `oc` commands were imperative, the real production state lived nowhere in Git, and Jenkins pushed changes from outside the cluster. Argo CD was installed, but it was being used as a dashboard with manual sync.

---

## 2. Principle 1: Declarative

An imperative change says *what to do*. A declarative file says *what should be true*. These are the two commands that saved results day, and also caused the later outage:

```bash
oc scale deployment/results-api --replicas=12 -n results-prod
oc set env deployment/results-api CACHE_TTL=30 -n results-prod
```

*Imperative: the change happens, but no file anywhere records that it should stay that way.*

The declarative version puts the same intent into a file that lives in Git:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: results-prod
spec:
  replicas: 12
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: quay.io/shikshanet/results-api@sha256:7c1e4a9b2f0d3c58e6a1b7d94f20c3e8a5b6d7f8091a2b3c4d5e6f708192a3b4
          env:
            - name: CACHE_TTL
              value: "30"
          ports:
            - containerPort: 8080
```

*Declarative: anyone can read the file and know exactly how many pods should run and with which settings.*

Declarative state is what makes the other three principles possible. A tool cannot compare a cluster against a shell history, but it can compare it against a file.

---

## 3. Principle 2: Versioned and Immutable

Git gives you versioning for free: every change has an author, a time, a message and usually a reviewed pull request. With branch protection on `main`, nobody can rewrite history or skip review. The question "who changed production and why" becomes one command:

```bash
git log --oneline -4 -- environments/prod/results-api
```

*Shows the last four commits that touched the production folder of the results API.*

```plaintext
9f3c2ab results-api: 12 replicas and CACHE_TTL=30 for results day (#412)
4d81e07 results-api: promote 2.14.0 digest to prod (#409)
b27a6c1 results-api: add readiness probe on /healthz (#398)
1e0d953 results-api: move to quay.io/shikshanet (#381)
```

Immutability also applies to what the files point at. A tag like `latest` or even `2.14.0` can be pushed again to a different image. A digest cannot. Kustomize lets you pin it per environment:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
images:
  - name: quay.io/shikshanet/results-api
    digest: sha256:7c1e4a9b2f0d3c58e6a1b7d94f20c3e8a5b6d7f8091a2b3c4d5e6f708192a3b4
```

*environments/prod/results-api/kustomization.yaml. The same commit always means exactly the same image.*

---

## 4. Principle 3: Pulled Automatically

In the push model, a CI server reaches into the cluster with powerful credentials. In the pull model, an agent already inside the cluster fetches the desired state from Git. The cluster never needs to accept deployments from outside, and Jenkins never holds an admin token.

![Two columns that end at one node. Left column, the pull model: a yellow node, a reviewed commit in Git, leads to a black node, Argo CD in the cluster, which fetches and applies. Right column, the push model: a grey node, Jenkins holds an admin token, leads to oc apply from outside, with the API open to CI. Both columns point to the OpenShift API server for the results-prod namespace.](../images/openshift-gitops-principles/1796032016783-260735263.png)

*Both models reach the same API server. Only one of them needs to hand cluster admin rights to an outside system.*

On OpenShift, the operator creates a default Argo CD instance named `openshift-gitops` in the namespace of the same name. Before it can manage an application namespace, that namespace needs a label:

```bash
oc label namespace results-prod argocd.argoproj.io/managed-by=openshift-gitops
```

*Lets the openshift-gitops Argo CD instance create and update objects in results-prod.*

```plaintext
namespace/results-prod labeled
```

Then an Application tells Argo CD which Git folder to pull and where to apply it:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: results-api-prod
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://github.com/shikshanet/platform-gitops.git
    targetRevision: main
    path: environments/prod/results-api
  destination:
    server: https://kubernetes.default.svc
    namespace: results-prod
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

*automated turns on pulling and applying. prune removes objects deleted from Git. selfHeal reverts manual changes.*

The Jenkins job now ends by opening a pull request against `platform-gitops`. It has write access to one repository and no access to any cluster.

---

## 5. Principle 4: Continuously Reconciled

Pulling once is not enough. The agent has to keep comparing Git with the live cluster, forever. Argo CD checks Git every three minutes by default (the `timeout.reconciliation` setting), and a Git webhook makes it react within seconds of a merge. It also watches the live objects, so a manual edit is noticed almost immediately.

![A reconciliation loop from top to bottom. A yellow node, desired state in Git on the main branch, and a white node, live state, what OpenShift runs, both feed into Compare, Git against live objects. Compare leads to two results: Synced, nothing to do, watch again, in white, and OutOfSync, drift or a new commit, in yellow. OutOfSync leads to a black final node, apply Git state, so the cluster matches Git again.](../images/openshift-gitops-principles/1796032018377-816629529.png)

*The loop never stops. A new commit and a manual edit look the same to it: a difference to remove.*

To see this, Charvi ran `oc scale` by hand on staging, with self heal switched off for the test, and checked the Application. The output below is from an OpenShift 4.x cluster; names and counts will differ on yours.

```bash
oc scale deployment/results-api --replicas=9 -n results-staging
oc get applications.argoproj.io -n openshift-gitops
```

```plaintext
NAME                  SYNC STATUS   HEALTH STATUS
results-api-prod      Synced        Healthy
results-api-staging   OutOfSync     Healthy
```

With the `argocd` CLI logged in, `argocd app diff` shows exactly what drifted. Lines starting with `<` are the live cluster and lines starting with `>` are Git:

```bash
argocd app diff openshift-gitops/results-api-staging
```

```plaintext
===== apps/Deployment results-staging/results-api ======
161c161
<   replicas: 9
---
>   replicas: 4
```

With `selfHeal: true` turned back on, the same `oc scale` was undone within seconds and the Application returned to Synced.

> **Note**
> 
> Synced and Healthy are different questions. Synced asks whether the cluster matches Git. Healthy asks whether the objects actually work, for example whether all pods of a Deployment are ready. A broken image can be Synced and Degraded at the same time.

---

## 6. The Four Principles at a Glance

| Principle | What it means | How OpenShift GitOps does it | Quick check it is true |
|---|---|---|---|
| Declarative | State is data, not steps | YAML, Kustomize overlays, Helm values | Can you rebuild the namespace only from Git? |
| Versioned and immutable | Full history, nothing rewritten | Git with protected main, image digests | Does git log explain every prod change? |
| Pulled automatically | Agent fetches the state itself | Argo CD running inside the cluster | Does CI hold any cluster credentials? |
| Continuously reconciled | Drift is found and fixed | Automated sync with selfHeal and prune | What happens 30 seconds after an oc edit? |

---

## 7. Charvi's Results Day, Replayed Properly

Charvi spent three weeks fixing the principles rather than the tool. The next results day went like this.

1. **Capture reality:** export every live Deployment with `oc get -o yaml`, strip cluster generated fields and commit it, so the 12 replicas and `CACHE_TTL=30` became reviewed decisions.
2. **Pin images:** replace tags with digests in every production overlay.
3. **Remove push access:** delete the Jenkins cluster admin token and let the pipeline open pull requests only.
4. **Turn on reconciliation:** enable automated sync with `prune` and `selfHeal` on all 22 Applications.
5. **Plan the spike in Git:** two days before results, a pull request raised replicas to 16, reviewed by two people and merged.
6. **Scale back the same way:** after the rush, a second commit returned replicas to 4. Nothing was left behind for a later job to undo.

Peak load that day was about 4 lakh students in 15 minutes. Page loads stayed under one second, and the auditor's finding was closed with a link to the deleted token and the repository settings.

> 💡 **What changed**
> 
> Argo CD was the same version on the same cluster. What changed was that every change now started as a commit, nothing outside the cluster could push, and the cluster was constantly pulled back to Git. The tool only delivers GitOps when all four principles hold.

---

## 8. Common Myths

**✅ Pros**

- Reality: GitOps is a set of principles; Argo CD is one tool that can follow them.
- Reality: CI still builds, tests and scans; it simply stops deploying directly.
- Reality: emergency changes go in as fast reviewed commits, which are also easy to revert.
- Reality: secrets stay out of Git, through Sealed Secrets or the External Secrets Operator.

**❌ Cons**

- Myth: installing Argo CD means you are doing GitOps.
- Myth: GitOps replaces your CI pipeline.
- Myth: in an outage you have to bypass Git with oc edit.
- Myth: GitOps means storing passwords in a Git repository.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Manual sync only | Git and cluster drift apart between clicks | Use automated sync with selfHeal |
| CI keeps running oc apply | Two writers fight over the same objects | Let CI open pull requests only |
| Tags like latest in Git | Image changes while Git stays the same | Pin image digests |
| Committing straight to main | No review, no real audit trail | Protect main and require pull requests |
| Replicas in Git with an HPA | Argo CD and the autoscaler keep fighting | Remove replicas or use ignoreDifferences |

---

## 10. Interview Questions on This Topic

Expect at least one principles question in any OpenShift or Kubernetes platform interview that mentions Argo CD.

| Question | What a strong answer includes |
|---|---|
| What are the GitOps principles? | Declarative, versioned and immutable, pulled automatically, continuously reconciled |
| Push versus pull deployment? | Pull keeps credentials inside the cluster and reconciles; push only applies once |
| What is drift? | Live state differing from Git, shown as OutOfSync, fixed by self heal |
| Synced versus Healthy? | Synced compares with Git; Healthy checks the objects really work |
| Why pin digests? | Tags can move, digests cannot, so a commit maps to one exact image |

#### A weak answer and a strong one

> GitOps means we use Git and Argo CD to deploy our applications to OpenShift.

> GitOps rests on four principles: state is declarative, versioned and immutable in Git, pulled by an agent inside the cluster and continuously reconciled. At my last job we had Argo CD but still pushed from Jenkins with an admin token, so drift kept coming back. We removed the token, pinned digests and enabled selfHeal, and manual edits now revert within seconds.

The strong answer names all four principles and shows the candidate knows a tool alone is not enough.

---

## 11. Try This Today

You can see all four principles in about 30 minutes on a laptop with Docker, for free.

- **Create a cluster:** install kind and run `kind create cluster --name gitops-lab`.
- **Install Argo CD:** `kubectl create namespace argocd`, then `kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml`.
- **Fork a repo:** fork `argoproj/argocd-example-apps` on GitHub and create an Application pointing at its `guestbook` folder with automated sync and selfHeal.
- **Break it:** run `kubectl scale deployment guestbook-ui --replicas=5` and watch it return to Git's value.
- **Change it properly:** edit replicas in your fork, commit, and watch Argo CD apply it on its own.

If you have OpenShift Local or a lab cluster, install the Red Hat OpenShift GitOps operator from OperatorHub and repeat the steps against the `openshift-gitops` instance.

---

## 12. Key Takeaways

- GitOps is four principles: declarative, versioned and immutable, pulled automatically and continuously reconciled.
- Installing Argo CD does not make a setup GitOps if CI still pushes or sync is manual.
- Pin image digests so one commit always means one exact image.
- Pull keeps cluster credentials inside the cluster; CI only opens pull requests.
- Self heal turns manual drift into a short lived event instead of a hidden time bomb.
- Next up is **Application**, which takes apart the Argo CD Application resource field by field: source, destination, project and sync policy.
