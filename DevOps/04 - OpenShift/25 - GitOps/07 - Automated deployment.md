# Automated deployment

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-automated-deployment

Aadhya was a platform engineer at an edtech company in Hyderabad that ran 22 microservices on OpenShift for about 3 lakh students. The team used OpenShift GitOps, but every Application was on manual sync. After each merge a developer had to open the Argo CD console and press Sync. On a busy day that meant 30 to 40 clicks across dev and staging, and people simply forgot some of them.

In March it caught up with them. The quiz service in staging sat three days behind Git because nobody had synced it. QA signed off on the old build, the new build went to production untested, and a scoring bug hit 12,000 students during a mock exam. The fix took 25 minutes; the apology emails took all week. The CTO asked Aadhya one thing: why does a human still have to press a button for a change that has already been reviewed and merged?

![Map of this topic. A black header node, Automated deployment, points to a dashed box with six parts in two rows. Top row: automated sync, prune and self heal, in yellow. Commit to cluster, the full flow. CI writes to Git, digest in the overlay. Bottom row: rules it follows, once per commit, in yellow. Aadhya's pipeline, replayed properly. Interview questions, what they really ask, in grey.](../images/openshift-automated-deployment/1796032081902-878542153.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Automated Deployment Means

> 💡 **In one line**
> 
> Automated deployment in OpenShift GitOps means CI writes the new image version into Git, and Argo CD, with an automated sync policy, applies that commit to the cluster on its own, removing deleted objects and undoing manual drift, with no person pressing Sync.

In the previous lesson you saw what a sync does. Here the question is who starts it. With a manual policy, a person starts every sync. With an **automated** policy, Argo CD starts a sync whenever the Application becomes OutOfSync because Git moved.

The important word is still Git. Automated deployment does not mean CI pushes straight into the cluster with `oc apply`. CI only proposes or commits a change to the GitOps repository, and Argo CD, running inside the cluster, pulls it. Every deployment is therefore a commit with an author, a timestamp and a diff.

> Merge is the deploy button.

---

## 2. Manual Sync Versus Automated Sync

|  | Manual sync | Automated sync |
|---|---|---|
| Who starts the sync | A person in the UI or CLI | Argo CD, when Git changes |
| Time from merge to running | Whenever someone remembers | Usually under three minutes, seconds with a webhook |
| Objects deleted from Git | Stay until someone prunes | Removed if prune is true |
| Manual oc edit in the cluster | Shown as OutOfSync, stays | Reverted if selfHeal is true |
| argocd app rollback | Allowed | Blocked, roll back with git revert instead |
| Good fit | Learning, special one off releases | Dev and staging always, production with reviewed merges |

Many teams in India now run automated sync everywhere, including production, because the review happens on the pull request, not on the Sync button.

---

## 3. The Full Flow From Commit to Cluster

Automated deployment joins two loops. CI turns source code into an image and writes its digest into Git. Argo CD turns Git into running pods.

![The flow from commit to cluster in two rows. Top row: a developer pushes to main in the app repo, CI builds the image and pushes it to Quay, then CI commits the new digest to the dev overlay in the GitOps repo, in yellow. Bottom row: a webhook or poll lets Argo CD see the commit, the automated sync with prune and self heal runs, in yellow, and the black final node shows new pods running with no button clicked.](../images/openshift-automated-deployment/1796032082968-759137075.png)

*CI writes to Git. Only Argo CD writes to the cluster.*

- **App repository:** source code and the Containerfile. CI runs on every merge.
- **Image registry:** Quay or the internal OpenShift registry stores the image, identified by an immutable sha256 digest.
- **GitOps repository:** Kustomize bases and overlays. The dev overlay pins the digest that CI just built.
- **Argo CD:** detects the commit by polling about every three minutes, or at once through a webhook to `https://<gitops-route>/api/webhook`.

---

## 4. Turning On Automated Sync

Automated sync is one block in the Application. Aadhya used this for the quiz service in dev.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: quiz-api-dev
  namespace: openshift-gitops
spec:
  project: quiz
  source:
    repoURL: https://github.com/learnhub/quiz-gitops.git
    targetRevision: main
    path: apps/quiz-api/overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: quiz-dev
  ignoreDifferences:
    - group: apps
      kind: Deployment
      jsonPointers:
        - /spec/replicas
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
      allowEmpty: false
    syncOptions:
      - RespectIgnoreDifferences=true
      - PruneLast=true
    retry:
      limit: 5
      backoff:
        duration: 10s
        factor: 2
        maxDuration: 3m
```

*Automated sync with pruning and self heal. The ignoreDifferences block lets the HorizontalPodAutoscaler own replicas without Argo CD fighting it.*

- **automated:** Argo CD syncs whenever Git moves ahead of the cluster.
- **prune: true:** objects deleted from Git are deleted from the cluster. It is false by default, as a safety net.
- **selfHeal: true:** a manual change in the cluster is reverted within seconds of Argo CD noticing it.
- **allowEmpty: false:** the default. If a bad commit renders zero resources, Argo CD refuses to prune everything.
- **retry:** if a sync fails, try again with backoff instead of waiting for a new commit.

You can also switch an existing app from the CLI.

```bash
argocd app set quiz-api-dev --sync-policy automated --auto-prune --self-heal
argocd app get quiz-api-dev
```

*`--auto-prune` and `--self-heal` set the two flags under `automated`.*

On an OpenShift 4.19 cluster with OpenShift GitOps the result looks like this, trimmed; your names and hashes will differ.

```plaintext
Name:               openshift-gitops/quiz-api-dev
Project:            quiz
Server:             https://kubernetes.default.svc
Namespace:          quiz-dev
Sync Policy:        Automated (Prune)
Sync Status:        Synced to main (e91b04c)
Health Status:      Healthy

GROUP  KIND        NAMESPACE  NAME      STATUS  HEALTH   HOOK  MESSAGE
       Service     quiz-dev   quiz-api  Synced  Healthy        service/quiz-api unchanged
apps   Deployment  quiz-dev   quiz-api  Synced  Healthy        deployment.apps/quiz-api configured
```

---

## 5. Letting CI Write to Git

The missing piece is CI updating the digest. The quiz team used GitHub Actions in the app repository with Red Hat's Buildah actions.

```yaml
name: build-and-deploy-dev
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        id: build
        uses: redhat-actions/buildah-build@v2
        with:
          image: quay.io/learnhub/quiz-api
          tags: ${{ github.sha }}
          containerfiles: ./Containerfile
      - name: Push to Quay
        id: push
        uses: redhat-actions/push-to-registry@v2
        with:
          image: ${{ steps.build.outputs.image }}
          tags: ${{ steps.build.outputs.tags }}
          username: ${{ secrets.QUAY_USER }}
          password: ${{ secrets.QUAY_TOKEN }}
      - name: Check out GitOps repo
        uses: actions/checkout@v4
        with:
          repository: learnhub/quiz-gitops
          token: ${{ secrets.GITOPS_TOKEN }}
          path: gitops
      - name: Pin digest in dev overlay
        working-directory: gitops
        env:
          DIGEST: ${{ steps.push.outputs.digest }}
        run: |
          yq -i '.images[0].digest = strenv(DIGEST)' apps/quiz-api/overlays/dev/kustomization.yaml
          git config user.name "quiz-ci"
          git config user.email "ci@learnhub.example"
          git commit -am "quiz-api dev: ${GITHUB_SHA::7}"
          git push
```

*Build, push, then commit the exact digest into the dev overlay. CI never needs cluster credentials, only a token for the GitOps repo.*

After a few merges, `git log --oneline -3` in the GitOps repo reads like a deployment history. Sample output:

```plaintext
e91b04c quiz-api dev: 4d7a2f1
7c30d9e quiz-api dev: b81e6c4
2fa5b18 promote quiz-api 3.8.0 to staging
```

> **Note**
> 
> Pin digests, not tags like `latest`. If the overlay says `latest`, Git never changes when a new image is pushed, so automated sync has nothing to react to. A digest also proves exactly which bytes are running.

---

## 6. Rules Automated Sync Follows

Automated sync is not a loop that hammers the cluster. It follows a few rules that surprise people on their first incident.

![Decision flow for automated sync from top to bottom. A change is detected, either in Git or in the live cluster. On the left, for live drift such as an oc edit, Argo CD checks whether selfHeal is on. If no, grey: it stays OutOfSync, shown but not fixed. If yes, the automated sync runs, applying then pruning, in yellow, in the middle. On the right, for a new commit, Argo CD asks whether it already tried this commit with the same SHA and parameters. If not, the automated sync runs. If it already tried and failed, grey: no new attempt, it needs a retry policy or a new commit. A successful sync ends in the black node Synced and Healthy.](../images/openshift-automated-deployment/1796032083955-647726241.png)

*Automated sync reacts to new commits and, with selfHeal, to drift. It never loops on a commit that already failed.*

- **Once per commit:** Argo CD tries one automated sync per unique commit SHA and parameters. If that sync fails, it does not keep retrying unless you set a `retry` block or push a fix.
- **No rollback command:** `argocd app rollback` is refused while automated sync is on, because Argo CD would immediately sync forward again. Use `git revert`.
- **Target revision only:** it always syncs the branch or tag in `targetRevision`, never an arbitrary older commit.
- **Hooks and waves still apply:** PreSync migrations and sync waves from the last lesson work exactly the same.

> 💡 **Why the once per commit rule helps**
> 
> If a broken commit fails to sync, endless retries would flood the API server and the event log. Argo CD instead marks it failed and waits. The fix is always a new commit, which keeps Git as the single story of what happened.

---

## 7. Aadhya's Pipeline, Replayed Properly

Over two sprints Aadhya rolled this out to all 22 services.

1. **Pin digests:** every overlay switched from tags to `sha256` digests, so each new build is a visible Git change.
2. **Add the CI step:** each service workflow got the pin digest step, using a fine grained token that can write only to the GitOps repo.
3. **Turn on automation:** dev and staging Applications got `automated` with prune and selfHeal, plus ignoreDifferences for HPA managed replicas.
4. **Add a webhook:** the GitOps repo now calls the Argo CD route on every push, cutting detection from up to three minutes to a few seconds.
5. **Gate production by review:** production is automated too, but its overlay changes only through a promotion pull request with two approvals.
6. **Measure:** merge to running in staging dropped from hours, or days when forgotten, to about 90 seconds. Staging has not been behind Git since.

Two months later a mock exam ran on the exact build QA had tested, because staging could no longer fall behind.

---

## 8. Common Myths

**✅ Pros**

- Reality: review moves to the pull request, which is a stronger gate than a button.
- Reality: CI only writes to Git; Argo CD inside the cluster does the deploy.
- Reality: with ignoreDifferences, selfHeal and an autoscaler live together happily.
- Reality: a failed commit is tried once; fixing it means a new commit or a retry policy.

**❌ Cons**

- Myth: automated sync means changes reach production without any review.
- Myth: automated deployment means CI runs oc apply with an admin token.
- Myth: selfHeal and a HorizontalPodAutoscaler cannot be used together.
- Myth: Argo CD keeps retrying a broken commit forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using latest tags in overlays | Git never changes, so nothing deploys | Commit the image digest from CI |
| Automated without prune | Deleted objects pile up in the cluster | Set prune: true and review deletions in PRs |
| Trying argocd app rollback | The command is refused while automated | Roll back with git revert |
| Replicas in Git plus an HPA | Self heal and the autoscaler fight | Use ignoreDifferences with RespectIgnoreDifferences |
| CI token with cluster admin | A leaked token can change any cluster | Give CI write access only to the GitOps repo |

---

## 10. Interview Questions on This Topic

Automated deployment questions test whether you understand the pull model end to end.

| Question | What a strong answer includes |
|---|---|
| How does a new image reach the cluster? | CI builds, pushes, commits the digest to Git; Argo CD syncs |
| What do prune and selfHeal do? | Delete objects removed from Git; revert manual drift |
| How do you roll back with auto sync? | git revert; app rollback is blocked while automated |
| What happens if an automated sync fails? | One attempt per commit, retry block or new commit needed |
| Why pin digests? | Tags can move; a digest change is a Git change and is immutable |

#### A weak answer and a strong one

> We enabled auto sync in Argo CD so whatever is in Git gets deployed automatically.

> Our CI builds with Buildah, pushes to Quay and commits the digest into the dev overlay of a separate GitOps repo. Argo CD has automated sync with prune and selfHeal, and a webhook so it reacts in seconds. Production is also automated, but its overlay only changes through a reviewed promotion PR. Rollback is a git revert, and failed syncs are retried with backoff.

The strong answer traces the full path, names the safety settings and explains how review and rollback still work.

---

## 11. Try This Today

You can try automated sync for free on a local kind cluster with upstream Argo CD in about 30 minutes.

- **Set up:** create a kind cluster, install Argo CD from the stable manifests and log in with the argocd CLI, as in the previous lesson.
- **Fork:** fork `https://github.com/argoproj/argocd-example-apps` on GitHub.
- **Create an automated app:** `argocd app create guestbook --repo <your fork> --path guestbook --dest-server https://kubernetes.default.svc --dest-namespace default --sync-policy automated --auto-prune --self-heal`.
- **Change Git:** edit the replica count in your fork, commit, and watch `argocd app get guestbook` sync within about three minutes.
- **Test self heal:** run `kubectl scale deployment guestbook-ui --replicas=5` and watch Argo CD put it back.

---

## 12. Key Takeaways

- Automated deployment means CI writes to Git and Argo CD applies it with an automated sync policy.
- prune removes objects deleted from Git; selfHeal reverts manual drift.
- Pin image digests so every new build is a real Git change.
- Automated sync tries each commit once, blocks app rollback and always follows targetRevision.
- Review moves to the pull request, so production can be automated safely.
- Next up is **Declarative configuration**, which shows how to describe the whole desired state of an app and its environment as files Argo CD can apply.
