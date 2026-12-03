# Helm with GitOps

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-with-gitops

Harsh ran the platform team at a food delivery startup in Hyderabad. Fourteen microservices lived on four OpenShift clusters, and every one was deployed by a Jenkins job that ran `helm upgrade` with a long list of `--set` flags. Jenkins held cluster admin tokens for all four clusters. It worked, mostly.

Two weeks before a big festive sale, someone on the night shift ran `helm upgrade payments --set replicaCount=2` on production to save cost during a quiet hour and forgot to change it back. Nothing in Git showed the change. On sale night traffic jumped to 9,000 orders a minute, two pods could not keep up, and checkout returned 503 errors for 11 minutes. The finance team estimated about 6 lakh rupees in lost orders.

The post mortem had one question nobody could answer: what was actually running in production, and who changed it? Harsh's answer was to stop letting people and scripts push Helm releases at all, and let Git decide instead.

![Map of this topic. At the top is a black header node, Helm with GitOps. It points to six parts in a dashed box. How Argo CD renders: helm template, then apply. Promoting releases: a pull request per change. Repo layout: chart and values per environment. What changes: hooks, lookup and rollback. The Application: one YAML per environment. Interview questions: what they really ask.](../images/openshift-helm-with-gitops/1796031484542-842104357.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Helm With GitOps Means

> 💡 **In one line**
> 
> Helm with GitOps means the chart version and the values for every environment live in Git, and a controller in the cluster, Argo CD on OpenShift, renders the chart and keeps the cluster matching Git, instead of a person or a CI job running helm upgrade.

On OpenShift, the supported GitOps tool is **Red Hat OpenShift GitOps**, an operator that installs Argo CD. By default it creates an Argo CD instance called `openshift-gitops` in the `openshift-gitops` namespace, with a web console you open from the application launcher in the OpenShift console.

Helm still does what it is good at: packaging and templating. GitOps adds what Helm alone lacks: a single source of truth, an audit trail in Git history, and a controller that notices drift and fixes it.

---

## 2. How Argo CD Runs a Helm Chart

This is the part that surprises most people. Argo CD does not run `helm install`. Its repo server renders the chart with the equivalent of `helm template`, and its application controller applies the plain manifests like any other YAML.

![Flow in two rows. Top row: the Git repo with chart and values goes to the repo server, in yellow, which runs helm template and produces plain manifests such as a Deployment and a Route. Bottom row: the application controller, in yellow, diffs the live cluster against Git and applies changes to the OpenShift project, shown in black as Synced and Healthy.](../images/openshift-helm-with-gitops/1796031485644-785409722.png)

*Helm is only the template engine here. Argo CD owns the deploy.*

- **No Helm release:** there are no `sh.helm.release.v1` Secrets, and `helm list` shows nothing. Argo CD tracks resources with its own tracking annotation.
- **Continuous reconcile:** every few minutes Argo CD renders again and compares. With `selfHeal` on, a manual change is reverted.
- **Sync and health:** *Synced* means live objects match Git. *Healthy* means Deployments are rolled out and pods are ready.

---

## 3. A Repo Layout That Scales

Harsh split the work into two repos. The chart is versioned and published to a Helm repository. A separate config repo holds the values for each environment and the Argo CD Applications.

```plaintext
platform-config/
  apps/
    payments-staging.yaml
    payments-prod.yaml
  environments/
    staging/payments-values.yaml
    prod/payments-values.yaml
payments-chart/
  Chart.yaml
  values.yaml
  templates/
    deployment.yaml
    service.yaml
    route.yaml
```

*Chart code changes rarely. Values change on every release.*

```yaml
replicaCount: 6
image:
  repository: quay.io/example-org/payments
  tag: "8c41d2e"
resources:
  requests:
    cpu: 500m
    memory: 768Mi
route:
  host: payments.apps.prod.example.in
```

*environments/prod/payments-values.yaml. Only what differs from the chart defaults. The image tag is the line that changes most.*

Keep values files small. If prod and staging values are 90% the same, that duplication belongs in the chart's own `values.yaml`.

---

## 4. The Argo CD Application

An `Application` tells Argo CD what to render and where to put it. This one pulls the chart from a Helm repository and the values from the config repo, using the multiple sources feature.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: payments-prod
  namespace: openshift-gitops
spec:
  project: default
  sources:
    - repoURL: https://charts.example.in
      chart: payments
      targetRevision: 3.4.1
      helm:
        releaseName: payments
        valueFiles:
          - $values/environments/prod/payments-values.yaml
    - repoURL: https://github.com/example-org/platform-config.git
      targetRevision: main
      ref: values
  destination:
    server: https://kubernetes.default.svc
    namespace: payments
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

*apps/payments-prod.yaml*

- **sources:** the first source is the chart, pinned to version 3.4.1. The second is the config repo, given the name `values` with `ref`.
- **$values:** points the value file path at the root of that second source.
- **releaseName:** sets `.Release.Name`. Without it Argo CD uses the Application name, which changes resource names.
- **automated, prune, selfHeal:** sync on every Git change, delete what was removed from Git, and undo manual edits.

The default instance can only manage namespaces that allow it. Label the target namespace, then create the Application. The output below is from an OpenShift 4 cluster with OpenShift GitOps installed; names will differ.

```bash
oc label namespace payments argocd.argoproj.io/managed-by=openshift-gitops
oc apply -f apps/payments-prod.yaml
oc get applications.argoproj.io -n openshift-gitops
helm list -n payments
```

```plaintext
namespace/payments labeled
application.argoproj.io/payments-prod created
NAME               SYNC STATUS   HEALTH STATUS
payments-prod      Synced        Healthy
payments-staging   Synced        Healthy
NAME	NAMESPACE	REVISION	UPDATED	STATUS	CHART	APP VERSION
```

*The last line matters: helm list is empty because Argo CD never creates a Helm release.*

> **Note**
> 
> Pin `targetRevision` to an exact chart version in production. A range like `3.*` means a chart publish can change production without any commit in the config repo.

---

## 5. Promoting a Release Through Git

With GitOps, a release is a commit. CI builds the image and opens a pull request that changes one line in a values file. A human or a policy approves it, and Argo CD does the rest.

![Release flow in two rows. Top row: CI builds the image and pushes it to Quay. A pull request, in yellow, bumps image.tag in the values file. Review and merge updates main. Bottom row: Argo CD notices the change, in yellow, polling every three minutes by default, and rolls out new pods with a rolling update, shown in black.](../images/openshift-helm-with-gitops/1796031486958-592774693.png)

*Nobody needs cluster credentials to release. They need permission to merge.*

```yaml
name: release-payments
on:
  push:
    branches: [main]
    paths: ["services/payments/**"]
permissions:
  contents: read
jobs:
  build-and-bump:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Build and push image
        env:
          QUAY_USER: ${{ secrets.QUAY_USER }}
          QUAY_TOKEN: ${{ secrets.QUAY_TOKEN }}
        run: |
          TAG="${GITHUB_SHA::7}"
          echo "$QUAY_TOKEN" | docker login quay.io -u "$QUAY_USER" --password-stdin
          docker build -t "quay.io/example-org/payments:$TAG" services/payments
          docker push "quay.io/example-org/payments:$TAG"
      - uses: actions/checkout@v4
        with:
          repository: example-org/platform-config
          token: ${{ secrets.CONFIG_REPO_TOKEN }}
          path: config
      - name: Open pull request for staging
        working-directory: config
        env:
          GH_TOKEN: ${{ secrets.CONFIG_REPO_TOKEN }}
        run: |
          TAG="${GITHUB_SHA::7}"
          yq -i ".image.tag = \"$TAG\"" environments/staging/payments-values.yaml
          git config user.name "release-bot"
          git config user.email "release-bot@users.noreply.github.com"
          git switch -c "payments-$TAG"
          git commit -am "payments: staging image $TAG"
          git push origin "payments-$TAG"
          gh pr create --base main --title "payments $TAG to staging" --body "Image built from $GITHUB_SHA"
```

*.github/workflows/release-payments.yml in the service repo. It never talks to the cluster.*

```plaintext
Login Succeeded
8c41d2e: digest: sha256:5f0c9a1e7b3d24c8a6e2f91b0d47c3a8e5b19f62d7a04c8e3b6f1a29d5c7e840 size: 2417
Switched to a new branch 'payments-8c41d2e'
[payments-8c41d2e 1b7e0a4] payments: staging image 8c41d2e
 1 file changed, 1 insertion(+), 1 deletion(-)
https://github.com/example-org/platform-config/pull/412
```

*Trimmed output from a GitHub Actions run on ubuntu-24.04; the digest, commit and PR number will differ.*

Promotion to production is a second, smaller pull request that copies the tested tag into `environments/prod/payments-values.yaml`. Argo CD polls Git every three minutes by default, and a Git webhook makes it near instant.

---

## 6. What Changes When Argo CD Renders Your Chart

Because there is no real Helm release, some Helm features behave differently. Check each one before migrating a chart.

| Helm feature | With the helm CLI | Under Argo CD |
|---|---|---|
| Release history | Secrets per revision, helm history | Git history is the history |
| helm rollback | Rolls back to a stored revision | Revert the Git commit; argocd app rollback is blocked while auto sync is on |
| pre-install and pre-upgrade hooks | Run on install or upgrade only | Both become PreSync and run on every sync |
| post-install and post-upgrade hooks | Run after install or upgrade | Both become PostSync |
| lookup function | Reads live cluster objects | Returns nothing, since rendering has no cluster access |
| helm list and helm status | Show the release | Show nothing; use the Argo CD console or CLI |

The hook row bites most often. A database migration Job written as a `pre-install` hook will run before every sync under Argo CD. Make such jobs safe to repeat, or use Argo CD's own annotations so the intent is clear.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: payments-db-migrate
  annotations:
    argocd.argoproj.io/hook: PreSync
    argocd.argoproj.io/hook-delete-policy: BeforeHookCreation
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: quay.io/example-org/payments:8c41d2e
          command: ["/app/migrate", "--up"]
```

*A migration Job as an Argo CD PreSync hook. BeforeHookCreation deletes the old Job before the next run creates a new one.*

#### Argo CD or Flux

Flux, the other popular GitOps tool, has a `HelmRelease` resource that uses the Helm SDK, so it creates real releases and runs Helm hooks normally. On OpenShift, Argo CD is the one Red Hat ships and supports through OpenShift GitOps, so most teams use it.

---

## 7. Harsh's Migration, Step by Step

1. **Install Red Hat OpenShift GitOps** from OperatorHub on all four clusters.
2. **Capture reality:** run `helm get values payments -n payments` on each cluster and commit the results as environment values files.
3. **Publish the chart** to an internal Helm repository with a fixed version, 3.4.1.
4. **Create one Application per service per cluster**, first with manual sync, and check that the diff is empty.
5. **Turn on automated sync with selfHeal**, then remove the old Helm release records once Argo CD owns every object.
6. **Remove the Jenkins cluster admin tokens** and replace the deploy job with the pull request workflow.

Step five needs care. A plain `helm uninstall` deletes the resources it created, which would take the service down. Harsh's team instead deleted only Helm's own records with `oc delete secret -n payments -l owner=helm,name=payments`. Helm forgets the release, and every object keeps running under Argo CD.

> 💡 **What changed**
> 
> Three weeks later a tired engineer scaled payments down by hand during a quiet hour again. Argo CD put it back to six replicas in under three minutes, and the console showed exactly which field had drifted. The next sale ran at 11,000 orders a minute with no checkout errors.

---

## 8. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Argo CD only uses Helm to render, so there is no Helm release in the cluster.
- Reality: Git is the rollback tool. Revert the commit and Argo CD syncs the old state.
- Reality: CI still builds and tests. It just stops deploying directly.
- Reality: Helm and GitOps work together. The chart stays, the deploy method changes.

**❌ Cons**

- Myth: Argo CD runs helm install, so helm list shows the app.
- Myth: helm rollback is still the fastest way back.
- Myth: GitOps replaces your CI pipeline.
- Myth: you must rewrite Helm charts as plain YAML to use GitOps.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Floating chart version like 3.* | Prod changes without a config commit | Pin an exact targetRevision |
| Keeping the Jenkins helm upgrade job | Two tools fight over the same objects | Remove direct deploys once Argo CD owns the app |
| Relying on lookup for generated secrets | A new value on every sync | Use External Secrets or a pre created Secret |
| Non repeatable pre-install hooks | Job runs on every sync and fails | Make hooks idempotent or use Argo CD hook annotations |
| Forgetting releaseName | Resource names change and pods get recreated | Set helm.releaseName to the old release name |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Argo CD deploy a Helm chart? | Renders with helm template in the repo server, applies manifests, no Helm release |
| How do you roll back under GitOps? | Git revert; argocd app rollback needs auto sync off |
| How do you handle per environment values? | Values files per env in Git, multiple sources with ref and $values |
| What happens to Helm hooks in Argo CD? | Mapped to PreSync and PostSync; pre-install runs on every sync |
| How do you stop manual drift? | Automated sync with selfHeal, no cluster write access for humans |

#### A weak answer and a strong one

> We use Argo CD to run helm install from Git, and if something breaks we do helm rollback.

> Argo CD renders the chart with helm template and applies the output, so there is no Helm release and helm rollback does not apply. We pin the chart version, keep values per environment in a config repo and use multiple sources to combine them. A release is a pull request that bumps the image tag. Rollback is a Git revert, and selfHeal undoes manual drift, which is exactly what fixed our sale night incident.

The strong answer shows the candidate knows how Argo CD uses Helm under the hood, and that knowledge is what interviewers are testing.

---

## 10. Try This Today

This takes about 40 minutes and costs nothing on the Developer Sandbox for Red Hat OpenShift or a local kind cluster with Argo CD installed.

- **Make a chart repo:** run `helm create demo` and push it to a public GitHub repo with a `values-dev.yaml`.
- **Create an Application:** point `path` at the chart, list `values-dev.yaml` under `helm.valueFiles`, and turn on automated sync with selfHeal.
- **Prove there is no release:** run `helm list` in the target namespace and see it empty.
- **Test drift:** scale the Deployment by hand with `oc scale` and watch Argo CD set it back. Then change `replicaCount` in Git and watch it roll out.

---

## 11. Key Takeaways

- With GitOps, Git holds the chart version and the values for every environment, and Argo CD keeps the cluster matching it.
- Argo CD renders charts with helm template and applies the output, so there is no Helm release and helm list is empty.
- Multiple sources with ref and $values let you keep charts and environment values in separate repos.
- A release is a pull request, and a rollback is a Git revert.
- Hooks, lookup and rollback behave differently under Argo CD, so test each one before migrating.
- Next up is **Templates**, which starts the configuration and deployment management module with OpenShift's own Template objects, the parameterised manifests that existed before Helm.
