# oc rollout

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-rollout

Neel was the on call SRE at a food delivery startup in Gurugram. The `order-api` service ran six pods on OpenShift 4.16 and handled about 1,800 orders a minute at the dinner peak. At 8:05 PM on a Friday a developer released version 2.5.0. The pods started, the readiness probes passed, and the rollout finished cleanly. Two minutes later the payments dashboard showed 18 percent of order confirmations failing with a timeout to a new internal service.

Neel knew the fix was to go back to 2.4.1. The trouble was how. It took 22 minutes to find the old image tag in a Slack thread, edit the Deployment YAML by hand, mistype the tag once and wait for a second rollout. The company later worked out that those minutes cost roughly ₹9 lakh in cancelled orders and refunds. The next bad release was rolled back in 40 seconds with one command. This lesson covers that command family, `oc rollout`.

![Map of this topic. A black header node reads oc rollout and points to six parts. What a rollout is, a new ReplicaSet while the old one shrinks. Watch with status, wait, timeout and exit code. Restart, pause, resume, control when pods change. Undo and history, back to a known good revision. Neel's dinner rush, a bad release at 8 PM. Interview questions, what they really ask.](../images/openshift-oc-rollout/1796027176836-347002165.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rollout Is

> 💡 **In one line**
> 
> `oc rollout` is the command family that watches, pauses, resumes, restarts and rolls back the rollout a Deployment performs every time its pod template changes, by working with the ReplicaSet revisions the Deployment keeps.

A Deployment never edits running pods. When you change anything under `spec.template`, such as the image, an environment variable or a resource limit, the Deployment controller creates a **new ReplicaSet** with the new template. It scales the new ReplicaSet up and the old one down in small steps. That process is the **rollout**.

The old ReplicaSet is not deleted. It is kept at zero replicas as a **revision**, up to `revisionHistoryLimit`, which defaults to 10. Those saved revisions are what make an instant rollback possible: going back simply scales an old ReplicaSet up again.

Changes outside the template, such as `spec.replicas`, do not create a revision. Scaling from 6 to 10 pods is not a rollout.

---

## 2. How a Rolling Update Moves Pods

Here is the Deployment Neel's team uses. `maxUnavailable: 0` means the service never drops below six ready pods during a release, and `maxSurge: 25%` allows two extra pods at a time (25 percent of 6, rounded up).

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: food-prod
  labels:
    app: order-api
spec:
  replicas: 6
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  selector:
    matchLabels:
      app: order-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: order-api
    spec:
      containers:
        - name: app
          image: quay.io/swiftbite/order-api:v2.4.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*order-api Deployment. The readiness probe decides when a new pod counts as available.*

![How a rolling update works. A black node at the top says the Deployment template changes, oc set image to v2.5.0. It splits into two: the new ReplicaSet scales up by maxSurge, in yellow, and the old ReplicaSet scales down by maxUnavailable, in white. Both lead to readiness probe passes, the pod joins the Service. That leads to a black final node, rollout complete, all 6 pods on the new revision.](../images/openshift-oc-rollout/1796027177542-613919605.png)

*Two ReplicaSets trade pods until the new one owns them all.*

| Field | Default | What it controls |
|---|---|---|
| strategy.type | RollingUpdate | Recreate kills all old pods first, causing downtime |
| maxSurge | 25% | Extra pods allowed above replicas during the update |
| maxUnavailable | 25% | Pods allowed to be not ready during the update |
| progressDeadlineSeconds | 600 | Seconds without progress before the rollout is marked failed |
| revisionHistoryLimit | 10 | Old ReplicaSets kept for rollback |

---

## 3. Watching a Rollout With status

`oc rollout status` waits and prints progress until the rollout finishes or fails. The outputs in this lesson are from an OpenShift 4.16 cluster; your names and timings will differ.

```bash
oc set image deployment/order-api app=quay.io/swiftbite/order-api:v2.5.0 -n food-prod
oc rollout status deployment/order-api -n food-prod --timeout=5m
```

*Change the image, then block until the rollout is done or five minutes pass.*

```plaintext
deployment.apps/order-api image updated
Waiting for deployment "order-api" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "order-api" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "order-api" rollout to finish: 2 old replicas are pending termination...
Waiting for deployment "order-api" rollout to finish: 5 of 6 updated replicas are available...
deployment "order-api" successfully rolled out
```

The exit code is what makes it useful in pipelines. It is `0` on success and non zero if the timeout passes or the Deployment hits its progress deadline.

```plaintext
error: deployment "order-api" exceeded its progress deadline
```

> **Note**
> 
> A rollout that succeeds only means pods became ready. It does not mean the release is good. Neel's 2.5.0 passed every readiness check and still broke payments, which is why you also watch error rates after `status` returns.

---

## 4. History and Undo

Every revision can carry a reason in the `kubernetes.io/change-cause` annotation. Set it on each release, or the history is a column of `<none>`.

```bash
oc annotate deployment/order-api kubernetes.io/change-cause="image v2.5.0" --overwrite -n food-prod
oc rollout history deployment/order-api -n food-prod
```

*Record why this revision exists, then list the saved revisions.*

```plaintext
deployment.apps/order-api annotated
deployment.apps/order-api
REVISION  CHANGE-CAUSE
3         image v2.3.9
4         image v2.4.1
5         image v2.5.0
```

#### Look inside one revision

```bash
oc rollout history deployment/order-api --revision=4 -n food-prod
```

```plaintext
deployment.apps/order-api with revision #4
Pod Template:
  Labels:	app=order-api
	pod-template-hash=5c7f9d8b6d
  Annotations:	kubernetes.io/change-cause: image v2.4.1
  Containers:
   app:
    Image:	quay.io/swiftbite/order-api:v2.4.1
    Port:	8080/TCP
    Readiness:	http-get http://:8080/healthz/ready delay=10s timeout=1s period=5s #success=1 #failure=3
```

#### Roll back

```bash
oc rollout undo deployment/order-api -n food-prod
oc rollout undo deployment/order-api --to-revision=4 -n food-prod
```

*Without a flag, undo goes to the previous revision. `--to-revision` picks an exact one.*

```plaintext
deployment.apps/order-api rolled back
```

Undo is a normal rolling update in reverse, so it respects `maxSurge` and `maxUnavailable`. The restored template also gets a new revision number: after rolling back to 4, `history` shows revisions 3, 5 and 6, where 6 is the old 2.4.1 template.

> 💡 **Undo and GitOps**
> 
> If Argo CD or OpenShift GitOps manages the Deployment, `oc rollout undo` is a temporary bandage. The next sync puts the bad image back from Git. Use undo to stop the bleeding, then revert the commit in Git straight away.

---

## 5. Restart, Pause and Resume

#### Restart every pod without changing the image

```bash
oc rollout restart deployment/order-api -n food-prod
```

*Adds a `kubectl.kubernetes.io/restartedAt` annotation to the template, which triggers a normal rolling update.*

```plaintext
deployment.apps/order-api restarted
```

Use it when a pod needs to reread a changed ConfigMap or Secret that is mounted as environment variables, or to clear a bad connection pool. It is far safer than deleting pods by hand, because it follows the rolling update rules.

#### Batch several changes into one rollout

```bash
oc rollout pause deployment/order-api -n food-prod
oc set image deployment/order-api app=quay.io/swiftbite/order-api:v2.5.1 -n food-prod
oc set env deployment/order-api PAYMENT_TIMEOUT_MS=4000 -n food-prod
oc set resources deployment/order-api -c app --limits=memory=1536Mi -n food-prod
oc rollout resume deployment/order-api -n food-prod
```

*While paused, template changes are saved but no pods move. Resume starts one rollout with all three changes.*

```plaintext
deployment.apps/order-api paused
deployment.apps/order-api image updated
deployment.apps/order-api updated
deployment.apps/order-api resource requirements updated
deployment.apps/order-api resumed
```

Without the pause, each of those three commands would start its own rollout and your pods would restart three times. A paused Deployment cannot be rolled back, so always resume before you try `undo`.

---

## 6. Subcommand Reference

| Subcommand | Works on | What it does |
|---|---|---|
| status | Deployment, StatefulSet, DaemonSet | Waits and reports progress, non zero exit on failure |
| history | Deployment, StatefulSet, DaemonSet | Lists revisions and their change cause |
| undo | Deployment, StatefulSet, DaemonSet | Rolls back to the previous or a chosen revision |
| restart | Deployment, StatefulSet, DaemonSet | Rolling restart of every pod |
| pause and resume | Deployment | Hold template changes, then release them as one rollout |
| latest, retry, cancel | DeploymentConfig only | Legacy OpenShift object, deprecated since OpenShift 4.14 |

You will still meet `DeploymentConfig` on older clusters, where `oc rollout latest dc/name` started a new deployment. New work should use Kubernetes Deployments, and the commands above are the ones that matter.

---

## 7. Neel's Rollback, Done Properly

After the ₹9 lakh evening, Neel changed two things: the on call runbook and the release pipeline.

![Incident flow from top to bottom. oc rollout status shows the rollout is stuck or errors are rising. oc rollout history finds the last good revision. oc rollout undo with to-revision 4, in yellow. oc rollout status again confirms old pods are back and ready. The final black node: fix forward in Git so the next sync agrees.](../images/openshift-oc-rollout/1796027178286-300999824.png)

*The rollback path Neel's team now follows during an incident.*

1. **Confirm the cause:** errors started within minutes of the release, so the release is the first suspect.
2. **Find the target:** `oc rollout history` shows revision 4 as `image v2.4.1`.
3. **Roll back:** `oc rollout undo deployment/order-api --to-revision=4`.
4. **Watch it finish:** `oc rollout status` until it prints successfully rolled out.
5. **Check the business metric:** confirmation failures drop back under 0.2 percent.
6. **Make it stick:** revert the image tag in Git so GitOps does not reapply 2.5.0.

The pipeline now refuses to call a release done until `rollout status` passes, and rolls back on its own if it does not.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS=food-prod
APP=order-api
TAG="$1"

oc set image "deployment/$APP" "app=quay.io/swiftbite/$APP:$TAG" -n "$NS"
oc annotate "deployment/$APP" kubernetes.io/change-cause="image $TAG" --overwrite -n "$NS"

if ! oc rollout status "deployment/$APP" -n "$NS" --timeout=5m; then
  echo "rollout of $TAG failed, rolling back" >&2
  oc rollout undo "deployment/$APP" -n "$NS"
  oc rollout status "deployment/$APP" -n "$NS" --timeout=5m
  exit 1
fi

echo "$APP is on $TAG"
```

*deploy.sh: the last step of the release pipeline, run as `./deploy.sh v2.5.1`.*

Three weeks later version 2.6.0 had a slow database migration and never became ready. The pipeline hit the five minute timeout, ran `undo` and posted the failure to the team channel. Customers never noticed. The next manual rollback, for a logic bug that probes could not catch, took Neel 40 seconds from decision to green dashboard.

---

## 8. Common Myths

**✅ Pros**

- Reality: undo reverts only the pod template; replicas and other spec fields stay as they are.
- Reality: a successful rollout only proves pods are ready, not that the release works.
- Reality: oc rollout restart follows rolling update rules, so it avoids downtime.
- Reality: under GitOps, the rollback must also happen in Git.

**❌ Cons**

- Myth: oc rollout undo restores the whole Deployment exactly as it was.
- Myth: successfully rolled out means the release is healthy.
- Myth: restarting a Deployment always causes an outage.
- Myth: undo is a permanent fix even when Argo CD manages the app.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never setting change-cause | History is all none during an incident | Annotate every release with the image tag |
| Deleting pods to restart them | Several go at once and capacity drops | Use oc rollout restart |
| No readiness probe | Broken pods join the Service right away | Add a real readiness check |
| Running undo on a paused Deployment | The rollback is refused | Resume first, then undo |
| revisionHistoryLimit set to 0 | No old ReplicaSets, nothing to roll back to | Keep at least 3 to 10 revisions |
| Rolling back only in the cluster | GitOps sync brings the bad image back | Revert the change in Git too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you roll back a Deployment? | history, undo with --to-revision, status, then fix in Git |
| What triggers a new revision? | Any change to spec.template; scaling does not |
| How do you fail a pipeline on a bad rollout? | rollout status with --timeout and its exit code |
| Why pause a Deployment? | Batch several template changes into one rollout |
| Deployment vs DeploymentConfig rollouts? | DC is deprecated since 4.14; latest, retry, cancel are DC only |

#### A weak answer and a strong one

> If a release is bad, I edit the YAML and put the old image back.

> Each template change creates a new ReplicaSet revision. I check oc rollout history, where every release is annotated with its image tag, then run oc rollout undo with --to-revision and watch oc rollout status. Because we use Argo CD, I revert the commit in Git right after so the next sync does not reapply it. Our pipeline also runs rollout status with a timeout and rolls back automatically when it fails.

The strong answer explains the mechanism, gives exact commands in order, covers GitOps and shows the candidate has automated it.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 20 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24:latest --replicas=3`.
- **Release twice:** `oc set env deployment/web RELEASE=v2` creates revision 2. Annotate its change cause, then break it on purpose with `oc set image deployment/web httpd-24=registry.access.redhat.com/ubi9/httpd-24:no-such-tag`.
- **Watch it fail:** `oc rollout status deployment/web --timeout=90s` and note the non zero exit code with `echo $?`.
- **Roll back:** `oc rollout history deployment/web`, then `oc rollout undo deployment/web --to-revision=2`.
- **Restart and clean up:** `oc rollout restart deployment/web`, then `oc delete deployment web`.

---

## 12. Key Takeaways

- Every pod template change creates a new ReplicaSet revision; `oc rollout` manages those revisions.
- `status` with `--timeout` gives a reliable exit code for pipelines.
- Annotate releases with `kubernetes.io/change-cause` so `history` is readable.
- `undo --to-revision` rolls back in seconds; under GitOps, revert in Git as well.
- `restart` replaces pods safely, and `pause` plus `resume` batches changes into one rollout.
- Next up is **oc scale**, which shows how to change the number of pods by hand and how that interacts with autoscalers and quotas.
