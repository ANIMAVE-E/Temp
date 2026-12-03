# Git-based environments

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-git-based-environments

Esha was the platform engineer for an insurance tech startup in Pune. Their quote API priced motor insurance for about 40,000 customers a day and ran on OpenShift in three namespaces: dev, staging and prod. The team had already moved to OpenShift GitOps, so Argo CD deployed everything from a Git repo called `quote-config`. The repo had three long lived branches named `dev`, `staging` and `prod`, one per environment.

It worked for a few months. Then the branches drifted. By the time Esha counted, `dev` had 63 commits that were never on `prod`, and `prod` had 4 hotfixes that were never merged back. One Thursday a routine merge from `staging` into `prod` also carried a ConfigMap change that pointed `PRICING_URL` at the dev pricing service. For 2 hours and 10 minutes, customers got quotes priced from test data, and 1,900 quotes had to be recalculated by hand.

Nobody had done anything careless. The layout itself hid the differences between environments inside merge history. This lesson is about the layout Esha moved to, where every environment is a plain folder on one branch and every difference is visible in a single file.

![Map of this topic. A black header node reads Git-based environments and points to six parts. The core idea, one folder per environment. Argo CD wiring, an Application for each. Three layouts, branch, folder or repo. ApplicationSet, one file for all environments. Base and overlays, the Kustomize differences. Promotion by PR, Esha's one line release.](../images/openshift-git-based-environments/1796031977065-942314140.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Git-based Environments Mean

> 💡 **In one line**
> 
> A Git-based environment is one where the desired state of dev, staging or prod lives as files in Git, and a GitOps controller such as Argo CD keeps each cluster namespace matching its own set of files.

In the previous topic you saw declarative configuration: you describe what should exist and let a controller make it so. Git-based environments take that one step further. Each environment gets its own clearly separated description in Git, and the only way to change an environment is to change those files.

On OpenShift the controller is usually **Red Hat OpenShift GitOps**, the operator that installs Argo CD. Its default instance lives in the `openshift-gitops` namespace. You point one Argo CD **Application** at each environment's files, and Argo CD compares what is in Git with what is running.

- **Single source of truth:** if it is not in Git, it is not part of the environment.
- **Audit trail for free:** `git log overlays/prod` tells you every change to production, who made it and when.
- **Reproducible:** losing a namespace or a whole cluster means pointing Argo CD at the same folder again.

---

## 2. Three Ways to Lay Out Environments in Git

Teams usually pick one of three layouts. Esha's team had picked the first one, which is the one most GitOps practitioners now advise against.

| Layout | How it works | Good for | Main problem |
|---|---|---|---|
| Branch per environment | dev, staging and prod branches; promote by merging | Feels familiar to developers | Branches drift; merges carry unrelated changes |
| Folder per environment | One branch; overlays/dev, overlays/staging, overlays/prod | Most teams, one to ten services | Prod folder needs its own review rules |
| Repo per environment | A separate config repo per environment | Strict separation, regulated teams | More repos to keep in step |

With folders, the question "what is different in prod?" has a direct answer: compare two folders. With branches, the same question needs a `git diff dev..prod` across hundreds of commits, and the answer mixes real differences with changes that simply have not been merged yet.

> **Note**
> 
> Keep application source code and environment configuration in separate repos. The app repo builds images; the config repo says which image each environment runs. That way a config change does not trigger a rebuild, and an image build does not rewrite production.

---

## 3. Base and Overlays With Kustomize

The folder layout works well with **Kustomize**, which is built into the `oc` and `kubectl` clients and supported natively by Argo CD. You write the shared manifests once in `base/`, then each overlay lists only what is different.

```bash
tree quote-config
```

*The layout Esha moved to. Every environment is a sibling folder on the main branch.*

```plaintext
quote-config
├── base
│   ├── deployment.yaml
│   ├── kustomization.yaml
│   ├── route.yaml
│   └── service.yaml
└── overlays
    ├── dev
    │   └── kustomization.yaml
    ├── prod
    │   ├── kustomization.yaml
    │   └── resources.yaml
    └── staging
        └── kustomization.yaml

6 directories, 8 files
```

![Flow from top to bottom. A black node, the quote-config repo with only the main branch, points to a yellow node, the base folder holding the Deployment, Service and Route. The base feeds three overlay folders: overlays dev with debug logs and a release candidate image, overlays staging with 2 replicas and the next release, and overlays prod with 4 replicas and a tested image. Each overlay deploys to its own namespace: quote-dev and quote-staging in grey, and quote-prod in black.](../images/openshift-git-based-environments/1796031977977-518980397.png)

*One base, three small overlays, three namespaces. Every difference between environments sits in an overlay file.*

The base kustomization simply lists the shared files:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
  - service.yaml
  - route.yaml
```

*base/kustomization.yaml*

---

## 4. What Goes Inside an Overlay

Here is the production overlay. Read it slowly, because every line is a deliberate difference from the base.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: quote-prod
resources:
  - ../../base
images:
  - name: quay.io/example/quote-api
    newTag: 1.8.2
replicas:
  - name: quote-api
    count: 4
configMapGenerator:
  - name: quote-api-config
    literals:
      - LOG_LEVEL=warn
      - PRICING_URL=https://pricing.prod.internal
patches:
  - path: resources.yaml
```

*overlays/prod/kustomization.yaml*

- **namespace:** puts every resource into `quote-prod`, so a prod file can never land in dev by accident.
- **images:** pins the exact image tag for this environment. Promotion is mostly a change to this one line.
- **replicas:** scales the Deployment to 4 pods without copying the whole Deployment.
- **configMapGenerator:** builds the ConfigMap with a hash suffix in its name, so any config change rolls the pods automatically.
- **patches:** applies a small strategic merge patch, here bigger CPU and memory requests for prod.

Before you commit, render the overlay locally and read what Argo CD will apply. This works without a cluster:

```bash
oc kustomize overlays/prod | grep -E 'namespace:|image:|replicas:|name: quote-api-config'
```

```plaintext
  name: quote-api-config-hc57dbhbb4
  namespace: quote-prod
  namespace: quote-prod
  namespace: quote-prod
  replicas: 4
            name: quote-api-config-hc57dbhbb4
        image: quay.io/example/quote-api:1.8.2
  namespace: quote-prod
```

That output comes from Kustomize 5 on the base above; the hash suffix will differ for your values. Notice that the Deployment's reference to the ConfigMap was renamed to the hashed name automatically. Had Esha's team been able to run this one command on the bad merge, the dev `PRICING_URL` would have been staring at them.

---

## 5. Wiring Each Folder to Argo CD

The default OpenShift GitOps instance can only manage namespaces that opt in. Create the three projects and label them so the `openshift-gitops` instance gets permission to deploy there:

```bash
for env in dev staging prod; do
  oc new-project "quote-${env}"
  oc label namespace "quote-${env}" argocd.argoproj.io/managed-by=openshift-gitops
done
```

Then each environment gets an Application that points at its folder. All three Applications track the same `main` branch; only `path` and the destination namespace change.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: quote-api-staging
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://github.com/example/quote-config.git
    targetRevision: main
    path: overlays/staging
  destination:
    server: https://kubernetes.default.svc
    namespace: quote-staging
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

*One Application per environment folder.*

Production often gets a stricter sync policy, approval rules and even a separate cluster. That is the subject of the next topic, so here we keep the wiring the same for all three.

---

## 6. One ApplicationSet for Every Environment

Writing three nearly identical Applications is fine. Writing thirty for ten services is not. An **ApplicationSet** with the Git directory generator scans the repo and creates one Application per matching folder.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: quote-api
  namespace: openshift-gitops
spec:
  goTemplate: true
  goTemplateOptions: ["missingkey=error"]
  generators:
    - git:
        repoURL: https://github.com/example/quote-config.git
        revision: main
        directories:
          - path: overlays/*
  template:
    metadata:
      name: 'quote-api-{{.path.basename}}'
    spec:
      project: default
      source:
        repoURL: https://github.com/example/quote-config.git
        targetRevision: main
        path: '{{.path.path}}'
      destination:
        server: https://kubernetes.default.svc
        namespace: 'quote-{{.path.basename}}'
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
```

*With goTemplate on, .path.path is the full folder path and .path.basename is the last part, such as staging.*

![Two rows. Top row from left to right: the Git generator, in yellow, scans overlays star. The folders found are dev, staging and prod. The template is filled once per folder. Second row: Applications are created, quote-api-dev and the others, in yellow, and then Argo CD syncs each one into its own namespace, shown in black.](../images/openshift-git-based-environments/1796031978777-33099113.png)

*Add a folder, get an environment. Delete a folder, and the ApplicationSet removes that Application.*

```bash
oc get applications -n openshift-gitops
```

```plaintext
NAME                SYNC STATUS   HEALTH STATUS
quote-api-dev       Synced        Healthy
quote-api-prod      Synced        Healthy
quote-api-staging   Synced        Healthy
```

That is how the list looks a minute after the ApplicationSet is applied on a cluster with OpenShift GitOps installed. A new `overlays/perf` folder would show up as `quote-api-perf` on the next scan, deploying into a `quote-perf` namespace that you create and label first.

---

## 7. Promotion Is a Pull Request

With folders, moving a release from staging to prod is a small, reviewable edit. Esha's team now promotes like this:

1. **Branch:** start a short lived branch from `main`, for example `promote-quote-1.9.0-prod`.
2. **Change one line:** set the image tag in `overlays/prod/kustomization.yaml`, by hand, with `sed` or with `kustomize edit set image`.
3. **Render:** run `oc kustomize overlays/prod` and check the output.
4. **Open a pull request:** the diff shows exactly one changed tag and nothing else.
5. **Review:** a `CODEOWNERS` rule makes the platform leads approve anything under `overlays/prod/`.
6. **Merge:** Argo CD sees the new commit on `main` and syncs only `quote-api-prod`.

```bash
git switch -c promote-quote-1.9.0-prod
sed -i 's/newTag: 1.8.2/newTag: 1.9.0/' overlays/prod/kustomization.yaml
git diff
```

*Run from the repo root on a Linux shell or CI runner. On a Mac, BSD sed needs sed -i '' instead.*

```plaintext
diff --git a/overlays/prod/kustomization.yaml b/overlays/prod/kustomization.yaml
index 1d78cc1..391810f 100644
--- a/overlays/prod/kustomization.yaml
+++ b/overlays/prod/kustomization.yaml
@@ -5,7 +5,7 @@ resources:
   - ../../base
 images:
   - name: quay.io/example/quote-api
-    newTag: 1.8.2
+    newTag: 1.9.0
 replicas:
   - name: quote-api
     count: 4
```

That is the whole release. A reviewer sees one changed tag in the prod folder and nothing else, which makes approval quick and honest.

> 💡 **Why this fixes Esha's Thursday**
> 
> With branches, a merge carries everything that happened on the source branch. With folders, a promotion carries only the lines you changed. The dev PRICING_URL lives in overlays/dev and simply has no path into prod.

---

## 8. Common Myths

**✅ Pros**

- Reality: one main branch with a folder per environment is simpler to review and has nothing to merge back.
- Reality: overlays hold only differences, so most files exist once in base.
- Reality: CODEOWNERS and branch protection give prod its own approvers inside one repo.
- Reality: environments can live in namespaces on one cluster or on separate clusters with the same layout.

**❌ Cons**

- Myth: every environment needs its own long lived branch.
- Myth: folders mean copying every YAML file three times.
- Myth: you need a separate repo before prod can have stricter rules.
- Myth: Git-based environments only work with one cluster per environment.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long lived branch per environment | Branches drift and merges carry hidden changes | One branch, one folder per environment |
| Copying full manifests into each folder | A fix lands in dev and is forgotten in prod | Shared files in base, differences in overlays |
| Using the latest image tag | Two environments run different code under one name | Pin an exact tag or digest per overlay |
| Forgetting the managed-by label | Argo CD fails with a forbidden error in the namespace | Label each target namespace for openshift-gitops |
| Editing resources with oc edit | Self heal reverts it, or the cluster drifts from Git | Change the overlay and open a pull request |
| Committing plain Secrets to the config repo | Credentials leak to anyone who can read the repo | Use Sealed Secrets or an external secret store |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you represent environments in GitOps? | Folder per environment on one branch, base and overlays, one Application each |
| Why avoid branch per environment? | Drift, painful merges, hotfixes not merged back, unclear real differences |
| How do you promote to prod? | Pull request changing the prod overlay image tag, review, merge, Argo CD syncs |
| How do you stop 30 Applications getting out of hand? | ApplicationSet with a Git directory or list generator |
| Where do app code and config live? | Separate repos; CI builds images, the config repo picks versions |

#### A weak answer and a strong one

> We keep a dev branch and a prod branch, and when dev is ready we merge it into prod and Argo CD deploys it.

> We keep one config repo with a base and an overlay folder per environment, all on main. An ApplicationSet creates one Argo CD Application per overlay. Promotion is a pull request that changes the image tag in the prod overlay, with CODEOWNERS approval. We moved off branch per environment after a staging merge carried a dev ConfigMap value into prod; with folders that change has no path to prod.

The strong answer names the layout, the tool that wires it up, the promotion flow and a real reason for the choice.

---

## 11. Try This Today

You can do all of this for free with the Developer Sandbox for Red Hat OpenShift, or locally with OpenShift Local. The rendering part needs no cluster at all.

- **Build the repo:** create `base/` with a Deployment and Service, and `overlays/dev` and `overlays/prod` that change the image tag and replica count.
- **Render both:** run `oc kustomize overlays/dev` and `oc kustomize overlays/prod`, then diff the two outputs.
- **Promote:** change the prod tag on a branch and read the `git diff`. It should be one line.
- **If you have a cluster with OpenShift GitOps:** apply the ApplicationSet above, then add an `overlays/qa` folder and watch a new Application appear.

---

## 12. Key Takeaways

- Git-based environments keep each environment's desired state as files in Git, and Argo CD keeps the cluster matching them.
- Folder per environment on one branch beats branch per environment, because differences stay visible and nothing needs merging back.
- Kustomize base and overlays keep shared manifests in one place and each environment's differences small.
- An ApplicationSet with the Git directory generator creates one Application per environment folder.
- Promotion is a reviewed pull request that usually changes one image tag. Esha's team now releases in about 12 minutes with no surprise config.
- Next up is **Dev/Staging/Production**, which sets different sync rules, approvals and safety checks for each of those three stages.
