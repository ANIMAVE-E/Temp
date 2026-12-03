# Rollbacks

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rollbacks

Myra was an SRE at a payments startup in Gurugram. The `settlement-api` service ran as 8 pods on OpenShift 4.17 and processed UPI callbacks from partner banks, about 280 every minute in the evening rush. At 7:40 PM the team shipped version 3.2, which changed how retries were handled. The rollout finished cleanly. Every pod was ready.

Four minutes later the error rate on callbacks climbed to 58%. A bug in the new retry code was rejecting valid callbacks from one large bank. The team panicked and did what felt natural: checked out the old Git tag, rebuilt the 3.1 image and pushed it through the pipeline. The build alone took 14 minutes, the pipeline 8 more. By the time 3.1 was back, 4,200 callbacks had failed and the finance team spent the next morning reconciling them by hand.

In the incident review, a senior engineer asked one question: why rebuild? The previous version was still sitting in the cluster, ready to come back with a single command. That question is what this topic is about.

![Map of this topic. A black header node reads Rollbacks and points to six parts. What a rollback is, an old template rolled out. Under the hood, ReplicaSets and revisions. The commands, undo and to-revision. What it does not undo, config, data and schema. Automating it, pipelines and GitOps. And interview questions, what they really ask.](../images/openshift-rollbacks/1796026515009-790478461.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rollback Is

> 💡 **In one line**
> 
> A rollback in OpenShift takes the pod template of an earlier revision of a Deployment and rolls it out again, using the same rolling update strategy, so the app returns to the previous version without rebuilding anything.

A rollback is not a special emergency mode. It is a normal rolling update whose target happens to be an older template. That means everything from the previous topic still applies: `maxSurge`, `maxUnavailable`, readiness probes and graceful shutdown decide how smoothly the old version comes back.

It is also fast for a practical reason. The old image is usually still cached on the worker nodes, so new pods skip the image pull and start quickly. Myra's 22 minute rebuild could have been a rollback of about 70 seconds.

> **Note**
> 
> OpenShift 4 recommends Kubernetes Deployments. The older DeploymentConfig had its own `oc rollback` command and could roll back automatically when a deployment failed. DeploymentConfigs have been deprecated since OpenShift 4.14, so this topic uses Deployments and `oc rollout undo`.

---

## 2. What Happens Under the Hood

Every time the pod template changes, the Deployment controller creates a new ReplicaSet and gives it a revision number in the annotation `deployment.kubernetes.io/revision`. Old ReplicaSets are not deleted. They are scaled to zero and kept, up to `revisionHistoryLimit`, which defaults to 10.

Those zero pod ReplicaSets are your rollback points. When you undo, the controller copies the old template back into the Deployment. Because that template already matches an existing ReplicaSet, the controller reuses it, scales it up and gives it the next revision number.

![Rollback flow in two rows. First row: revision 2, version 3.1, kept at 0 pods, goes into oc rollout undo, highlighted in yellow, which copies the revision 2 template. That becomes revision 4, version 3.1, which scales up to 8 pods, shown in black. An arrow leads down to the second row: revision 3, version 3.2, the bad release, shown in grey, is scaled down under the same rolling strategy.](../images/openshift-rollbacks/1796026516548-485115137.png)

*Undo reuses the old ReplicaSet and renumbers it as the newest revision.*

Notice the renumbering. If you had revisions 1, 2 and 3, and undo to 2, the history now shows 1, 3 and 4. Revision 2 has not disappeared; it has become revision 4. This trips people up when they run undo twice in a row, because the second undo goes back to revision 3, the bad one.

---

## 3. The Rollback Commands

First look at what you can roll back to. The output below is from Myra's cluster after the bad release; your revisions will differ.

```bash
oc rollout history deployment/settlement-api -n payments
```

```plaintext
deployment.apps/settlement-api
REVISION  CHANGE-CAUSE
1         <none>
2         <none>
3         <none>
```

To check what a revision contains before going back to it, ask for that one revision. It prints the full pod template, including the image.

```bash
oc rollout history deployment/settlement-api -n payments --revision=2 | grep -i image
```

```plaintext
    Image:	image-registry.openshift-image-registry.svc:5000/payments/settlement-api@sha256:4f9a1c27e0b8d3a6f5c2e1b7d9a8c6e4f3b2a1d0c9e8f7a6b5c4d3e2f1a0b9c8
```

Then roll back. With no flag, `undo` goes to the previous revision. With `--to-revision`, it goes to the one you name.

```bash
oc rollout undo deployment/settlement-api -n payments
oc rollout undo deployment/settlement-api -n payments --to-revision=2
oc rollout status deployment/settlement-api -n payments --timeout=5m
```

*Run only one of the two undo commands. The status command then waits for the old version to be fully back.*

```plaintext
deployment.apps/settlement-api rolled back
Waiting for deployment "settlement-api" rollout to finish: 4 out of 8 new replicas have been updated...
Waiting for deployment "settlement-api" rollout to finish: 2 old replicas are pending termination...
deployment "settlement-api" successfully rolled out
```

- **Paused Deployments:** you cannot undo a paused Deployment. Run `oc rollout resume` first.
- **In the web console:** open the Deployment, go to the ReplicaSets tab, and you can see each revision with its image and pod count.
- **Stuck rollouts:** undo works in the middle of a rollout too. If the new pods never became ready, undo simply scales the old ReplicaSet back to full size.

---

## 4. What a Rollback Does Not Undo

This is the part that catches experienced engineers. `oc rollout undo` only restores the pod template. Anything outside that template stays exactly as it is now.

| Thing that changed | Undone by oc rollout undo? | What to do instead |
|---|---|---|
| Container image, env values, probes, resources in the template | Yes | Nothing extra |
| A ConfigMap or Secret the pods read | No | Revert the object, then oc rollout restart |
| Replica count or an HPA | No, replicas are not part of the template | Scale or edit the HPA separately |
| Service, Route or NetworkPolicy | No | Revert from Git and apply |
| Database schema migrations | No | Keep migrations backward compatible |
| Data written by the bad version | No | Repair the data with a script or replay |
| An image tag that was overwritten | No, the tag now points at new content | Deploy by digest or immutable tags |

The last row deserves attention. If revision 2 says `settlement-api:stable` and someone pushed the bad build to `:stable`, rolling back to revision 2 brings back the bad code. Pinning images by digest, as Myra's team now does, makes every revision point at exactly one image forever.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: settlement-api
  namespace: payments
spec:
  replicas: 8
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: settlement-api
  template:
    metadata:
      labels:
        app: settlement-api
    spec:
      containers:
        - name: settlement-api
          image: image-registry.openshift-image-registry.svc:5000/payments/settlement-api@sha256:4f9a1c27e0b8d3a6f5c2e1b7d9a8c6e4f3b2a1d0c9e8f7a6b5c4d3e2f1a0b9c8
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
```

*Image by digest and enough history kept, so every rollback lands on exactly the image it shows.*

---

## 5. Roll Back or Roll Forward?

Rolling back is the right first move most of the time, but not always. The question is what actually changed.

![Decision flow, top to bottom. A black node, bad release detected, errors after a rollout, leads to a yellow decision, what changed? If the pod template changed, run oc rollout undo and be back in about a minute. If a ConfigMap or Secret changed, revert the config and then run rollout restart. If there was a breaking schema change, roll forward and ship a fixed build, shown in grey.](../images/openshift-rollbacks/1796026517869-101197324.png)

*Undo fixes template changes. Other changes need their own revert or a roll forward.*

- **Roll back:** when the bug is in the code or the template and the old version still works with today's data and schema.
- **Revert config:** when the release only changed a ConfigMap or Secret. Undo would do nothing useful.
- **Roll forward:** when the new version ran a migration the old version cannot read, such as a dropped or renamed column. Going back would make things worse, so you ship a quick fix instead.

> 💡 **The habit that makes rollbacks safe**
> 
> Teams that roll back confidently make every release reversible by design: schema changes are additive first (expand), old columns are removed only in a later release (contract), and new behaviour sits behind a feature flag that can be switched off without a deploy.

---

## 6. Automating the Rollback

A human at 7:44 PM is slow. Myra's team now lets the pipeline decide. If the rollout fails or a deep health check fails afterwards, the script rolls back on its own.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS="payments"
APP="settlement-api"
REPO="image-registry.openshift-image-registry.svc:5000/payments/settlement-api"
DIGEST="${1:?usage: deploy-or-undo.sh sha256:DIGEST}"

oc set image "deployment/${APP}" "${APP}=${REPO}@${DIGEST}" -n "${NS}"

if oc rollout status "deployment/${APP}" -n "${NS}" --timeout=6m \
  && curl -fsS --retry 5 --retry-delay 6 https://settlement.example.in/health/deep >/dev/null; then
  echo "Release ${DIGEST} is healthy"
  exit 0
fi

echo "Release failed, rolling back ${APP}"
oc rollout undo "deployment/${APP}" -n "${NS}"
oc rollout status "deployment/${APP}" -n "${NS}" --timeout=6m
exit 1
```

*deploy-or-undo.sh: deploy by digest, verify, and undo automatically on failure.*

The deep health check matters because `oc rollout status` only proves the pods are ready. Myra's 3.2 release passed every readiness check and still rejected callbacks.

#### If you use GitOps

With Red Hat OpenShift GitOps (Argo CD), Git is the source of truth. Running `oc rollout undo` by hand works for a moment, but if self heal is on, Argo CD sees the drift and puts the bad version straight back. The proper rollback is a `git revert` of the release commit, which Argo CD then syncs. For automatic rollback based on metrics, progressive delivery tools such as Argo Rollouts can abort a release and return traffic to the stable version.

---

## 7. Myra's Incident, Replayed Properly

Three weeks later, at 8:15 PM, a release of version 3.4 shipped with a smaller bug that rejected about 6% of callbacks. This is how it went.

1. **Detect:** the deep health check in the pipeline failed 40 seconds after the rollout finished.
2. **Undo:** the script ran `oc rollout undo` automatically, with no human in the loop.
3. **Recover:** the 3.3 pods started from cached images and were all ready in 68 seconds.
4. **Confirm:** `oc rollout history` showed 3.3 as the newest revision, and callback errors dropped to zero.
5. **Count the damage:** 31 failed callbacks, replayed by the bank retry the same evening.
6. **Fix forward later:** the bug was fixed in 3.4.1 the next morning, with no pressure.

From 4,200 failed callbacks to 31. Same team, same cluster. The only difference was trusting the revisions OpenShift was already keeping.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the old version in an incident | Twenty minutes of extra downtime | oc rollout undo to the last good revision |
| Running undo twice | Second undo returns to the bad release | Use --to-revision with a checked number |
| Reusing mutable tags like :stable | Rollback pulls the bad image again | Deploy by digest or unique tags |
| Setting revisionHistoryLimit to 0 or 1 | No old ReplicaSets left to roll back to | Keep the default 10 or at least 5 |
| Expecting undo to revert ConfigMaps | Bad config stays live after the rollback | Revert the ConfigMap, then restart |
| Manual undo under Argo CD self heal | Argo CD restores the bad version | git revert and let Argo CD sync |

---

## 9. Common Myths

**✅ Pros**

- Reality: undo restores only the pod template; config, data and schema stay as they are.
- Reality: a Deployment never rolls back on its own; a pipeline or a person must run undo.
- Reality: a rollback is a normal rolling update, so it follows the same strategy and probes.
- Reality: the old revision is renumbered as the newest revision after an undo.

**❌ Cons**

- Myth: oc rollout undo puts the whole application back exactly as it was.
- Myth: OpenShift automatically rolls back a Deployment when its pods fail.
- Myth: a rollback kills all new pods at once and starts the old ones together.
- Myth: after an undo the history still shows the old revision number unchanged.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you roll back a Deployment? | oc rollout history, then undo or --to-revision, then rollout status |
| How does it work internally? | Old ReplicaSets kept at zero, revisionHistoryLimit, template copied back, renumbered |
| What does a rollback not fix? | ConfigMaps, Secrets, schema, data, overwritten tags |
| When would you roll forward instead? | Breaking migrations or a fix faster than a revert |
| How does rollback work with GitOps? | git revert the release commit; manual undo gets reverted by self heal |

#### A weak answer and a strong one

> I would run oc rollout undo and the old version comes back.

> I check oc rollout history and the image in the target revision, then run oc rollout undo with --to-revision and watch rollout status. It only restores the pod template, so if the release also changed a ConfigMap or ran a migration I handle those separately, and we keep migrations backward compatible so a rollback is always safe. We deploy by digest so a revision always means one exact image, and our pipeline undoes automatically if a deep health check fails.

The strong answer shows the commands, the limits of the tool and the habits that make rollbacks reliable, which is what interviewers are really testing.

---

## 11. Try This Today

Practise a rollback for free in the Developer Sandbox for Red Hat OpenShift or on OpenShift Local. It takes about 20 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`.
- **Release a change:** `oc set env deployment/web RELEASE=v2`, then `oc set env deployment/web RELEASE=v3`.
- **Read history:** `oc rollout history deployment/web` and look at `--revision=2`.
- **Roll back:** `oc rollout undo deployment/web --to-revision=2`, then check the history again and spot the renumbering.
- **Break it:** set the image to a tag that does not exist, watch the rollout stall, and undo it while it is stuck.

---

## 12. Key Takeaways

- A rollback rolls out an older pod template using the normal rolling update strategy.
- Old ReplicaSets kept at zero pods, up to revisionHistoryLimit, are your rollback points.
- oc rollout undo restores only the template; ConfigMaps, Secrets, schema and data need their own plan.
- Deploy by digest so every revision always means the same image.
- Under GitOps, roll back with git revert, not a manual undo.
- Next up is **Deployment history**, which shows how to read revisions, record why each change happened and keep an audit trail of every release.
