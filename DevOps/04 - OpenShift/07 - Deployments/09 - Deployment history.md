# Deployment history

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-history

Ayaan was a DevOps engineer at a general insurance company in Mumbai. The `policy-quote` service, running as 4 pods on OpenShift 4.17, priced motor insurance for the website and for 300 partner agents. On a Thursday afternoon an agent complained that quotes were coming out ₹40 to ₹90 higher than the day before. A quick check showed about 1,300 affected quotes over two days.

The product head asked two simple questions: which release caused this, and when did it go live? Ayaan ran `oc rollout history` and got three rows that all said `<none>`. Someone had copied a template with `revisionHistoryLimit: 2`, so anything older than the last two releases was already gone. The cluster events had expired. The team ended up scrolling through Jenkins logs and Slack messages for most of two days to piece the timeline together.

The bug itself took 20 minutes to fix once it was found. Finding it was the hard part. Ayaan's job after that was to make sure the cluster could answer "what ran, when, why and who changed it" in under five minutes. That is what **deployment history** is for.

![Map of this topic. A black header node reads Deployment history and points to six parts. What history is, revisions you can read. Where it lives, ReplicaSets and annotations. Reading it, rollout history and diff. Recording why, the change-cause note. Who changed it, events, audit logs and Git. And interview questions, what they really ask.](../images/openshift-deployment-history/1796026681165-405400330.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment History Is

> 💡 **In one line**
> 
> Deployment history is the list of numbered revisions a Deployment keeps, one for every change to its pod template, which lets you see what each version looked like, why it was made and which one to roll back to.

Every time the pod template changes, a new revision is born. Scaling, pausing and editing labels on the Deployment itself do not create revisions. So history answers "what did the pods look like at each step", not "what happened to this object".

History serves three people. The on call engineer uses it to pick a rollback target. The developer uses it to see what changed between two releases. The auditor uses it to prove what was running on a given day. A good setup serves all three, and the default setup serves only the first, and only partly.

---

## 2. Where the History Actually Lives

There is no separate history database. The history *is* the set of ReplicaSets owned by the Deployment. Each one carries an annotation `deployment.kubernetes.io/revision` with its number and a full copy of the pod template it ran.

![Where history lives, top to bottom. A black node, Deployment policy-quote with revisionHistoryLimit 10, points to three ReplicaSets in one row. ReplicaSet revision 6, version 2.8 with 4 pods running, highlighted in yellow. ReplicaSet revision 5, version 2.7 with 0 pods. ReplicaSet revision 4, version 2.6 with 0 pods. Revisions 5 and 4 both point to a grey node, beyond the limit, where the oldest ones are deleted.](../images/openshift-deployment-history/1796026688144-281974946.png)

*Each revision is a ReplicaSet. Old ones stay at zero pods until the limit removes them.*

You can see this directly. Custom columns pull the revision and image out of every ReplicaSet for the app.

```bash
oc get rs -n insurance -l app=policy-quote \
  -o custom-columns='NAME:.metadata.name,REV:.metadata.annotations.deployment\.kubernetes\.io/revision,IMAGE:.spec.template.spec.containers[0].image,PODS:.spec.replicas'
```

On Ayaan's cluster after the clean up, the output looks like this; yours will differ.

```plaintext
NAME                      REV   IMAGE                                                                      PODS
policy-quote-5b8c7d9f64   4     image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.6.0   0
policy-quote-6f4d8c7b59   5     image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.7.0   0
policy-quote-7d9f6b8c5d   6     image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.8.0   4
```

The web console shows the same thing: open the Deployment and the **ReplicaSets** tab lists every revision with its age and pod count.

---

## 3. Reading and Comparing Revisions

`oc rollout history` lists the revisions. With `--revision` it prints the full pod template of one revision.

```bash
oc rollout history deployment/policy-quote -n insurance
oc rollout history deployment/policy-quote -n insurance --revision=5
```

```plaintext
deployment.apps/policy-quote
REVISION  CHANGE-CAUSE
4         v2.6.0 PR #412 premium rounding fix
5         v2.7.0 PR #431 new GST slab for motor add ons
6         v2.8.0 PR #440 faster quote cache

deployment.apps/policy-quote with revision #5
Pod Template:
  Labels:       app=policy-quote
                pod-template-hash=6f4d8c7b59
  Containers:
   policy-quote:
    Image:      image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.7.0
    Port:       8080/TCP
    Host Port:  0/TCP
    Environment:
      GST_SLAB_VERSION:  2026-10
    Mounts:     <none>
  Volumes:      <none>
```

The quickest way to see exactly what changed between two releases is to diff the two templates.

```bash
diff <(oc rollout history deployment/policy-quote -n insurance --revision=4) \
     <(oc rollout history deployment/policy-quote -n insurance --revision=5)
```

```plaintext
1c1
< deployment.apps/policy-quote with revision #4
---
> deployment.apps/policy-quote with revision #5
4c4
<                 pod-template-hash=5b8c7d9f64
---
>                 pod-template-hash=6f4d8c7b59
7c7
<     Image:      image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.6.0
---
>     Image:      image-registry.openshift-image-registry.svc:5000/insurance/policy-quote:2.7.0
10c10,11
<     Environment:  <none>
---
>     Environment:
>       GST_SLAB_VERSION:  2026-10
```

> **Note**
> 
> History holds the pod template only. If a release changed a ConfigMap that the pods read, the diff will not show it. That change lives in Git or in the ConfigMap's own audit trail.

---

## 4. Recording Why: The change-cause Annotation

The `CHANGE-CAUSE` column comes from the annotation `kubernetes.io/change-cause`. The deployment controller copies it from the Deployment onto the new ReplicaSet when a revision is created. Years ago people filled it with the `--record` flag, but that flag is deprecated and only stored the raw command. Today you set a human message yourself.

Ayaan's release script sets the annotation first and changes the image second, so the new revision is born with its reason already attached.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS="insurance"
APP="policy-quote"
VERSION="${1:?usage: release.sh VERSION PR_NUMBER SUMMARY}"
PR="${2:?missing PR number}"
SUMMARY="${3:?missing summary}"
IMAGE="image-registry.openshift-image-registry.svc:5000/${NS}/${APP}:${VERSION}"

oc annotate "deployment/${APP}" -n "${NS}" --overwrite \
  kubernetes.io/change-cause="v${VERSION} PR #${PR} ${SUMMARY}"
oc set image "deployment/${APP}" "${APP}=${IMAGE}" -n "${NS}"
oc rollout status "deployment/${APP}" -n "${NS}" --timeout=6m
```

*release.sh: run as `./release.sh 2.8.0 440 "faster quote cache"`.*

Annotating the Deployment does not start a rollout, because the annotation sits on the Deployment's own metadata, not inside the pod template. Only the `oc set image` line creates the new revision.

---

## 5. How Much History to Keep

`revisionHistoryLimit` decides how many old ReplicaSets survive. The default is 10. Each one is a small object in etcd, so the cost is low, but it is not zero across thousands of Deployments.

| Limit | What you get | Risk | Good fit |
|---|---|---|---|
| 0 | No old ReplicaSets at all | No rollback and no history | Almost never |
| 2 | Two releases back | History gone in a busy week | Throwaway preview apps |
| 5 | About a week of daily releases | Gaps for slower bugs | Small teams, low change rate |
| 10 (default) | Two weeks of daily releases | Very little | Most production apps |
| 20 or more | Long in cluster record | More etcd objects, noisy lists | Rarely needed if Git keeps the record |

Keep the image too. Old revisions are only useful if their images still exist. OpenShift image pruning is designed to keep images that existing ReplicaSets still reference, but images in an external registry with an aggressive cleanup policy can vanish and leave a revision you cannot roll back to.

---

## 6. Who Changed It and When

Rollout history tells you *what* and, with a change cause, *why*. It does not say who made the change or the exact minute. For that you combine other sources.

![How to answer an audit question, in two rows. First row: a black node, what ran and who, the audit question, leads to oc rollout history, highlighted in yellow, which shows what changed and why, then to events, which show when, but only for the last few hours. Second row: API audit logs, which show who and the exact time, then Git and Argo CD, highlighted in yellow, the full record kept for years.](../images/openshift-deployment-history/1796026692131-104842449.png)

*Each source answers a different part of the question, and each keeps data for a different length of time.*

#### Events: when, but only recently

```bash
oc get events -n insurance --field-selector involvedObject.name=policy-quote --sort-by=.lastTimestamp
```

```plaintext
LAST SEEN   TYPE     REASON              OBJECT                    MESSAGE
14m         Normal   ScalingReplicaSet   deployment/policy-quote   Scaled up replica set policy-quote-7d9f6b8c5d to 1 from 0
13m         Normal   ScalingReplicaSet   deployment/policy-quote   Scaled down replica set policy-quote-6f4d8c7b59 to 3 from 4
9m          Normal   ScalingReplicaSet   deployment/policy-quote   Scaled down replica set policy-quote-6f4d8c7b59 to 0 from 1
```

Events expire after a few hours, which is why Ayaan found nothing two days later.

#### Audit logs: who, to the second

The OpenShift API server writes an audit log on each control plane node. With the default audit policy it records metadata for every request, including the user and verb. A cluster admin can search it like this.

```bash
#!/usr/bin/env bash
set -euo pipefail
NODE="${1:?usage: audit.sh CONTROL_PLANE_NODE}"
oc adm node-logs "${NODE}" --path=kube-apiserver/audit.log \
  | jq -r 'select(.objectRef.resource == "deployments"
      and .objectRef.namespace == "insurance"
      and .objectRef.name == "policy-quote"
      and (.verb == "patch" or .verb == "update"))
    | [.requestReceivedTimestamp, .user.username, .verb] | @tsv'
```

*audit.sh: run it once per control plane node, since each API server logs only the requests it served.*

```plaintext
2026-11-26T09:31:07.412650Z	system:serviceaccount:cicd:pipeline	patch
2026-11-26T09:31:08.020114Z	system:serviceaccount:cicd:pipeline	patch
2026-11-27T13:02:44.918302Z	rohit.k	patch
```

The last line is a person patching the Deployment by hand, outside the pipeline. Audit logs on the nodes rotate by size, so teams that need months of history forward them to a log store with the OpenShift Logging stack.

| Source | Answers | Kept for | Needs |
|---|---|---|---|
| oc rollout history | What changed, and why if annotated | Up to revisionHistoryLimit revisions | View access to the project |
| Events | When pods scaled | A few hours | View access to the project |
| API audit logs | Who and exact time | Until rotated, or forwarded | Cluster admin |
| Git and Argo CD | Full diff, reviewer, reason | As long as the repo lives | Repo access |

> 💡 **The real source of truth**
> 
> In cluster history is a short term tool for rollbacks. The long term record of what ran in production belongs in Git: with Red Hat OpenShift GitOps, every release is a reviewed commit, and Argo CD keeps its own sync history pointing back to those commits.

---

## 7. Ayaan's Audit, Replayed Properly

A month later, a partner asked why a quote from 26 November used an old GST slab. This time the answer took four minutes.

1. **List revisions:** `oc rollout history` showed every release with a change cause such as `v2.7.0 PR #431 new GST slab`.
2. **Diff them:** comparing revisions 4 and 5 showed the new `GST_SLAB_VERSION` variable.
3. **Find the time:** the forwarded audit log showed the pipeline patching the Deployment at 09:31 UTC on 26 November.
4. **Spot the gap:** the quote was created at 09:20 UTC, eleven minutes before the release, so the old slab was correct at that moment.
5. **Answer with proof:** Ayaan linked PR #431 and the audit line in the reply to the partner.
6. **Keep it that way:** a policy check now rejects any Deployment with `revisionHistoryLimit` below 5.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never setting change-cause | History is a column of none | Annotate every release with version and PR |
| Using the deprecated --record flag | Stores a raw command, and the flag is going away | Set kubernetes.io/change-cause yourself |
| revisionHistoryLimit of 1 or 2 | Older releases vanish within days | Keep the default 10 |
| Treating events as a log | They expire after a few hours | Forward audit logs for long term records |
| Expecting ConfigMap changes in history | Config changes never appear in rollout history | Track config in Git |
| Hand patching production | Changes nobody can explain later | Release only through the pipeline or Git |

---

## 9. Common Myths

**✅ Pros**

- Reality: history is just the old ReplicaSets, so it is lost when they are deleted.
- Reality: only pod template changes create revisions; scaling does not.
- Reality: change-cause is empty unless you or your tooling set it.
- Reality: rollout history never records who made a change; audit logs do.

**❌ Cons**

- Myth: OpenShift keeps a permanent history of every Deployment change.
- Myth: scaling from 4 to 8 pods adds a new revision.
- Myth: the change cause is filled in automatically from the image.
- Myth: oc rollout history shows which user made each release.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where is Deployment history stored? | Old ReplicaSets with the revision annotation and their pod templates |
| What creates a new revision? | Any pod template change; not scaling or Deployment labels |
| How do you record why a release happened? | kubernetes.io/change-cause annotation; --record is deprecated |
| How do you find who changed a Deployment? | API audit logs, plus Git and Argo CD history |
| What does revisionHistoryLimit control? | How many old ReplicaSets are kept; default 10; 0 means no rollback |

#### A weak answer and a strong one

> I would check oc rollout history to see the old versions.

> History lives in the old ReplicaSets, each tagged with a revision number and a copy of the pod template, up to revisionHistoryLimit, which is 10 by default. I diff two revisions with oc rollout history --revision to see exactly what changed, and our pipeline sets kubernetes.io/change-cause with the version and PR number so the list is readable. Rollout history cannot say who made a change, so for that we search the API audit logs, and Git with Argo CD is our long term record.

The strong answer explains the storage, shows how to read it, admits its limits and names the right tool for each missing piece.

---

## 11. Try This Today

Build a readable history for free in the Developer Sandbox for Red Hat OpenShift or on OpenShift Local, in about 20 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Release with a reason:** `oc annotate deployment/web kubernetes.io/change-cause="v2 add LOG_LEVEL" --overwrite`, then `oc set env deployment/web LOG_LEVEL=debug`.
- **Release again:** repeat with a new change cause and `oc set env deployment/web LOG_LEVEL=info`.
- **Read and diff:** run `oc rollout history deployment/web` and diff revisions 2 and 3.
- **Shrink the limit:** patch `revisionHistoryLimit` to 1, make one more change, and watch an old ReplicaSet disappear from `oc get rs`.

---

## 12. Key Takeaways

- Deployment history is the set of old ReplicaSets, each with a revision number and a full pod template.
- Only pod template changes create revisions, and revisionHistoryLimit (default 10) decides how many survive.
- Set kubernetes.io/change-cause on every release; the old --record flag is deprecated.
- Use oc rollout history --revision and diff to see exactly what changed between releases.
- For who and when, use audit logs; for the permanent record, use Git and Argo CD.
- Next up is **Deployment triggers**, which explains what starts a new rollout on its own, such as image and config changes, and how to control it.
