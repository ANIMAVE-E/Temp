# rollout

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rollout

Samar worked as a DevOps engineer at a movie ticket booking company in Hyderabad. On a Friday at 10 AM, advance bookings opened for the biggest Telugu release of the year, and about 12,000 people were on the site within minutes. At 10:05 a developer asked Samar to push version 3.2.0 of the booking API with a small seat map fix. Samar ran `kubectl apply` and moved on.

Version 3.2.0 had a wrong database host in its environment. The pods started, the Deployment had no readiness probe, so Kubernetes marked them ready immediately and sent them traffic. Every payment call returned a 500. Samar's first instinct was to find the old YAML in Git, but the file there was two releases behind. Editing it by hand and reapplying took 18 minutes, and by then social media was full of screenshots of failed bookings. The senior engineer watched the post mortem and said one sentence: *this was a 40 second fix with kubectl rollout undo*.

![Map of this topic. A black header node, kubectl rollout, points to six parts. What rollout does, manage Deployment updates. undo, back to a good revision. Rolling updates, ReplicaSets and revisions. restart, pause and resume, the everyday controls. status and history, watch and audit. And interview questions, what they really ask.](../images/kubernetes-rollout/1796029359203-790607475.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl rollout Actually Does

> 💡 **In one line**
> 
> `kubectl rollout` is the command group for managing updates to Deployments, DaemonSets and StatefulSets: it lets you watch an update finish, see past revisions, go back to an earlier one, restart pods safely, and pause or resume a Deployment's rollout.

Changing a Deployment's pod template, for example its image, environment variables or resource limits, starts a **rollout**. Kubernetes replaces old pods with new ones step by step. `kubectl rollout` does not start that process on its own; it gives you the controls around it.

| Subcommand | What it does | Works on |
|---|---|---|
| `status` | Waits and reports until the rollout finishes or fails | Deployment, DaemonSet, StatefulSet |
| `history` | Lists revisions and their change cause | Deployment, DaemonSet, StatefulSet |
| `undo` | Goes back to the previous or a chosen revision | Deployment, DaemonSet, StatefulSet |
| `restart` | Replaces all pods with a fresh rolling update | Deployment, DaemonSet, StatefulSet |
| `pause` and `resume` | Stops and restarts rollouts so you can batch changes | Deployment only |

---

## 2. How a Rolling Update Works

A Deployment does not manage pods directly. It manages **ReplicaSets**, and each ReplicaSet runs pods from one version of the pod template. Every time the template changes, the Deployment creates a new ReplicaSet and gives it a new revision number.

![Rolling update in two rows. Top row from left to right: a black node, set image, creates a new pod template. The Deployment records revision 4. The new ReplicaSet, in yellow, adds one pod. Bottom row: the readiness probe reports the new pod is ready. The old ReplicaSet removes one pod. Repeat, in yellow, until all pods are new. The new ReplicaSet connects down to the readiness probe.](../images/kubernetes-rollout/1796029360629-594819590.png)

*Old ReplicaSets are kept with zero pods. That is what makes undo possible.*

How fast the swap happens is set in the Deployment. This is the spec the booking team uses now:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: production
spec:
  replicas: 4
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: booking-api
          image: registry.example.in/booking-api:3.1.4
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
```

*maxSurge 1 and maxUnavailable 0 mean one extra pod at a time and never fewer than 4 ready pods.*

- **maxSurge:** how many pods above `replicas` may exist during the update. The default is 25%.
- **maxUnavailable:** how many pods may be not ready during the update. The default is also 25%.
- **revisionHistoryLimit:** how many old ReplicaSets to keep for undo. The default is 10.
- **progressDeadlineSeconds:** how long the Deployment may go without progress before it is marked as failed. The default is 600.
- **readinessProbe:** the gate. Without it, a pod counts as ready as soon as its container starts, which is exactly what hurt Samar.

---

## 3. Watching and Auditing: status and history

The outputs below are from a kind cluster running Kubernetes 1.34; your names and hashes will differ.

#### Watch a rollout finish

```bash
kubectl -n production set image deployment/booking-api booking-api=registry.example.in/booking-api:3.2.1
kubectl -n production rollout status deployment/booking-api --timeout=300s
```

*`rollout status` blocks until the update completes, fails, or the timeout runs out. Its exit code is what a pipeline checks.*

```plaintext
deployment.apps/booking-api image updated
Waiting for deployment "booking-api" rollout to finish: 1 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 1 old replicas are pending termination...
deployment "booking-api" successfully rolled out
```

If new pods never become ready, the Deployment eventually reports `error: deployment "booking-api" exceeded its progress deadline` and the command exits with a non zero code.

#### Record why each revision exists

The old `--record` flag is deprecated. Set the `kubernetes.io/change-cause` annotation instead, right after changing the image.

```bash
kubectl -n production annotate deployment/booking-api kubernetes.io/change-cause="image 3.2.1, seat map fix" --overwrite
kubectl -n production rollout history deployment/booking-api
```

```plaintext
deployment.apps/booking-api 
REVISION  CHANGE-CAUSE
2         image 3.1.4, payment retry
3         image 3.2.0, seat map fix
4         image 3.2.1, seat map fix
```

```bash
kubectl -n production rollout history deployment/booking-api --revision=3
```

*Shows the full pod template of one revision, so you can see exactly which image and settings it had.*

---

## 4. undo: Going Back in Seconds

```bash
kubectl -n production rollout undo deployment/booking-api
kubectl -n production rollout undo deployment/booking-api --to-revision=2
```

*The first goes back one revision. The second goes to a specific revision from the history list.*

```plaintext
deployment.apps/booking-api rolled back
```

Undo is not magic. It copies the pod template of the older ReplicaSet back into the Deployment, which starts a normal rolling update. That has three consequences worth remembering.

- The old revision gets a **new** number. Undo to revision 2 makes it revision 5, and 2 disappears from the history list.
- Only the pod template comes back. A changed ConfigMap, Secret or replica count is not reverted.
- If the Deployment was edited with `kubectl apply`, Git still holds the bad version. Fix Git too, or the next apply or Argo CD sync brings the bug back.

DaemonSets and StatefulSets support undo too, but they do not use ReplicaSets. They store old templates in objects called ControllerRevisions, which you can list with `kubectl get controllerrevisions`. The commands you type are the same, so the habit carries over to every workload type.

---

## 5. restart, pause and resume

#### Restart every pod without changing anything

```bash
kubectl -n production rollout restart deployment/booking-api
```

*Useful after rotating a Secret that pods read only at startup.*

```plaintext
deployment.apps/booking-api restarted
```

Restart adds a `kubectl.kubernetes.io/restartedAt` timestamp to the pod template. That counts as a change, so a normal rolling update runs and the history gets a new revision. It is far safer than `kubectl delete pods -l app=booking-api`, which kills every pod at once.

#### Batch several changes into one rollout

```bash
kubectl -n production rollout pause deployment/booking-api
kubectl -n production set image deployment/booking-api booking-api=registry.example.in/booking-api:3.3.0
kubectl -n production set resources deployment/booking-api -c booking-api --limits=cpu=500m,memory=512Mi
kubectl -n production rollout resume deployment/booking-api
```

*While paused, template changes pile up. Resume starts one rollout with all of them.*

```plaintext
deployment.apps/booking-api paused
deployment.apps/booking-api image updated
deployment.apps/booking-api resource requirements updated
deployment.apps/booking-api resumed
```

> **Note**
> 
> You cannot undo a paused Deployment. kubectl refuses and asks you to resume it first. Pause and resume work only on Deployments, not on DaemonSets or StatefulSets.

---

## 6. Rollout in a CI Pipeline

Most releases at the booking company now go through this script, called from GitHub Actions with the new image tag.

```bash
#!/usr/bin/env bash
set -euo pipefail

app="booking-api"
ns="production"
tag="${1:?usage: deploy.sh <tag>}"
image="registry.example.in/${app}:${tag}"

kubectl -n "$ns" set image "deployment/$app" "$app=$image"
kubectl -n "$ns" annotate "deployment/$app" kubernetes.io/change-cause="deploy $tag" --overwrite

if ! kubectl -n "$ns" rollout status "deployment/$app" --timeout=300s; then
  echo "Rollout of $tag failed, rolling back" >&2
  kubectl -n "$ns" rollout undo "deployment/$app"
  kubectl -n "$ns" rollout status "deployment/$app" --timeout=300s
  exit 1
fi

echo "Deployed $tag"
```

*deploy.sh: change the image, record why, wait, and undo automatically if pods never become ready.*

![Pipeline decision from top to bottom. The pipeline runs set image and records the change cause. Then rollout status with a 300 second timeout, highlighted in yellow. If pods are ready in time, the release is done and the script exits 0, shown in black. On a timeout or progress deadline, rollout undo returns to the previous revision, and then the pipeline fails loudly so the team gets alerted, shown in grey.](../images/kubernetes-rollout/1796029361679-985635719.png)

*The exit code of rollout status is the whole decision.*

---

## 7. Samar's Release, Replayed Properly

Three weeks later, a bigger release went out during another sale. This time the steps were different.

1. **Gate first:** a readiness probe on `/healthz` that checks the database connection, plus `maxUnavailable: 0`.
2. **Ship through the script:** `deploy.sh 3.4.0` sets the image and the change cause.
3. **Watch:** the first new pod failed its readiness probe because of a missing variable, so the old pods kept serving every request.
4. **Auto undo:** after 300 seconds, `rollout status` exited non zero and the script ran `rollout undo`.
5. **Confirm:** `rollout history` showed the good image as the newest revision.
6. **Fix forward:** the developer fixed the variable, Git was updated, and 3.4.1 went out cleanly.

> 💡 **What changed**
> 
> The bad build was just as broken as 3.2.0. But with a readiness gate, the bad pod never received traffic, and with rollout status plus undo in the pipeline, nobody had to hunt for old YAML. Users saw zero failed bookings.

---

## 8. Common Myths

**✅ Pros**

- Reality: undo only restores the pod template; ConfigMaps, Secrets and replicas stay as they are.
- Reality: rollout restart does a rolling replacement, so a healthy Deployment keeps serving.
- Reality: rollouts are only as safe as your readiness probe.
- Reality: undo creates a new revision number; history moves forward, never backward.

**❌ Cons**

- Myth: rollout undo puts the whole app back exactly as it was.
- Myth: rollout restart causes downtime like deleting all pods.
- Myth: a rolling update is always zero downtime by default.
- Myth: after undo to revision 2, the Deployment is on revision 2 again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Broken pods get traffic the moment they start | Add a readiness probe that checks real dependencies |
| Not waiting on rollout status in CI | Pipeline goes green while pods crash | Run `rollout status --timeout` and check its exit code |
| Leaving CHANGE-CAUSE empty | History shows only numbers during an incident | Set the `kubernetes.io/change-cause` annotation |
| Undo without fixing Git | Next sync or apply brings the bug back | Revert or fix the manifest in Git right after |
| Setting revisionHistoryLimit to 0 | Old ReplicaSets are deleted, undo has nothing to use | Keep the default of 10 or at least a few |

---

## 10. Interview Questions on This Topic

Rollouts come up in almost every Kubernetes interview, often framed as a production incident.

| Question | What a strong answer includes |
|---|---|
| How does a rolling update work? | New ReplicaSet scales up, old scales down, gated by readiness, controlled by maxSurge and maxUnavailable |
| A bad release is live. What do you do? | rollout undo, confirm with status and history, then fix Git |
| What does undo not revert? | ConfigMaps, Secrets, replica count and anything outside the pod template |
| How do you restart pods safely? | rollout restart, which adds a restartedAt annotation and rolls |
| How does CI know a deploy failed? | Exit code of rollout status with a timeout, plus progressDeadlineSeconds |

#### A weak answer and a strong one

> If a deployment goes wrong I will delete it and apply the old YAML again.

> I would run kubectl rollout undo, which brings back the previous ReplicaSet's pod template through a normal rolling update, then watch rollout status and check history. Undo does not touch ConfigMaps or Secrets, so I check those too, and I revert the change in Git so Argo CD does not reapply it. In our pipeline rollout status with a timeout triggers undo automatically.

The strong answer is fast, explains what undo really does, knows its limits, and closes the loop with Git and automation.

---

## 11. Try This Today

About 25 minutes on a free local cluster with kind or minikube.

- **Create:** `kubectl create deployment web --image=nginx:1.26 --replicas=4`.
- **Update:** `kubectl set image deployment/web nginx=nginx:1.27`, then watch it with `kubectl rollout status deployment/web`.
- **Break it:** set the image to `nginx:does-not-exist` and run status with `--timeout=60s`. Look at the pods stuck in ImagePullBackOff.
- **Recover:** run `kubectl rollout undo deployment/web`, then `kubectl rollout history deployment/web` and notice the new revision number.
- **Restart:** run `kubectl rollout restart deployment/web` and watch `kubectl get rs` as a new ReplicaSet takes over.

---

## 12. Key Takeaways

- kubectl rollout manages updates: status, history, undo, restart, pause and resume.
- Every pod template change creates a new ReplicaSet and revision; old ones are kept for undo.
- Readiness probes and maxUnavailable decide whether a rolling update is truly safe.
- Undo restores only the pod template, gets a new revision number, and must be followed by a Git fix.
- In CI, rollout status with a timeout plus automatic undo turns an outage into a failed pipeline.
- Next up is **scale**, which shows how to change replica counts quickly and how manual scaling interacts with autoscalers.
