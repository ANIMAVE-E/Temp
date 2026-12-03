# Rollback Strategy

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-rollback-strategy

Prisha was the release owner for the order service at a food delivery company in Hyderabad. On a Friday at 7:40 PM, right as the dinner rush started, version 4.12 went out to all six pods. Within four minutes the checkout error rate climbed from 0.3% to 18%. Around 2,200 orders a minute were coming in, so roughly 400 people every minute were stuck on a spinning payment screen.

Everyone agreed in the war room call: roll back. Then the trouble started. The previous image had been pushed with the tag `latest`, and 4.12 had overwritten it, so nobody could say which image was the last good one. Worse, 4.12 had shipped a database migration that renamed a column, and the old code crashed when it could not find it. The rollback that should have taken two minutes took 47. Finance later estimated around ₹9 lakh in lost orders. On Monday Prisha was asked to write a real rollback strategy, and this lesson follows that work.

![Map of this topic. A black header node called Rollback Strategy points to six parts. What it really is, a tested way back. Roll back or forward, picking the way back. Kubernetes and Helm, undo, history and rollback. Database changes, expand and contract. Automated rollback inside the pipeline. Interview questions, what they really ask.](../images/ci-cd-rollback-strategy/1796024532387-448529141.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rollback Strategy Really Is

> 💡 **In one line**
> 
> A rollback strategy is a written, tested and mostly automated plan for returning production to the last known good version within minutes, including the code, its configuration and any data changes that came with the release.

Every deployment strategy from this module, rolling, blue green, canary, assumes you can go back. A rollback strategy is the part that makes that assumption true. It answers four questions before the release, not during the incident: **what** is the last good version, **who** decides to roll back, **how** it is done, and **how fast** it must finish.

The most useful number here is **time to restore**. It is one of the four DORA metrics, and strong teams restore service in under an hour, often in minutes. Prisha's 47 minutes came from decisions nobody had made in advance, not from slow tools.

---

## 2. Roll Back, Roll Forward or Switch Off

Rolling back is not the only way out of a bad release. Pick the fastest safe option for the situation.

| Option | What you do | Best when | Watch out for |
|---|---|---|---|
| Roll back | Redeploy the previous artifact and config | The bad change is new and the old version still works with today's data | Schema changes the old code cannot read |
| Roll forward | Ship a quick fix as a new version | The fix is tiny and the pipeline is fast | Writing code under pressure adds new bugs |
| Switch off a flag | Turn the feature flag off at runtime | The risky code is behind a flag | Flags that were never tested in the off state |
| Shift traffic back | Move the load balancer to blue, or abort the canary | Blue green or canary is in use | The old environment must still be running |
| Restore data | Restore a database backup or snapshot | Data was corrupted, not just the code | Slow and loses writes made since the backup |

The rule most on call teams follow is simple: **if a release happened recently and things broke, roll back first and debug later.**

![Decision flow for an incident. A black node says the alert fires with checkout errors at 18%. A yellow question asks whether there was a release in the last hour. If yes, a yellow node says roll back first to the last good revision. If no, a white node says investigate infra, traffic and dependencies. After the rollback, a white node asks whether errors are back to normal within 5 minutes. If yes, the black final node says debug the bad build calmly in staging. If no, the flow goes to investigate.](../images/ci-cd-rollback-strategy/1796024533179-500975071.png)

*Recent release plus new errors means roll back first. Debug once customers are safe.*

---

## 3. What Makes a Release Safe to Roll Back

A rollback is only as good as the preparation behind it. These are the properties Prisha's team now checks before any release is allowed out.

- **Immutable, versioned artifacts:** every image is tagged with a version or Git SHA, such as `order-service:4.11.3`, and a tag is never reused. With `latest` you cannot name the thing you want back.
- **Old artifacts kept:** the registry keeps at least the last 10 releases. Cleanup policies that delete images older than 7 days quietly break rollbacks.
- **Config versioned with the code:** Kubernetes manifests, Helm values and environment settings live in Git, so rolling back code also rolls back its config.
- **Backward compatible database changes:** the previous version of the app must still run against the new schema. Section 5 covers how.
- **Health signals:** a readiness probe and a clear metric, like error rate or p95 latency, decide whether a release is good.
- **A rehearsed procedure:** the rollback has been run in staging recently, not just written in a wiki.

> **Note**
> 
> If you cannot answer "which exact image would we roll back to?" in ten seconds, the release is not ready to ship.

---

## 4. Rolling Back on Kubernetes and Helm

Kubernetes keeps old ReplicaSets for a Deployment, and each one is a revision you can return to. Two fields in the Deployment control how well this works.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: prod
spec:
  replicas: 6
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      containers:
        - name: app
          image: registry.example.com/order-service:4.12.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
```

*`revisionHistoryLimit` keeps 10 old ReplicaSets to roll back to (10 is also the default). `progressDeadlineSeconds` marks a rollout as failed after 5 minutes without progress, and the readiness probe stops broken pods from getting traffic.*

#### See the history, then undo

```bash
kubectl -n prod rollout history deployment/order-service
kubectl -n prod rollout undo deployment/order-service --to-revision=41
kubectl -n prod rollout status deployment/order-service --timeout=5m
```

*`rollout history` lists revisions. `rollout undo` without `--to-revision` goes back one step; with it, you pick the exact revision.*

On a cluster where each deploy sets the `kubernetes.io/change-cause` annotation, the output looks like this; your revision numbers will differ.

```plaintext
deployment.apps/order-service
REVISION  CHANGE-CAUSE
40        deploy registry.example.com/order-service:4.11.2
41        deploy registry.example.com/order-service:4.11.3
42        deploy registry.example.com/order-service:4.12.0

deployment.apps/order-service rolled back
Waiting for deployment "order-service" rollout to finish: 4 of 6 updated replicas are available...
Waiting for deployment "order-service" rollout to finish: 5 of 6 updated replicas are available...
deployment "order-service" successfully rolled out
```

Without that annotation the CHANGE-CAUSE column just says `<none>`, and picking the right revision turns into guesswork. One more detail: after an undo, revision 41 is renumbered as 43, because Kubernetes treats the rollback as a new rollout.

#### Helm releases

```bash
helm history order-service -n prod --max 3
helm rollback order-service 41 -n prod --wait --timeout 5m
```

*Helm stores each release revision with its chart and values, so a rollback restores both together.*

```plaintext
REVISION  UPDATED                   STATUS      CHART                 APP VERSION  DESCRIPTION
40        Mon Nov 23 19:02:11 2026  superseded  order-service-2.8.1   4.11.2       Upgrade complete
41        Thu Nov 26 18:47:30 2026  superseded  order-service-2.8.2   4.11.3       Upgrade complete
42        Fri Nov 27 19:40:05 2026  deployed    order-service-2.9.0   4.12.0       Upgrade complete
Rollback was a success! Happy Helming!
```

With GitOps tools like Argo CD, the cleanest rollback is a `git revert` of the commit that changed the image tag, so Git stays the source of truth. Argo CD's own rollback command does not work while automated sync is turned on, because the next sync would put the bad version straight back. With Argo Rollouts canaries, `kubectl argo rollouts abort order-service` sends all traffic back to the stable version.

---

## 5. Database Changes: Where Rollbacks Break

Code is easy to roll back. Data is not. Prisha's 4.12 release renamed `delivery_addr` to `delivery_address` in one step, so the moment it ran, version 4.11 was broken too. Rolling back the code just swapped one error for another.

The fix is the **expand and contract** pattern, also called parallel change. A breaking change is split across small releases, and at every step the previous app version still works.

![Expand and contract as a path. Release 1 expand, add the new column as nullable, highlighted yellow. Release 2 dual write, the app writes both old and new columns. Then backfill, copy old rows across. Release 3 switch reads, the app reads the new column. The black final node is release 4 contract, drop the old column later.](../images/ci-cd-rollback-strategy/1796024533878-970227723.png)

*Each step is safe to roll back on its own. The destructive step comes last, after the new path has proved itself.*

- Only add things in a release: new columns, new tables, new indexes. Never drop or rename in the same release that starts using the new shape.
- Make new columns nullable or give them a default, so old code that does not know about them keeps inserting rows.
- Do the contract step, the drop, at least one release later, once you are sure you will never roll back past it.
- Run migrations as a separate pipeline step before the deploy, and log the schema version so the rollback plan knows where it stands.

---

## 6. Automated Rollback in the Pipeline

A human deciding at 7:44 PM is slow. Prisha's team made the pipeline roll back on its own when the rollout or the smoke test fails. Here is a trimmed GitHub Actions workflow; the cluster login step is left out and is covered in the credentials topic.

```yaml
name: deploy-order-service
on:
  workflow_dispatch:
    inputs:
      image_tag:
        description: Image tag to deploy, for example 4.12.0
        required: true
        type: string
permissions:
  contents: read
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    env:
      IMAGE: registry.example.com/order-service:${{ inputs.image_tag }}
    steps:
      - uses: actions/checkout@v5
      - name: Deploy new image
        run: |
          kubectl -n prod set image deployment/order-service app="$IMAGE"
          kubectl -n prod annotate deployment/order-service kubernetes.io/change-cause="deploy $IMAGE" --overwrite
      - name: Wait for rollout
        run: kubectl -n prod rollout status deployment/order-service --timeout=5m
      - name: Smoke test
        run: ./scripts/smoke-test.sh https://orders.example.com
      - name: Roll back on failure
        if: failure()
        run: |
          kubectl -n prod rollout undo deployment/order-service
          kubectl -n prod rollout status deployment/order-service --timeout=5m
```

*`if: failure()` runs the last step only when an earlier step failed, so a stuck rollout or a failed smoke test triggers the undo automatically.*

```bash
#!/usr/bin/env bash
set -euo pipefail
base_url="$1"
for path in /healthz /api/v1/menu /api/v1/cart/ping; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${base_url}${path}")
  if [ "$code" != "200" ]; then
    echo "FAIL ${path} returned ${code}"
    exit 1
  fi
  echo "OK ${path}"
done
```

*scripts/smoke-test.sh checks three real endpoints and exits non zero on the first bad status code.*

In the job log of a failed run, the important lines look like this:

```plaintext
OK /healthz
OK /api/v1/menu
FAIL /api/v1/cart/ping returned 500
Error: Process completed with exit code 1.
deployment.apps/order-service rolled back
deployment "order-service" successfully rolled out
```

A smoke test only catches loud failures. For quieter ones, such as error rate creeping from 0.3% to 2%, teams use progressive delivery tools like Argo Rollouts or Flagger, which watch Prometheus metrics during a canary and abort on their own when a threshold is crossed.

---

## 7. Prisha's Release, Replayed Properly

Three weeks later a new version, 4.13, had a bug in coupon handling. Here is how that evening went.

1. **Before the release:** the image was tagged `4.13.0`, the migration only added a nullable column, and the runbook named revision 44 as the rollback target.
2. **Deploy:** the workflow rolled out to six pods with `maxUnavailable: 0`.
3. **Detect:** the smoke test hit `/api/v1/cart/ping` and got a 500.
4. **Roll back:** the `if: failure()` step ran `kubectl rollout undo` with no human involved.
5. **Verify:** the rollout status passed and the error rate dashboard was back to 0.3% within 90 seconds.
6. **Learn:** the next morning the team reproduced the bug in staging and shipped 4.13.1 calmly.

> 💡 **What changed**
> 
> The tools were the same ones Prisha had on that Friday. What changed was that every decision, which version, which command, who decides and what about the data, had been made before the release instead of during the outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rollback that has never been rehearsed usually fails in some small way when it matters.
- Reality: code rolls back in seconds, but schema and data changes need their own plan.
- Reality: rolling back first and debugging later is the faster path to happy customers.
- Reality: Git history and immutable tags make the target version obvious and auditable.

**❌ Cons**

- Myth: Kubernetes has rollout undo, so rollback is already handled.
- Myth: if the code rolls back, everything rolls back.
- Myth: a quick fix forward is always better than going back.
- Myth: the latest tag is fine because the team knows what is deployed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying with the latest tag | The previous good image is overwritten and cannot be named | Tag every image with a version or Git SHA, never reuse tags |
| Renaming or dropping columns in one release | The old code crashes after rollback | Use expand and contract across releases |
| Short registry retention | The image you want to roll back to was deleted | Keep at least the last 10 release images |
| Running kubectl rollout undo in a GitOps setup | The next sync restores the bad version | Revert the commit in Git and let it sync |
| No health check after rollback | You assume it worked while errors continue | Run rollout status and watch the error rate |

---

## 10. Interview Questions on This Topic

Rollback questions show whether a candidate has actually handled a bad release.

| Question | What a strong answer includes |
|---|---|
| How do you roll back a Kubernetes Deployment? | rollout history, rollout undo with --to-revision, rollout status, revisionHistoryLimit |
| Roll back or roll forward? | Roll back if a recent release caused it and the data allows; roll forward only for tiny, well understood fixes |
| How do database migrations affect rollback? | Backward compatible changes, expand and contract, destructive steps last |
| How do you roll back with GitOps? | git revert the change, let the controller sync, avoid manual cluster changes |
| How would you automate rollback? | Smoke tests or metric analysis in the pipeline, a failure step that undoes, canary abort |

#### A weak answer and a strong one

> If a deployment fails, we run kubectl rollout undo and it goes back to the old version.

> We tag every image with the Git SHA and keep the last 10, so the rollback target is always clear. Schema changes follow expand and contract, so the previous version still runs. Our pipeline runs a smoke test after rollout status and undoes automatically on failure, and in our GitOps clusters we roll back with git revert. Last quarter that brought our time to restore from about 45 minutes to under two.

The strong answer covers the artifact, the data, the automation and a measured result.

---

## 11. Try This Today

Practise a real rollback on a free local cluster in about 20 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name lab`.
- **Deploy version one:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`, then `kubectl annotate deployment/web kubernetes.io/change-cause="nginx 1.27"`.
- **Ship a broken version:** `kubectl set image deployment/web nginx=nginx:does-not-exist` and watch `kubectl rollout status deployment/web --timeout=60s` fail.
- **Roll back:** check `kubectl rollout history deployment/web`, run `kubectl rollout undo deployment/web`, and confirm all three pods are Running.
- **Write it down:** note how long each step took. That is your first measured time to restore.

---

## 12. Key Takeaways

- A rollback strategy decides the target version, the owner, the command and the time limit before the release.
- Immutable, versioned images and enough registry retention make the rollback target obvious.
- kubectl rollout undo and helm rollback handle code and config; data needs expand and contract.
- In GitOps, roll back with git revert so the controller does not undo your fix.
- Pipelines can roll back automatically with smoke tests, failure steps and canary analysis.
- Next up is **Environment Variables**, which shows how one build gets the right settings in dev, staging and production without being rebuilt.
