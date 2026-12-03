# Rollback

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rollback

Charvi was a platform engineer at an event ticketing company in Pune. Every Friday evening the company opened ticket sales for big concerts, and the checkout API ran as 12 Pods in a Kubernetes Deployment. One Friday at 7:40 PM, twenty minutes before a sale opened, a developer pushed version 3.4.0. The Pods started, passed their readiness probes, and the rollout finished cleanly. Then the sale opened and 22% of payments began to fail. A config change had cut the timeout to the payment gateway from 3 seconds to 300 milliseconds.

Nobody on the call wanted to roll back, because the release also carried a fix the business had asked for. For 38 minutes the team tried to patch forward, building a new image, waiting for CI, deploying again. By the time someone typed `kubectl rollout undo`, about 6,100 checkout attempts had failed. Then a second engineer, not knowing the first had already acted, ran the same command again and flipped the cluster straight back to the broken version. Charvi spent the weekend writing a proper rollback runbook, and this topic follows it.

![Map of this topic. A black header node labelled Rollback points to six parts. Revisions, old ReplicaSets at zero. Rollout history, with a change cause. What it skips, config, data and replicas. rollout undo, one step or to revision N. Rollback at work, Charvi's Friday sale. Interview questions, what they really ask.](../images/kubernetes-rollback/1796028483066-217102360.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rollback Really Is

> 💡 **In one line**
> 
> A Kubernetes rollback puts a Deployment's Pod template back to an earlier saved revision, and the Deployment controller then rolls Pods to that older version using the same rolling update rules it uses for any change.

There is no separate rollback engine. When you roll back, Kubernetes copies the Pod template from an older revision into the Deployment. The controller sees that the template changed, finds the old ReplicaSet that already matches it, and scales that ReplicaSet up while scaling the current one down. Your `maxSurge`, `maxUnavailable`, readiness probes and `minReadySeconds` all still apply.

That is good news. Because the old ReplicaSet still exists, its image is usually still cached on the nodes and its Pods are a known good shape. A rollback is often the fastest safe action available during an incident, much faster than building and shipping a fix.

> Roll back first, investigate second. A bad deploy is the one outage you can usually end with a single command.

---

## 2. Where Old Versions Live: Revisions and ReplicaSets

Every time the Pod template of a Deployment changes, the controller creates a new ReplicaSet and gives it a revision number. Changing only `replicas` does not create a revision, because the template did not change. The old ReplicaSets are kept at zero replicas, and the number kept is controlled by `spec.revisionHistoryLimit`, which defaults to 10.

```bash
kubectl -n payments get replicasets -l app=checkout-api
```

*Each ReplicaSet is one saved version of the Pod template. The suffix is the pod-template-hash.*

On the ticketing cluster, right after Charvi's rollback finished, the output looked like this; your names and ages will differ.

```plaintext
NAME                      DESIRED   CURRENT   READY   AGE
checkout-api-6d9c8b7f5d   0         0         0       9d
checkout-api-7b5f9c6d48   12        12        12      3d
checkout-api-85c4d7f9b6   0         0         0       41m
```

The ReplicaSet created 41 minutes ago is the broken 3.4.0 version, now at zero. The 3 day old one is version 3.3.1, scaled back up to 12. Each ReplicaSet stores its revision in the `deployment.kubernetes.io/revision` annotation, which is how `kubectl` maps a revision number to a ReplicaSet.

![How kubectl rollout undo works, top to bottom. A black node shows Deployment checkout-api, now on revision 3 and broken. It points to a yellow node: kubectl rollout undo copies the revision 2 template. That splits into two white nodes: the ReplicaSet of revision 2 scales from 0 up to 12, and the ReplicaSet of revision 3 scales from 12 down to 0. The revision 2 ReplicaSet leads to a yellow node: now revision 4, the same ReplicaSet with a new number. The revision 3 ReplicaSet leads to a grey node: kept at zero, still listed as revision 3.](../images/kubernetes-rollback/1796028484203-835380640.png)

*A rollback reuses the old ReplicaSet and gives it the next revision number.*

> **Note**
> 
> When you roll back to revision 2, that ReplicaSet gets the next number, revision 4, and revision 2 disappears from the history list. Revision numbers always move forward, even when the code moves backward.

---

## 3. Reading Rollout History

Before you roll back, you need to know what you are rolling back to. `kubectl rollout history` lists the saved revisions.

```bash
kubectl -n payments rollout history deployment/checkout-api
```

```plaintext
deployment.apps/checkout-api 
REVISION  CHANGE-CAUSE
1         v3.2.0 first release on Kubernetes
2         v3.3.1 add UPI intent flow
3         v3.4.0 gateway timeout from config
```

The CHANGE-CAUSE column is empty, shown as `<none>`, unless someone sets the `kubernetes.io/change-cause` annotation. The old `--record` flag that used to fill it is deprecated, so set the annotation yourself, either in the manifest or with `kubectl annotate` right after a change.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: payments
  annotations:
    kubernetes.io/change-cause: "v3.3.1 add UPI intent flow"
spec:
  replicas: 12
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  minReadySeconds: 20
  selector:
    matchLabels:
      app: checkout-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: checkout-api
          image: registry.example.com/shop/checkout-api:3.3.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
```

*The checkout Deployment with a change cause, 10 saved revisions, and a 300 second progress deadline.*

To see exactly what a revision contained, ask for it by number. This shows the full Pod template, so you can confirm the image tag before you jump to it.

```bash
kubectl -n payments rollout history deployment/checkout-api --revision=2
```

```plaintext
deployment.apps/checkout-api with revision #2
Pod Template:
  Labels:	app=checkout-api
	pod-template-hash=7b5f9c6d48
  Annotations:	kubernetes.io/change-cause: v3.3.1 add UPI intent flow
  Containers:
   checkout-api:
    Image:	registry.example.com/shop/checkout-api:3.3.1
    Port:	8080/TCP
    Host Port:	0/TCP
    Readiness:	http-get http://:8080/healthz/ready delay=0s timeout=1s period=5s #success=1 #failure=3
    Environment:	<none>
    Mounts:	<none>
  Volumes:	<none>
```

---

## 4. Rolling Back: undo and --to-revision

#### Go back one step

```bash
kubectl -n payments rollout undo deployment/checkout-api
```

*With no revision given, undo goes to the revision just before the current one.*

```plaintext
deployment.apps/checkout-api rolled back
```

This is the command that bit Charvi's team twice. The first undo moved from revision 3 to the old revision 2, which became revision 4. The second undo then went to the revision before 4, which was the broken revision 3. Plain undo is a toggle between the last two versions, so only one person should run it, and everyone else should watch.

#### Go back to a named revision

```bash
kubectl -n payments rollout undo deployment/checkout-api --to-revision=2
```

*Safer in a group incident: the target is explicit, so running it twice does no harm.*

#### Preview, then watch

```bash
kubectl -n payments rollout undo deployment/checkout-api --to-revision=2 --dry-run=server
kubectl -n payments rollout status deployment/checkout-api
```

*Server dry run checks the request without changing anything. rollout status blocks until the rollback finishes.*

```plaintext
Waiting for deployment "checkout-api" rollout to finish: 6 out of 12 new replicas have been updated...
Waiting for deployment "checkout-api" rollout to finish: 3 old replicas are pending termination...
deployment "checkout-api" successfully rolled out
```

A rollback still follows the rolling update rules. With `maxSurge: 25%` and `maxUnavailable: 0`, the 12 Pods are replaced three at a time, and every new Pod must pass readiness and stay ready for `minReadySeconds`. On the ticketing cluster that took about 90 seconds.

---

## 5. What a Rollback Does Not Undo

A Deployment rollback only restores the Pod template. Anything outside that template stays as it is now, and this is where many teams get surprised.

| Change in the bad release | Restored by rollout undo? | What to do |
|---|---|---|
| New container image tag | Yes | Nothing extra |
| Env vars, probes, resources in the template | Yes | Nothing extra |
| Edited ConfigMap or Secret data, same name | No, Pods read the current data | Revert the ConfigMap too, or use versioned names |
| Replica count or HPA settings | No, replicas are not part of a revision | Scale separately if needed |
| Database schema migration | No | Write migrations that old code can tolerate |
| Service, Ingress or NetworkPolicy changes | No, they are separate objects | Revert those manifests from Git |

Charvi's bad timeout lived in a ConfigMap called `checkout-config`. The first undo brought back the old image, but the Pods still mounted the edited ConfigMap, so errors dropped only partly. The fix in the runbook is to create a new ConfigMap per release, like `checkout-config-v341`, and reference that name in the Pod template. Then the config change is part of the template, and a rollback brings the old config back too.

> **Note**
> 
> If Argo CD or Flux syncs the cluster from Git, a manual undo puts the cluster out of sync with Git, and with auto sync turned on the bad version can come straight back. In GitOps setups, roll back with a `git revert` of the release commit, or pause auto sync before using kubectl.

---

## 6. Catching Bad Rollouts Automatically

Kubernetes never rolls back on its own. If new Pods do not become ready within `progressDeadlineSeconds`, the Deployment gets a `Progressing` condition with reason `ProgressDeadlineExceeded`, and `kubectl rollout status` exits with an error. Something has to act on that signal, and the simplest place is your deploy script.

```bash
#!/usr/bin/env bash
set -euo pipefail

TAG="${1:?usage: deploy.sh <image-tag>}"
NS="payments"
APP="checkout-api"
IMAGE="registry.example.com/shop/checkout-api:${TAG}"

kubectl -n "$NS" set image "deployment/$APP" "$APP=$IMAGE"
kubectl -n "$NS" annotate "deployment/$APP" kubernetes.io/change-cause="deploy $TAG from CI" --overwrite

if ! kubectl -n "$NS" rollout status "deployment/$APP" --timeout=300s; then
  echo "Rollout of $TAG did not become healthy, rolling back"
  kubectl -n "$NS" rollout undo "deployment/$APP"
  kubectl -n "$NS" rollout status "deployment/$APP" --timeout=300s
  exit 1
fi

echo "Rollout of $TAG is healthy"
```

*deploy.sh: if the rollout does not become healthy within 5 minutes, undo it and fail the pipeline.*

When a rollout gets stuck, the pipeline log shows this, and then the undo runs.

```plaintext
Waiting for deployment "checkout-api" rollout to finish: 3 out of 12 new replicas have been updated...
error: deployment "checkout-api" exceeded its progress deadline
Rollout of 3.4.2 did not become healthy, rolling back
deployment.apps/checkout-api rolled back
```

This script catches Pods that crash or never pass readiness. It cannot catch Charvi's original bug, where Pods were healthy but payments failed. For that, teams use progressive delivery tools like Argo Rollouts or Flagger, which watch error rate metrics during a release and abort on their own. The next topics on deployment strategies build towards that.

![Incident decision flow in two rows. Top row, left to right: alert fires because errors jump, then a yellow node asks recent deploy and points to rollout history, then a yellow node says roll back first with rollout undo. Bottom row, left to right: watch it finish with rollout status, then verify recovery through errors and latency, then a black node says fix forward and commit the real fix.](../images/kubernetes-rollback/1796028485070-359034624.png)

*When errors start right after a release, undo first and debug later.*

---

## 7. Charvi's Runbook, Replayed Properly

Three weeks later a release of version 3.5.0 raised the error rate on the checkout API from 0.3% to 9% within two minutes. This time the team followed the runbook.

1. **Name one driver:** Charvi takes the incident, and only the driver runs commands against the cluster.
2. **Check history:** `kubectl -n payments rollout history deployment/checkout-api` shows 3.5.0 went out four minutes ago.
3. **Confirm the target:** `--revision=6` shows image 3.4.3, the last good release.
4. **Roll back by number:** `kubectl -n payments rollout undo deployment/checkout-api --to-revision=6`.
5. **Watch it:** `kubectl -n payments rollout status deployment/checkout-api` reports success in 88 seconds.
6. **Verify:** the error rate on the dashboard falls back to 0.3%, and the change cause is updated with the incident number.
7. **Fix forward later:** the bug is fixed in Git on Monday, reviewed, and shipped as 3.5.1.

> 💡 **What changed**
> 
> The commands were the same ones the team had all along. What changed was the order: roll back before debugging, use an explicit revision number, give one person the keyboard, and keep config inside the Pod template so the rollback restores everything that matters.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes only marks a stuck rollout; your pipeline or a tool like Argo Rollouts must act.
- Reality: undo restores the Pod template only; ConfigMap data, schema and replicas stay as they are.
- Reality: rolling back keeps the same rolling update rules, so it is usually zero downtime.
- Reality: rolling back is a normal, healthy habit; mature teams do it without blame.

**❌ Cons**

- Myth: Kubernetes rolls back a bad Deployment automatically.
- Myth: rollout undo puts the whole application back exactly as it was.
- Myth: a rollback kills every Pod at once and causes an outage.
- Myth: rolling back means the team failed, so it is better to fix forward.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Two people run plain undo | The second undo flips back to the broken version | One driver, and use --to-revision |
| No change cause set | History shows only numbers, so nobody knows which one is good | Set kubernetes.io/change-cause on every release |
| revisionHistoryLimit set to 0 or 1 | The good ReplicaSet is gone, nothing to roll back to | Keep the default 10, or at least 3 |
| Editing a shared ConfigMap in place | Rollback restores the image but not the config | Version ConfigMap names per release |
| Using kubectl undo with GitOps auto sync | The sync puts the bad version back | git revert the release commit |

---

## 10. Interview Questions on This Topic

Rollback questions usually come right after rolling update questions, and interviewers like real incident stories here.

| Question | What a strong answer includes |
|---|---|
| How do you roll back a Deployment? | rollout history, rollout undo, --to-revision, then rollout status |
| Where are old versions stored? | Old ReplicaSets at zero replicas, limited by revisionHistoryLimit |
| What happens to the revision number? | The restored ReplicaSet gets the next number; the old number disappears |
| Does Kubernetes roll back automatically? | No; progressDeadlineSeconds only sets a condition, tools or scripts must act |
| What does a rollback not restore? | ConfigMap and Secret data, schema changes, replicas, other objects |

#### A weak answer and a strong one

> I would run kubectl rollout undo and it goes back to the old version.

> Every template change creates a ReplicaSet with a revision, and old ones are kept at zero up to revisionHistoryLimit. I check rollout history, confirm the target with --revision, then run rollout undo --to-revision and watch rollout status. It only restores the Pod template, so I version ConfigMaps per release, and in GitOps I revert the commit instead. Our deploy script also undoes automatically when rollout status times out.

The strong answer explains the mechanism, names the limits and shows the candidate has automated it. Those three parts lead to follow up questions the candidate can comfortably answer.

---

## 11. Try This Today

Practise a full rollback on a free local cluster in about 20 minutes.

- **Create a cluster:** install kind or minikube and run `kind create cluster` or `minikube start`.
- **Deploy v1:** `kubectl create deployment web --image=nginx:1.26 --replicas=4`, then annotate it with a change cause.
- **Release v2 and a broken v3:** `kubectl set image deployment/web nginx=nginx:1.27`, then `kubectl set image deployment/web nginx=nginx:9.99` and watch the Pods hit ImagePullBackOff.
- **Roll back:** run `kubectl rollout history deployment/web`, then `kubectl rollout undo deployment/web --to-revision=2`, and check history again to see revision 2 become revision 4.
- **Break it on purpose:** run plain `rollout undo` twice and watch it toggle, so it never surprises you in a real incident.

---

## 12. Key Takeaways

- A rollback copies an old Pod template back into the Deployment and rolls Pods using the normal rolling update rules.
- Old versions live as ReplicaSets at zero replicas, up to revisionHistoryLimit, which defaults to 10.
- Use rollout history with a change cause, roll back with --to-revision, and confirm with rollout status.
- Rollback does not restore ConfigMap data, schema changes, replicas or other objects.
- Kubernetes does not roll back by itself; a pipeline or a progressive delivery tool has to act.
- Next up is **Scaling**, which shows how to change the number of Pods by hand and how that differs from a rollout.
