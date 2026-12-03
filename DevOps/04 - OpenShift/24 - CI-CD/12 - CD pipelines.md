# CD pipelines

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cd-pipelines

Harsh was the only DevOps engineer at an online grocery company in Gurugram that handles around 2 lakh orders a day. The 14 services ran on OpenShift, and a Tekton CI pipeline already built every commit into an image. Deployments were another story. A developer would copy an image tag from Slack and run `oc set image` from their laptop against staging, and later against production.

One Friday at 7:40 PM, a tag built from a half finished feature branch went to production instead of the release build. Checkout returned errors for 26 minutes, roughly 3,000 orders were lost, worth about ₹18 lakh, and it took the team 40 minutes just to work out which tag was running and who had changed it. Staging, meanwhile, was four versions behind production, so nobody had even tested the broken build there. On Monday Harsh started building a proper CD pipeline.

![Map of this topic. A black header node says CD pipelines and points to six parts. What CD means: delivery versus deployment. Push or pull: Tekton and Argo CD. The config repo, with Kustomize overlays. Promotion through dev, stage and prod. Verify and roll back, with rollout status and git revert. And interview questions, what they really ask.](../images/openshift-cd-pipelines/1796032096213-201607568.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CD Pipeline Is

> 💡 **In one line**
> 
> A CD pipeline is the automated path that takes an image your CI pipeline already built and tested, deploys that exact image to each environment in order, checks that it is healthy, and records every change so it can be traced and rolled back.

CI answers "is this commit good?". CD answers "get the good build running, safely, everywhere it needs to be". The CD pipeline never rebuilds anything. It moves one image, identified by a tag or digest, from dev to stage to production.

Two terms get mixed up a lot:

- **Continuous delivery:** every good build is ready to go to production, but a human approves the final step.
- **Continuous deployment:** every good build goes all the way to production with no human step, as long as the checks pass.

Most Indian product companies, banks and insurers run continuous delivery: automatic up to staging, a reviewed approval for production. That is what Harsh built.

---

## 2. Push or Pull: Two Ways to Deploy

On OpenShift you have two tools for CD, and they work in opposite directions.

|  | Push model (Tekton runs oc) | Pull model (GitOps with Argo CD) |
|---|---|---|
| Who changes the cluster | A pipeline task with cluster credentials | Argo CD inside the cluster, reading Git |
| Source of truth | Whatever the last pipeline applied | The config repository in Git |
| Drift from manual oc edits | Stays until the next deploy | Detected, and reverted if selfHeal is on |
| Audit trail | PipelineRun history, pruned over time | Git history, kept forever |
| Rollback | Rerun an old pipeline or oc rollout undo | git revert on the config repo |
| OpenShift product | Red Hat OpenShift Pipelines | Red Hat OpenShift GitOps |

Harsh combined both. Tekton does what pipelines are good at: running steps in order. Argo CD does what it is good at: keeping the cluster equal to Git. The CD pipeline's only job is to change one line in Git.

![CD flow in two rows. First row: the CI pipeline produces image tag 4f2a9c1, then the CD pipeline, highlighted in yellow, bumps the tag in Git, then the config repo holds one overlay per environment. Second row: OpenShift GitOps, highlighted in yellow, where Argo CD sees the new commit, then the cluster, shown in black, where the Deployment rolls out.](../images/openshift-cd-pipelines/1796032097089-403489663.png)

*The pipeline writes to Git. Argo CD is the only thing that writes to the cluster.*

---

## 3. The Config Repository

Application code and deployment config live in separate repositories. The config repo holds Kustomize files: a shared `base` and one `overlay` per environment.

```plaintext
shop-config/
  base/
    deployment.yaml
    service.yaml
    route.yaml
    kustomization.yaml
  overlays/
    dev/kustomization.yaml
    stage/kustomization.yaml
    prod/kustomization.yaml
```

*Each overlay changes only what differs per environment: namespace, replicas and the image tag.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: shop-dev
resources:
  - ../../base
images:
  - name: checkout
    newName: image-registry.openshift-image-registry.svc:5000/shop-ci/checkout
    newTag: 4f2a9c1
replicas:
  - name: checkout
    count: 2
```

*overlays/dev/kustomization.yaml. The deployment in base uses the image name checkout, and this overlay swaps in the real registry path and tag.*

Deploying to dev now means changing `newTag` in one file. Promotion to stage means changing the same line in the stage overlay. Every deploy becomes a small, readable Git commit.

---

## 4. Argo CD Watches the Repo

Install the **Red Hat OpenShift GitOps** operator from OperatorHub. It creates a default Argo CD instance in the `openshift-gitops` namespace. Then create one Application per service per environment:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: checkout-dev
  namespace: openshift-gitops
spec:
  project: default
  source:
    repoURL: https://git.example.in/shop/shop-config.git
    targetRevision: main
    path: overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: shop-dev
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

*automated sync applies new commits on its own. prune deletes objects removed from Git, and selfHeal undoes manual changes made with oc.*

The default instance must be allowed to manage the target namespace. Give it that right with a label:

```bash
oc label namespace shop-dev argocd.argoproj.io/managed-by=openshift-gitops
oc apply -f checkout-dev-app.yaml
oc get applications -n openshift-gitops
```

```plaintext
namespace/shop-dev labeled
application.argoproj.io/checkout-dev created
NAME             SYNC STATUS   HEALTH STATUS
checkout-dev     Synced        Healthy
checkout-prod    Synced        Healthy
checkout-stage   Synced        Healthy
```

*Sample output from Harsh's cluster after all three Applications were created; your names will differ.*

> **Note**
> 
> Argo CD checks Git about every 3 minutes by default. Add a webhook from your Git host to the Argo CD server route if you want deploys to start within seconds of the commit.

---

## 5. The Tekton Task That Deploys

The CD pipeline clones the config repo, edits one tag and pushes the commit. Harsh's team built a small tools image with git and yq; any image with both works.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: bump-image-tag
  namespace: shop-ci
spec:
  params:
    - name: app
      type: string
    - name: env
      type: string
    - name: tag
      type: string
  workspaces:
    - name: source
  steps:
    - name: edit-and-push
      image: image-registry.openshift-image-registry.svc:5000/shop-ci/ci-tools:1.4
      workingDir: $(workspaces.source.path)
      env:
        - name: APP
          value: $(params.app)
        - name: ENV
          value: $(params.env)
        - name: TAG
          value: $(params.tag)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        file="overlays/${ENV}/kustomization.yaml"
        yq -i '(.images[] | select(.name == strenv(APP))).newTag = strenv(TAG)' "$file"
        git config user.name "tekton-bot"
        git config user.email "tekton-bot@example.in"
        git add "$file"
        git commit -m "deploy ${APP} ${TAG} to ${ENV}"
        git pull --rebase origin main
        git push origin HEAD:main
```

*The step edits only the image entry that matches the app name, then pushes. git pull --rebase handles the case where another deploy committed a moment earlier.*

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: deploy-dev
  namespace: shop-ci
spec:
  params:
    - name: app
      type: string
    - name: image-tag
      type: string
  workspaces:
    - name: config
  tasks:
    - name: clone-config
      taskRef:
        resolver: cluster
        params:
          - name: kind
            value: task
          - name: name
            value: git-clone
          - name: namespace
            value: openshift-pipelines
      params:
        - name: URL
          value: https://git.example.in/shop/shop-config.git
        - name: REVISION
          value: main
      workspaces:
        - name: output
          workspace: config
    - name: bump-tag
      runAfter:
        - clone-config
      taskRef:
        name: bump-image-tag
      params:
        - name: app
          value: $(params.app)
        - name: env
          value: dev
        - name: tag
          value: $(params.image-tag)
      workspaces:
        - name: source
          workspace: config
```

*git-clone comes from the openshift-pipelines namespace through the cluster resolver. Run tkn task describe git-clone -n openshift-pipelines to see its parameters on your version.*

#### Giving the pipeline push access

Tekton reads Git credentials from secrets annotated with `tekton.dev/git-0` and attached to the service account the run uses. Use a bot account whose token can write only to the config repo.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: config-repo-bot
  namespace: shop-ci
  annotations:
    tekton.dev/git-0: https://git.example.in
type: kubernetes.io/basic-auth
stringData:
  username: tekton-bot
  password: REPLACE_WITH_A_REPO_SCOPED_TOKEN
```

*Never commit the real token. Create the secret from your secrets manager or with oc create secret.*

```bash
oc apply -f config-repo-bot.yaml
oc secrets link pipeline config-repo-bot -n shop-ci
oc create -f deploy-dev-run.yaml
tkn pipelinerun logs -n shop-ci --last -f
```

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: deploy-dev-
  namespace: shop-ci
spec:
  pipelineRef:
    name: deploy-dev
  taskRunTemplate:
    serviceAccountName: pipeline
  params:
    - name: app
      value: checkout
    - name: image-tag
      value: 4f2a9c1
  workspaces:
    - name: config
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 1Gi
```

*deploy-dev-run.yaml. The CI pipeline from the previous topic creates this run at its end and passes the new tag.*

```plaintext
[bump-tag : edit-and-push] [detached HEAD 3e8b71d] deploy checkout 4f2a9c1 to dev
[bump-tag : edit-and-push]  1 file changed, 1 insertion(+), 1 deletion(-)
[bump-tag : edit-and-push] Successfully rebased and updated detached HEAD.
[bump-tag : edit-and-push] To https://git.example.in/shop/shop-config.git
[bump-tag : edit-and-push]    9b3d0aa..c51f0e2  HEAD -> main
```

*The tail of the log for a sample run; hashes will differ. The commit hash changes after the rebase, which is expected.*

---

## 6. Promotion and Rollback

Dev updates on every merge. Stage and production follow only when the earlier environment proves the build works.

![Promotion flow from top to bottom. A new tag in dev, where Argo CD syncs shop-dev. Then a yellow decision: do smoke tests pass, using rollout status and the health endpoint? If no, a grey node says stop here and fix it in CI. If yes, the stage overlay is bumped with the same tag and the same image. Then a yellow node: the prod pull request, which a reviewer approves. Finally a black node: Argo CD syncs prod, and Git shows who changed what and when.](../images/openshift-cd-pipelines/1796032097920-861024204.png)

*The same image moves forward. Only the overlay it is written into changes.*

1. **Deploy dev:** the pipeline bumps `overlays/dev` and pushes straight to `main`.
2. **Verify dev:** a task waits for the rollout and calls the health endpoint.
3. **Deploy stage:** the same task runs with `env` set to `stage`.
4. **Verify stage:** the smoke test and a short API test suite run against the stage route.
5. **Raise the prod change:** the pipeline pushes a branch that bumps `overlays/prod`, and a pull request is opened.
6. **Approve:** branch protection and a CODEOWNERS file require a team lead's review before merge.

The verify task is plain `oc`. On Harsh's cluster it looks like this:

```bash
oc rollout status deployment/checkout -n shop-dev --timeout=180s
oc get deployment checkout -n shop-dev -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
curl -fsS "https://$(oc get route checkout -n shop-dev -o jsonpath='{.spec.host}')/health"
```

```plaintext
deployment "checkout" successfully rolled out
image-registry.openshift-image-registry.svc:5000/shop-ci/checkout:4f2a9c1
{"status":"UP"}
```

*Sample output when the rollout is healthy. curl -f makes the task fail on any HTTP error, which stops the promotion.*

#### Rolling back

Because every deploy is a commit, rolling back is a revert. Nobody needs to remember the old tag.

```bash
git log --oneline -3 -- overlays/prod
git revert --no-edit a71c3f9
git push origin main
```

```plaintext
a71c3f9 deploy checkout 4f2a9c1 to prod
5d02e8b deploy checkout 8c41d07 to prod
1f9a6c3 deploy cart 2b7e550 to prod
```

*Sample history of the prod overlay. After the revert, Argo CD syncs checkout back to 8c41d07.*

Avoid `oc rollout undo` on an Argo CD managed Deployment. With selfHeal on, Argo CD sees that the cluster no longer matches Git and puts the bad version straight back.

---

## 7. Harsh's Friday, Replayed Properly

Six weeks later, a payment change went out on a Friday evening again. This time it went through the pipeline. Dev and stage passed in 9 minutes. The prod pull request was approved at 7:15 PM and Argo CD synced it a minute after merge. At 7:31 the error rate on checkout crept up to 2%.

The on call developer opened the config repo, reverted the prod commit and pushed. Argo CD rolled the old image back in under 2 minutes. Total impact: 16 minutes of slightly higher errors and no lost orders. The question "what is running and who changed it" took ten seconds to answer, because the answer was `git log`.

> 💡 **What changed**
> 
> Nobody needs cluster credentials on a laptop anymore. Every change to every environment is a reviewed Git commit, the same image moves from dev to prod, and Argo CD keeps the cluster honest.

---

## 8. Common Myths

**✅ Pros**

- Reality: CD moves an image that CI already built; it never builds again.
- Reality: continuous delivery keeps a human approval for production, and that is still CD.
- Reality: a GitOps repo gives a complete audit trail and one command rollback.
- Reality: Tekton and Argo CD work together; each does the part it is best at.

**❌ Cons**

- Myth: each environment should rebuild the image from source.
- Myth: CD means every commit must go to production automatically.
- Myth: pipeline logs are enough to know what is running in production.
- Myth: you must pick either Tekton or Argo CD for CD.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying with latest as the tag | Nobody knows which build is running, and rollbacks are guesses | Use the commit SHA tag or the image digest |
| Rebuilding per environment | Prod runs an image nobody tested | Build once in CI and promote the same image |
| Giving the pipeline cluster admin | A broken pipeline can damage every namespace | Let Argo CD apply; the pipeline only writes to Git |
| Using oc rollout undo with selfHeal on | Argo CD restores the bad version | Revert the commit in the config repo |
| One token with access to every repo | A leaked token exposes all code | A bot token scoped to the config repo only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| CI versus CD? | CI builds and tests each commit; CD promotes that tested image through environments |
| Continuous delivery versus continuous deployment? | A human approval before production versus fully automatic release |
| Why GitOps for CD on OpenShift? | Git as source of truth, drift correction, audit trail, rollback by revert |
| How do you promote a build? | Same image tag or digest written into the next overlay, gated by tests and review |
| How do you roll back? | git revert on the config repo, and why oc rollout undo fights Argo CD |

#### A weak answer and a strong one

> Our CD pipeline runs oc apply after the build finishes, so the new code goes to production automatically.

> Our CI pipeline builds an image tagged with the commit SHA. A Tekton CD pipeline writes that tag into the dev overlay of a Kustomize config repo, and OpenShift GitOps syncs it. After smoke tests pass, the same tag goes to stage, and production needs an approved pull request. Last month we rolled back a bad payment release in two minutes with git revert.

The strong answer separates building from deploying, shows the same image being promoted and ends with a real rollback, which is exactly what interviewers probe next.

---

## 11. Try This Today

Build a two environment CD flow on a free cluster in about an hour.

- **Get a cluster:** install OpenShift Local on a laptop with about 16 GB of RAM, using a free Red Hat developer account.
- **Install operators:** add Red Hat OpenShift Pipelines and Red Hat OpenShift GitOps from OperatorHub.
- **Make a config repo:** on GitHub, with `base` and `overlays/dev` and `overlays/stage` for any small web image.
- **Wire it up:** create two Argo CD Applications, then the `bump-image-tag` Task and `deploy-dev` Pipeline from this lesson.
- **Test a rollback:** deploy a broken tag to dev, then fix it with `git revert` and watch Argo CD sync it back.

---

## 12. Key Takeaways

- A CD pipeline moves one tested image through dev, stage and production; it never rebuilds.
- On OpenShift, Tekton changes a tag in Git and OpenShift GitOps applies it to the cluster.
- Kustomize overlays keep one small file per environment, so every deploy is a readable commit.
- Promotion is gated by smoke tests, and production by a reviewed pull request.
- Rollback is git revert, not oc rollout undo, when Argo CD manages the app.
- Next up is **Deployment automation**, which covers automating the rest of a release: database migrations, config changes and safe rollout strategies.
