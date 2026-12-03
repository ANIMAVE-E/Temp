# Revision History

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-revision-history

Advik worked on the platform team of an edtech company in Pune that ran online mock exams for engineering entrance aspirants. One Saturday, 40,000 students were booked for a 10:00 AM mock test. At 9:40 AM a developer shipped version 4.2.0 of `exam-api`, which ran as 18 Pods on Kubernetes. At 10:06 the support channel exploded. About a third of the students saw a spinner when they pressed Submit, and then a timeout.

Advik did the textbook thing and ran `kubectl rollout undo`. It went back one step, to a build someone had deployed on Friday night as an experiment, and that one was broken too. Advik opened the rollout history to find the good version from Wednesday. The list showed only two revisions, 6 and 7, and both said `<none>` under CHANGE-CAUSE. A shared chart had set `revisionHistoryLimit: 1` to keep the cluster tidy, so Wednesday's version was simply gone. The team rebuilt the old image from a Git tag, which took 12 minutes in CI. In total the exam was broken for 38 minutes, 11,000 students had to resit, and support handled 2,300 tickets.

Nothing was wrong with Kubernetes that morning. The cluster kept exactly the history it was told to keep and recorded exactly the reasons it was given, which was nothing. This lesson is about that history and how to make it useful.

![Map of this topic. At the top is Revision History. Below it are six parts in a dashed box: revisions, which are old ReplicaSets with numbers. rollout history, to list, inspect and compare. What counts, only template changes. At work, Advik's exam morning. Cause and limit, why a change happened and how many to keep. And interview questions, what they ask.](../images/kubernetes-revision-history/1796028692116-54973219.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Revision History Is

> 💡 **In one line**
> 
> Revision history is the numbered list of Pod template versions a Deployment remembers, stored as old ReplicaSets scaled to zero, so you can see what changed and roll back to any version that is still kept.

Every time a Deployment rolls out a new Pod template, Kubernetes gives that version a number: 1, 2, 3 and upwards. The numbers only ever go up. A number is never reused, even after a rollback.

There is no separate history database. Each revision is simply a ReplicaSet that the Deployment created and later scaled down. The ReplicaSet still holds the full Pod template, so bringing it back is just a matter of scaling it up again. That is why rollbacks in Kubernetes are fast: nothing is rebuilt, nothing is pulled from Git.

---

## 2. Where Revisions Actually Live

Run `kubectl get rs` next to any Deployment that has been updated a few times and the history is sitting right there. To study the incident, Advik replayed the same releases on a `kind` cluster running Kubernetes 1.34, this time with the default limit and a reason on every deploy. The outputs in this lesson come from that replay, trimmed to revisions 5 to 7 to keep them short; names will differ on yours.

```bash
kubectl -n exams get rs -l app=exam-api \
  -o custom-columns='NAME:.metadata.name,REVISION:.metadata.annotations.deployment\.kubernetes\.io/revision,DESIRED:.spec.replicas,IMAGE:.spec.template.spec.containers[0].image'
```

*Custom columns pull the revision annotation and the image out of each ReplicaSet. The dots inside the annotation key are escaped with a backslash.*

```plaintext
NAME                  REVISION   DESIRED   IMAGE
exam-api-5d8b9c6f7    5          0         registry.example.com/learn/exam-api:4.1.3
exam-api-6f9c7d8b4    7          18        registry.example.com/learn/exam-api:4.2.0
exam-api-8c5b7f9d6    6          0         registry.example.com/learn/exam-api:4.2.0-exp
```

- **deployment.kubernetes.io/revision:** an annotation the Deployment controller writes on each ReplicaSet. It is the number you see in rollout history. The Deployment carries the same annotation with its current revision.
- **pod-template-hash:** a label on each ReplicaSet and its Pods, computed from the Pod template. It keeps Pods of different versions apart and lets the controller find the ReplicaSet that matches a template.
- **DESIRED 0:** an old revision. Its Pods are gone but its template is kept, ready to be scaled up again.

![A Deployment named exam-api, shown as a black header, carries the annotation revision 7. It points to three ReplicaSets. ReplicaSet 6f9c7d8b4 is revision 7 with 18 Pods, highlighted in yellow, and it leads to 18 running Pods that share the same hash label. ReplicaSet 8c5b7f9d6 is revision 6 with 0 Pods, and ReplicaSet 5d8b9c6f7 is revision 5 with 0 Pods. Both of these lead to a grey box called saved Pod templates, the targets for rollout undo.](../images/kubernetes-revision-history/1796028692933-373634047.png)

*Only the current revision runs Pods. Older revisions are ReplicaSets kept at zero.*

---

## 3. What Creates a New Revision

The controller hashes the Pod template, which is everything under `spec.template`. If the hash matches an existing ReplicaSet, no new revision is made. If it is new, a new ReplicaSet and a new revision number appear.

| Change you make | New revision? | Why |
|---|---|---|
| kubectl set image to a new tag | Yes | The container image is part of the Pod template |
| Change an env var, resource limit or probe in the template | Yes | Anything under spec.template changes the hash |
| kubectl rollout restart | Yes | It adds a restartedAt annotation to the Pod template |
| kubectl scale or an HPA changing replicas | No | replicas sits outside the Pod template |
| Change strategy, maxSurge or minReadySeconds | No | These are Deployment settings, not template fields |
| Edit an annotation on the Deployment metadata | No | Top level metadata is not part of the template |
| Update a ConfigMap the Pods read | No | The template still points to the same ConfigMap name |

The last row catches many teams. If the bug is in a ConfigMap, the revision history will not show it and a rollback will not undo it. Teams that want config in their history put a version in the ConfigMap name, such as `exam-api-config-v12`, so changing it changes the template.

---

## 4. Reading the History With kubectl

#### List every revision

```bash
kubectl -n exams rollout history deployment/exam-api
```

```plaintext
deployment.apps/exam-api
REVISION  CHANGE-CAUSE
5         4.1.3 faster result page
6         4.2.0-exp Friday experiment, do not promote
7         4.2.0 new answer autosave
```

Revisions 1 to 4 are trimmed here. On a long lived Deployment the oldest numbers drop off the top as the limit cleans them up. The CHANGE-CAUSE column is only as good as what your team writes into it, which the next section covers.

#### Inspect one revision

```bash
kubectl -n exams rollout history deployment/exam-api --revision=5
```

*Shows the full Pod template saved in that revision. Add `-o yaml` to get it as YAML instead.*

```plaintext
deployment.apps/exam-api with revision #5
Pod Template:
  Labels:       app=exam-api
                pod-template-hash=5d8b9c6f7
  Annotations:  kubernetes.io/change-cause: 4.1.3 faster result page
  Containers:
   exam-api:
    Image:      registry.example.com/learn/exam-api:4.1.3
    Port:       8080/TCP
    Host Port:  0/TCP
    Environment:
      DB_POOL_SIZE:  20
    Mounts:     <none>
  Volumes:      <none>
```

#### Compare two revisions

There is no built in diff command for revisions, but plain `diff` with bash process substitution does the job without leaving temp files behind.

```bash
diff <(kubectl -n exams rollout history deployment/exam-api --revision=5) \
     <(kubectl -n exams rollout history deployment/exam-api --revision=7)
```

```plaintext
1c1
< deployment.apps/exam-api with revision #5
---
> deployment.apps/exam-api with revision #7
4,5c4,5
<                 pod-template-hash=5d8b9c6f7
<   Annotations:  kubernetes.io/change-cause: 4.1.3 faster result page
---
>                 pod-template-hash=6f9c7d8b4
>   Annotations:  kubernetes.io/change-cause: 4.2.0 new answer autosave
8c8
<     Image:      registry.example.com/learn/exam-api:4.1.3
---
>     Image:      registry.example.com/learn/exam-api:4.2.0
12c12
<       DB_POOL_SIZE:  20
---
>       DB_POOL_SIZE:  5
```

Look at the last change. Version 4.2.0 also dropped the database pool from 20 connections to 5. With 40,000 students pressing Submit, five connections per Pod were nowhere near enough. Two minutes of diffing would have shown Advik the real cause.

---

## 5. Recording a Change Cause

The CHANGE-CAUSE column comes from the `kubernetes.io/change-cause` annotation. The controller copies the Deployment's annotations onto the new ReplicaSet, so whatever the annotation says at rollout time becomes the label for that revision. The old `--record` flag that filled it automatically is deprecated, so set it yourself.

#### Option 1: in the manifest

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  namespace: exams
  annotations:
    kubernetes.io/change-cause: "4.1.3 faster result page"
spec:
  replicas: 18
  revisionHistoryLimit: 10
  selector:
    matchLabels:
      app: exam-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      containers:
        - name: exam-api
          image: registry.example.com/learn/exam-api:4.1.3
          ports:
            - containerPort: 8080
          env:
            - name: DB_POOL_SIZE
              value: "20"
```

*Change the annotation in the same commit that changes the image, so the reason and the change always travel together.*

#### Option 2: from the deploy script

```bash
#!/usr/bin/env bash
set -euo pipefail

VERSION="$1"
REASON="$2"
NS="exams"
APP="exam-api"

kubectl -n "$NS" rollout pause "deployment/$APP"
kubectl -n "$NS" set image "deployment/$APP" "$APP=registry.example.com/learn/$APP:$VERSION"
kubectl -n "$NS" annotate "deployment/$APP" kubernetes.io/change-cause="$VERSION $REASON" --overwrite
kubectl -n "$NS" rollout resume "deployment/$APP"
kubectl -n "$NS" rollout status "deployment/$APP" --timeout=300s
```

*Pausing first means the image change and the annotation land as one revision with the right reason.*

Running it with `./deploy.sh 4.1.4 restore pool size 20` prints the following on a healthy rollout:

```plaintext
deployment.apps/exam-api paused
deployment.apps/exam-api image updated
deployment.apps/exam-api annotated
deployment.apps/exam-api resumed
Waiting for deployment "exam-api" rollout to finish: 5 out of 18 new replicas have been updated...
Waiting for deployment "exam-api" rollout to finish: 12 out of 18 new replicas have been updated...
deployment "exam-api" successfully rolled out
```

> **Note**
> 
> A good change cause names the version and the reason in a few words, such as `4.1.4 restore pool size 20`. Ticket numbers and Git short SHAs work well too. `update` or `fix` tells the person on call nothing.

---

## 6. revisionHistoryLimit and Cleanup

Old ReplicaSets are not kept forever. The field `spec.revisionHistoryLimit` says how many old ReplicaSets at zero replicas to keep. The default is 10. When there are more than that, the controller deletes the oldest ones.

![Lifecycle of a revision in two rows. First row: the Pod template changes, for example a new image or env var. A new ReplicaSet is created and gets the next revision number, highlighted in yellow. The old ReplicaSet is scaled down to 0. Second row: the old ReplicaSet is kept as history with its template saved in etcd. The controller checks whether the count is over revisionHistoryLimit, highlighted in yellow. If it is, the oldest ReplicaSet is deleted by the controller, shown in black.](../images/kubernetes-revision-history/1796028694025-926859943.png)

*Each rollout pushes one more ReplicaSet into history, and the limit decides when the oldest one falls off.*

| Limit | What you get | When it fits |
|---|---|---|
| 0 | No old ReplicaSets at all, so rollout undo has nothing to go back to | Almost never; only if GitOps redeploys are your only rollback |
| 1 to 3 | Very short memory, a bad Friday deploy can push the good version out | Huge clusters with thousands of Deployments and tight etcd limits |
| 5 to 10 | About a week or two of releases for most teams | The sensible default range |
| Above 20 | Lots of extra objects in etcd and long kubectl get rs lists | Rarely worth it |

Each old ReplicaSet is a few kilobytes, so 10 per Deployment costs almost nothing. A limit of 1 saved Advik's team a few hundred objects and cost 38 minutes of broken exams.

---

## 7. How Rollback Changes the Numbers

Rolling back to a revision does not move the pointer backwards. It copies that revision's template into the Deployment, which counts as a new rollout, so it gets a new number.

```bash
kubectl -n exams rollout undo deployment/exam-api --to-revision=5
kubectl -n exams rollout history deployment/exam-api
```

```plaintext
deployment.apps/exam-api rolled back
deployment.apps/exam-api
REVISION  CHANGE-CAUSE
6         4.2.0-exp Friday experiment, do not promote
7         4.2.0 new answer autosave
8         4.1.3 faster result page
```

Revision 5 has vanished and revision 8 has appeared with the same change cause. That is the same ReplicaSet, `exam-api-5d8b9c6f7`, scaled back up and given a new number. The controller also writes a `deployment.kubernetes.io/revision-history` annotation on it with the value `5`, so the old number is not lost.

> 💡 **Why it works this way**
> 
> The template hash of revision 5 and the rolled back version are identical, so the controller finds the existing ReplicaSet instead of creating a duplicate. One template, one ReplicaSet, and the newest number always marks what is running now.

---

## 8. Advik's Exam Morning, Replayed Properly

Two weeks later the team rehearsed the same failure on staging with limit 10, change causes from the deploy script and a short runbook.

1. **Alert:** submit errors cross 5% at 10:04, three minutes after a deploy.
2. **Read the history:** `kubectl rollout history deployment/exam-api` shows revisions 1 to 9 with clear reasons.
3. **Find the last good one:** revision 8 says `4.1.4 restore pool size 20` and ran clean for four days.
4. **Confirm the difference:** diff revisions 8 and 9, which shows the image and one env var changed.
5. **Roll back to it:** `kubectl rollout undo deployment/exam-api --to-revision=8`, then `kubectl rollout status`.
6. **Fix forward later:** the real fix goes through Git and CI with its own change cause, so history stays readable.

From alert to recovered: 1 minute 50 seconds. Same cluster, same kubectl, same people. The only difference was that the history was kept and labelled.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a rollback restores only the Pod template; replicas, strategy, ConfigMaps and database data stay as they are.
- Reality: kubectl scale never creates a revision, because replicas live outside the template.
- Reality: revisions come from Deployment ReplicaSets; Helm keeps its own separate release history.
- Reality: undo with no flag goes back one step, which may be another bad build.

**❌ Cons**

- Myth: rolling back puts the whole app back exactly as it was.
- Myth: every kubectl command on a Deployment adds a line to history.
- Myth: helm history and kubectl rollout history are the same list.
- Myth: rollout undo always takes you to the last good version.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never setting a change cause | History shows  and nobody knows which revision is good | Set kubernetes.io/change-cause on every deploy from CI |
| Hard coding one change cause in the manifest | Every revision carries the same stale message | Update it in the same commit as the image tag |
| Setting revisionHistoryLimit very low, like 1 | The known good version is cleaned up before you need it | Keep 5 to 10 |
| Deleting old ReplicaSets by hand | Rollback targets disappear | Let the limit clean up |
| Running undo without reading history | You land on another broken build | Check history and use --to-revision |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where does Kubernetes store Deployment revisions? | As old ReplicaSets at zero replicas, numbered by the deployment.kubernetes.io/revision annotation |
| Which changes create a new revision? | Only changes to spec.template; scaling and strategy changes do not |
| What does revisionHistoryLimit do? | Caps how many old ReplicaSets are kept, default 10; 0 disables rollback |
| How do you record why a change was made? | kubernetes.io/change-cause annotation, set by CI since --record is deprecated |
| What happens to numbers after a rollback? | The old ReplicaSet is reused and gets the next number; the old number is dropped from the list |

#### A weak answer and a strong one

> Kubernetes keeps a history of deployments and you can see it with rollout history and go back with undo.

> Each revision is an old ReplicaSet scaled to zero, numbered by an annotation. Only Pod template changes create one, so scaling and ConfigMap edits never show up. We keep revisionHistoryLimit at 10 and our pipeline writes kubernetes.io/change-cause with the version and ticket. In one incident I diffed two revisions and found a pool size change that the release notes missed, then used undo with --to-revision to go straight to the last good one.

The strong answer explains the mechanism, names the limit and the annotation, and ends with a real incident.

---

## 11. Try This Today

This takes about 20 minutes on a free local cluster such as `kind` or `minikube`.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`
- **Make history:** run `kubectl set image deployment/web nginx=nginx:1.28`, then annotate the change cause, then repeat with `nginx:1.29`.
- **Read it:** `kubectl rollout history deployment/web` and inspect each revision with `--revision`.
- **Prove scaling is not a revision:** `kubectl scale deployment/web --replicas=5` and check the history again.
- **Roll back:** `kubectl rollout undo deployment/web --to-revision=1` and watch revision 1 turn into revision 4.
- **Test the limit:** `kubectl patch deployment web -p '{"spec":{"revisionHistoryLimit":2}}'`, roll out two more images and count the ReplicaSets with `kubectl get rs`.

---

## 12. Key Takeaways

- A revision is an old ReplicaSet at zero replicas holding a saved Pod template.
- Only changes under spec.template create a new revision; scaling, strategy and ConfigMap edits do not.
- Write kubernetes.io/change-cause on every deploy so the history explains itself.
- Keep revisionHistoryLimit between 5 and 10; too low and your good version disappears.
- Rolling back reuses the old ReplicaSet and gives it the next number.
- Next up is **Deployment Manifest**, which walks through every field of a production Deployment YAML and what each one controls.
