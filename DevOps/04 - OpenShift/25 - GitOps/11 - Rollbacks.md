# Rollbacks

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rollbacks-2

Samar was an SRE at an online stock broking company in Mumbai. The orders API took every buy and sell order from about 2 lakh active traders, and the busiest minutes of the day were right after the market opened at 9:15 AM. Production ran on OpenShift, deployed by OpenShift GitOps with automated sync, prune and self heal all turned on.

On a Monday, release 2.14.0 went live at 8:55 AM. At 9:20 AM about 12% of order requests started failing with 502 errors. Samar did what the old runbook said and ran `oc rollout undo`. The error graph dropped for about a minute, then shot straight back up. Samar ran it again. Same result. It took 18 minutes and a call to a senior engineer to understand that Argo CD was faithfully putting 2.14.0 back every time, because Git still said 2.14.0. Around 6,000 orders failed in those minutes.

Nothing was broken in the tooling. Samar was rolling back the cluster while Git, the real source of truth, still pointed at the bad version. This lesson shows how rollbacks actually work once GitOps is in charge.

![Map of this topic. A black header node reads Rollbacks and points to six parts. Rollback in GitOps, Git decides the version. argocd app rollback, the fast lane. Why rollout undo fails, self heal puts it back. Picking the right way, Samar's market open fix. git revert, the normal path. What it cannot undo, data, CRDs and secrets.](../images/openshift-rollbacks-2/1796032305553-165414333.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rollback Means in GitOps

> 💡 **In one line**
> 
> In GitOps, a rollback means making Git describe the last good version again, usually with a git revert, so that Argo CD brings the cluster back to it and keeps it there.

Without GitOps, a rollback is something you do to the cluster: `oc rollout undo`, `helm rollback` or redeploying an old image. With GitOps, the cluster is only a copy of Git. If you change the copy and leave the original alone, the controller will correct the copy.

That sounds like extra work during an incident, but it buys you three things. Every rollback is recorded in Git history with a name and a reason. The rollback survives restarts, re-syncs and cluster rebuilds. And the next person to deploy starts from the true current state, not from a version that only exists in someone's terminal.

---

## 2. Why oc rollout undo Fights Argo CD

This is what Samar ran at 9:22 AM, and what the cluster said back. The outputs are from an OpenShift 4 cluster; your names will differ.

```bash
oc rollout undo deployment/orders-api -n orders-prod
oc get deployment orders-api -n orders-prod -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

```plaintext
deployment.apps/orders-api rolled back
quay.io/example/orders-api:2.13.4
```

A minute later the same `oc get` printed `quay.io/example/orders-api:2.14.0` again. Here is why:

![Two rows. Top row from left to right: a black node says Git says orders-api 2.14.0. Then oc rollout undo makes the cluster run 2.13.4. Then, in yellow, Argo CD compares and finds the live state differs from Git. Second row: self heal syncs, and 2.14.0 is back. Then, in grey, errors return within a minute.](../images/openshift-rollbacks-2/1796032306266-828273538.png)

*With self heal on, any manual change that disagrees with Git is treated as drift and undone.*

- **selfHeal: true:** tells Argo CD to sync again whenever live objects drift from Git, not only when Git changes.
- **selfHeal: false:** the undo would stay, but the Application turns *OutOfSync*, and the next sync or new commit deploys 2.14.0 again anyway.

So `oc rollout undo` is not wrong in itself. It is just the wrong layer to fix when Git is the source of truth.

---

## 3. The Ways to Roll Back, Compared

| Method | What it changes | Speed | Survives the next sync? | Use it when |
|---|---|---|---|---|
| git revert and merge | Git, then the cluster follows | A few minutes with a fast review | Yes | Almost always |
| argocd app rollback | Cluster, to an earlier synced revision | Under a minute | Only after Git is fixed too | Every minute counts and review is slow |
| oc rollout undo | Deployment pod template only | Seconds | No, Argo CD reverts it or redeploys | Clusters not managed by GitOps |
| Argo Rollouts abort | Shifts traffic back to the stable version | Seconds | Yes, the stable version stays | Canary or blue green Rollouts in progress |

> **Note**
> 
> `argocd app rollback` only works on an Application with automated sync turned off. Argo CD refuses to roll back while auto sync is enabled, because auto sync would immediately undo it.

---

## 4. The Normal Path: git revert

`git revert` creates a new commit that undoes an old one. History is not rewritten, so nobody's clone breaks and the audit trail shows both the bad release and its reversal.

```bash
git log --oneline -3 -- overlays/prod
```

*Find the commit that promoted the bad release.*

```plaintext
7c1e9ab Promote orders-api 2.14.0 to prod
b81f04c Promote orders-api 2.13.4 to prod
52d07e3 Raise orders-api memory limit to 1Gi
```

```bash
git switch -c revert-orders-2.14.0
git revert --no-edit 7c1e9ab
git push -u origin revert-orders-2.14.0
```

*Revert on a short branch, then open a pull request.*

```plaintext
[revert-orders-2.14.0 3d5f210] Revert "Promote orders-api 2.14.0 to prod"
 Date: Mon Nov 30 09:31:12 2026 +0530
 1 file changed, 1 insertion(+), 1 deletion(-)
```

That is what Git prints for a one line image bump; the hashes will be yours. Once the pull request merges, Argo CD sees the new commit on `main` and deploys 2.13.4 like any other change, and self heal now protects the good version.

- **Revert the specific commit:** do not hand edit the tag back. A revert also restores anything else the bad commit touched, such as a ConfigMap value.
- **Merge commits need -m 1:** if the bad change came in as a merge commit, use `git revert -m 1 <sha>` to keep the main line as the parent.
- **Keep a fast review lane:** agree in advance that a pure revert of the last prod change needs only one approver. That is what makes this path quick.

---

## 5. The Fast Lane: argocd app rollback

Sometimes even a fast pull request is too slow, for example when approvers are asleep or the revert has a conflict. Argo CD keeps a history of what it synced, and can put the cluster back to one of those revisions.

```bash
argocd app history orders-api-prod
```

```plaintext
ID  DATE                           REVISION
6   2026-11-24 11:02:37 +0530 IST  main (52d07e3)
7   2026-11-27 16:05:41 +0530 IST  main (b81f04c)
8   2026-11-30 08:55:10 +0530 IST  main (7c1e9ab)
```

The output looks roughly like this; the exact layout differs a little between Argo CD versions. ID 7 is the last sync before the bad release. The steps are:

1. **Pause auto sync:** `argocd app set orders-api-prod --sync-policy none`.
2. **Roll back:** `argocd app rollback orders-api-prod 7` redeploys exactly what revision b81f04c rendered.
3. **Watch it recover:** `argocd app wait orders-api-prod --health --timeout 300`.
4. **Fix Git:** merge the `git revert` pull request. The Application stays OutOfSync until you do.
5. **Turn auto sync back on:** `argocd app set orders-api-prod --sync-policy automated --self-heal --auto-prune`.
6. **Write it down:** note the times and commands in the incident channel for the postmortem.

How far back you can go depends on `spec.revisionHistoryLimit` in the Application, which defaults to 10 entries. Teams that release several times a day often raise it:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: orders-api-prod
  namespace: openshift-gitops
spec:
  project: prod
  revisionHistoryLimit: 20
  source:
    repoURL: https://github.com/example/orders-config.git
    targetRevision: main
    path: overlays/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: orders-prod
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

> **Note**
> 
> If this Application is generated by an ApplicationSet or an app of apps, the parent will put the sync policy back within moments. In that setup, pausing auto sync has to happen in the parent's Git source, so git revert is usually the faster path.

---

## 6. Picking the Right Way Under Pressure

![A decision flow from top to bottom. A black node, a bad release in prod with errors climbing, leads to a yellow question: can a revert pull request merge in minutes? If yes, git revert, merge, and Argo CD syncs. If no, pause auto sync and run argocd app rollback, then fix Git with a revert and re-enable sync. Both paths end at a black node: healthy again, Git matches the cluster.](../images/openshift-rollbacks-2/1796032307015-709977185.png)

*Both paths end in the same place: Git and the cluster agree on the good version.*

Here is Samar's Monday replayed with the new runbook. At 9:20 AM the alert fires. Samar checks `git log` on the prod overlay, sees one change since Friday, and runs `git revert`. The on call lead approves the revert in two minutes under the agreed single approver rule, it merges at 9:25 AM, and Argo CD rolls out 2.13.4 by 9:27 AM. The error rate is back under 0.1% before the 9:30 AM order rush.

> 💡 **The rule that ended the tug of war**
> 
> During an incident, ask one question before touching anything: what does Git say? If Git still describes the bad version, every fix on the cluster is temporary. Change Git first, or pause Argo CD on purpose and change Git right after.

---

## 7. What a GitOps Rollback Cannot Undo

Reverting manifests puts Kubernetes objects back. It does not travel back in time for everything else.

| Thing | What happens on rollback | How teams handle it |
|---|---|---|
| Database migrations | Old code may meet a new schema and fail | Expand and contract: additive changes first, removals later |
| Data already written | Rows written by the bad version stay | Fix with a data script or a forward fix |
| CRDs and operators | Old manifests may not match a newer CRD | Upgrade CRDs separately and keep them backward compatible |
| Deleted images | The old tag no longer exists, pods hit ImagePullBackOff | Keep recent release images in the registry |
| Secrets rotated outside Git | Old pods may use a credential that no longer works | Version secrets through an external secret store |

---

## 8. Common Myths

**✅ Pros**

- Reality: git revert is usually fast enough when a single approver rule exists for reverts.
- Reality: oc rollout undo is undone or overwritten by Argo CD on a GitOps managed app.
- Reality: revert adds a new commit; history stays intact and auditable.
- Reality: rolling back manifests does not roll back database changes or data.

**❌ Cons**

- Myth: going through Git is too slow for an incident.
- Myth: oc rollout undo works the same with or without GitOps.
- Myth: a rollback means force pushing main back to an old commit.
- Myth: a rollback returns the whole system to exactly how it was.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc rollout undo on a self healing app | Argo CD restores the bad version within a minute | Revert in Git, or pause auto sync first |
| argocd app rollback without fixing Git | The next sync redeploys the bad version | Merge a git revert right after |
| Forgetting to re-enable auto sync | Prod silently stops following Git for weeks | Make re-enabling a runbook step and check it |
| Force pushing main to an old commit | Breaks clones and erases the audit trail | Use git revert, which adds a commit |
| Hand editing the tag back | Other changes in the bad commit stay live | Revert the exact commit that caused it |
| Cleaning up old images too eagerly | Rollback pods fail with ImagePullBackOff | Keep at least the last few release images |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you roll back in a GitOps setup? | git revert the bad commit, merge, Argo CD syncs; Git stays the source of truth |
| Why might oc rollout undo not stick? | Self heal sees drift from Git and syncs the Git version back |
| When would you use argocd app rollback? | When minutes matter; pause auto sync, roll back, then revert in Git and re-enable |
| What does a rollback not fix? | Schema changes, written data, CRD changes, deleted images, rotated secrets |
| How do you make rollbacks fast? | Small releases, one change per promotion, single approver revert rule, kept images |

#### A weak answer and a strong one

> I would run oc rollout undo on the deployment to go back to the old version.

> Git is the source of truth, so I revert the commit that promoted the bad version and merge it under our single approver rule for reverts; Argo CD then deploys the old tag. If review cannot happen in minutes, I pause auto sync, use argocd app rollback to the last good history ID, then merge the revert and turn auto sync back on. I also check whether the release ran a migration, because reverting manifests does not undo the schema.

The strong answer explains why the Git layer matters, gives a fast fallback with its catch, and remembers the database.

---

## 11. Try This Today

Practise on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local with the GitOps operator, or with plain Git if you have no cluster.

- **Make two releases:** in a test config repo, commit an image tag of 1.0, then bump it to 1.1 in a second commit.
- **Revert:** run `git revert --no-edit HEAD` and read `git log --oneline` and `git show HEAD`.
- **If you have Argo CD:** sync both versions, then try `oc rollout undo` with self heal on and watch it get reverted.
- **Then the fast lane:** set `--sync-policy none`, run `argocd app history` and `argocd app rollback`, and remember to turn auto sync back on.

---

## 12. Key Takeaways

- In GitOps, a rollback means making Git describe the last good version again, then letting Argo CD apply it.
- oc rollout undo on a self healing Application is reverted by Argo CD, because Git still points at the bad version.
- git revert is the normal path; argocd app rollback is the fast lane and needs auto sync paused and Git fixed afterwards.
- Rolling back manifests does not undo migrations, written data, CRD changes or deleted images.
- Samar's team now recovers from a bad release in about 7 minutes, with Git and the cluster always in agreement.
- Next up is **Drift detection**, which explains how Argo CD notices when the cluster no longer matches Git and what to do about it.
