# Production

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-production

Siya was an SRE at a bus and train ticketing startup in Gurugram. On the Friday before Diwali, at 6:40 PM, the busiest booking hour of the year, a developer deployed a small fix to the booking API. It went out from a laptop with `kubectl apply`, using a production kubeconfig that half the team had copied over the years. The image had been built locally and tagged `latest`, and it was missing one environment variable.

The new pods crashed on start. The Deployment used the `Recreate` strategy, so every old pod had already been stopped. Bookings failed for 38 minutes. About 4,100 bookings were lost, roughly ₹23 lakh in ticket value. Rolling back took 25 of those minutes, because nobody could say which image had been running before, and the only person who knew was on a flight to Patna.

On Monday the CTO asked Siya a simple question: what has to be true so that this can never happen again? This lesson is Siya's answer.

![Map of this topic. In the centre is Production. Around it are six parts: what it is, where real users live. Who can deploy, through the pipeline with approval and OIDC. Safe rollout config, with probes, surge and a PDB. Verify after deploy, watch errors and then decide. Rollback and freezes, undo in one command. And interview questions, what they really ask.](../images/ci-cd-production/1796025022531-258583520.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Production Is

> 💡 **In one line**
> 
> Production is the live environment that serves real users with real data and real money, so every change to it must be controlled, observable and quickly reversible.

Development is allowed to break. Staging breaking blocks a release. Production breaking is an incident, with users, revenue and sometimes regulators involved. The code in production is usually the same code that passed staging. What makes production different is the **discipline around it**: who can change it, how changes roll out, how you know they worked and how fast you can undo them.

A useful way to think about it: in dev you optimise for speed, in staging for truth, and in production for *safety and recovery time*. Good teams still deploy to production many times a day. They can do that because each deploy is small, gated and easy to reverse.

> The goal is not zero failed deploys. The goal is that a failed deploy hurts almost nobody and is undone in minutes.

---

## 2. The Rules That Make Production Different

| Rule | Why it exists | How it is enforced |
|---|---|---|
| Only the pipeline deploys | Laptops have stale configs and no audit trail | No human write access; CI uses a scoped role |
| Only staged digests ship | What you tested is what you release | Workflow compares the digest with staging |
| A second person approves | Catches the wrong release at the wrong time | Required reviewers on the production environment |
| Rollouts are gradual | A bad version should hit few users first | RollingUpdate with maxUnavailable 0, or canary |
| Every deploy is verified | Pods can be ready while users get errors | Error rate checks with automatic rollback |
| Rollback is one command | Recovery time matters more than blame | Revision history and change cause on each deploy |

---

## 3. Who Can Deploy: The Pipeline, With a Gate

The first change Siya made was removing every human's write access to the production cluster. The only identity that can change the booking API is an IAM role that GitHub Actions assumes through OIDC, which gives the job short lived credentials and means there is no long lived access key to leak.

![Production deploy flow in two rows. First row: digest from staging, given as the workflow input. Approval gate, where a second engineer approves, highlighted in yellow. OIDC role, giving short lived AWS access. Second row: staging check that refuses unknown digests. Rolling update, so no pods go down at once. Verify for 10 minutes, then the release is done, shown as the final outcome.](../images/ci-cd-production/1796025023526-830154297.png)

*Every production change passes the same gate, in the same order.*

```yaml
name: deploy-production
on:
  workflow_dispatch:
    inputs:
      image_digest:
        description: Digest that passed staging
        required: true
        type: string
permissions:
  contents: read
  id-token: write
concurrency:
  group: deploy-production
  cancel-in-progress: false
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment:
      name: production
      url: https://api.trips.example.com
    env:
      IMAGE: ghcr.io/example-org/booking-api@${{ inputs.image_digest }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-prod-deployer
          aws-region: ap-south-1
      - name: Connect to clusters
        run: |
          aws eks update-kubeconfig --name staging-mumbai --region ap-south-1 --alias staging
          aws eks update-kubeconfig --name prod-mumbai --region ap-south-1 --alias production
      - name: Refuse digests that did not pass staging
        run: |
          staged=$(kubectl --context staging -n staging get deployment booking-api \
            -o jsonpath='{.spec.template.spec.containers[0].image}')
          if [ "$staged" != "$IMAGE" ]; then
            echo "::error::$IMAGE is not what staging runs ($staged)"
            exit 1
          fi
      - name: Roll out
        run: |
          kubectl --context production -n production set image deployment/booking-api booking-api="$IMAGE"
          kubectl --context production -n production annotate deployment/booking-api \
            kubernetes.io/change-cause="$IMAGE run $GITHUB_RUN_ID" --overwrite
          kubectl --context production -n production rollout status deployment/booking-api --timeout=600s
      - name: Watch errors and roll back if needed
        env:
          PROM_URL: ${{ secrets.PROM_URL }}
        run: ./scripts/verify-release.sh production
```

*.github/workflows/deploy-production.yml*

- **environment: production:** this is where the gate lives. In the repository's Settings, under Environments, Siya added required reviewers, ticked *Prevent self review* and limited deployments to the main branch. The job pauses until someone else approves. On GitHub, required reviewers work for public repositories on every plan; private repositories need GitHub Enterprise for them.
- **id-token: write:** lets the job request an OIDC token, which `configure-aws-credentials` exchanges for temporary credentials of the deploy role.
- **The staging check:** the job reads what staging actually runs and refuses any other digest. A locally built image can never reach production again.
- **change-cause annotation:** records the exact image and run ID on each revision, so rollback never depends on memory.

---

## 4. Safe Rollout Config

The pipeline decides *what* ships. The Deployment spec decides *how* it replaces the running version. These settings are what stopped a crashing image from taking everything down.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: production
spec:
  replicas: 12
  revisionHistoryLimit: 10
  minReadySeconds: 20
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: booking-api
          image: ghcr.io/example-org/booking-api@sha256:7ab93c0f2e5d4a1b8c6e9f03d2a7b5c1e4f8a90b3d6c2e7f1a5b8d0c4e9f2a63
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: booking-api
  namespace: production
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: booking-api
```

*k8s/production/booking-api.yaml*

- **maxUnavailable: 0 and maxSurge: 25%:** Kubernetes starts up to 3 new pods first and removes an old one only after a new one is ready. A crashing image simply never becomes ready, and all 12 old pods keep serving.
- **readinessProbe:** a pod gets traffic only after `/ready` passes. Make that endpoint check real dependencies like config and the database pool, not just return 200.
- **minReadySeconds: 20:** a new pod must stay ready for 20 seconds before it counts, which catches pods that start and then crash.
- **revisionHistoryLimit: 10:** keeps the last 10 ReplicaSets, which is what makes `rollout undo` possible.
- **PodDisruptionBudget:** during node upgrades or scale downs, at most one booking pod is evicted at a time.

> **Note**
> 
> Rolling updates are the safe default. Canary and blue green releases go further by sending a small slice of traffic to the new version first, and they are worth adding once these basics are solid.

---

## 5. Verify After Every Deploy

A rollout can finish with every pod ready while users still get errors, for example when a downstream payment call fails. So the release is not done when `rollout status` says so. It is done when real traffic looks healthy.

![Verification decision from top to bottom. Rollout complete, with all 12 pods ready. Watch the 5xx ratio every minute for 10 minutes, highlighted in yellow. Then a decision: above 1 percent? If no, release done and the new version stays, shown as the final outcome. If yes, rollout undo brings the previous version back.](../images/ci-cd-production/1796025024461-713556423.png)

*Ready pods are not the finish line. Healthy traffic is.*

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="${1:-production}"
PROM="${PROM_URL:?PROM_URL is not set}"
QUERY='sum(rate(http_requests_total{job="booking-api",code=~"5.."}[2m])) / sum(rate(http_requests_total{job="booking-api"}[2m]))'
LIMIT="0.01"

for minute in $(seq 1 10); do
  sleep 60
  ratio=$(curl -sfG "${PROM}/api/v1/query" --data-urlencode "query=${QUERY}" \
    | jq -r '.data.result[0].value[1] // "0"')
  echo "minute ${minute}: 5xx ratio ${ratio}"
  if awk -v r="$ratio" -v l="$LIMIT" 'BEGIN { exit !(r > l) }'; then
    echo "5xx ratio above ${LIMIT}, rolling back"
    kubectl -n "$NS" rollout undo deployment/booking-api
    kubectl -n "$NS" rollout status deployment/booking-api --timeout=600s
    exit 1
  fi
done

echo "release healthy for 10 minutes"
```

*scripts/verify-release.sh: asks Prometheus for the share of 5xx responses every minute*

The script sends a PromQL query to the Prometheus HTTP API, pulls the value out with `jq` and compares it with 1% using `awk`, because bash cannot compare decimals. If the ratio crosses the limit, it undoes the rollout and fails the job, which pages the on call engineer. Here is a run where the new version had a bug, as it appeared in the GitHub Actions log:

```plaintext
minute 1: 5xx ratio 0.0018
minute 2: 5xx ratio 0.0312
5xx ratio above 0.01, rolling back
deployment.apps/booking-api rolled back
Waiting for deployment "booking-api" rollout to finish: 3 out of 12 new replicas have been updated...
deployment "booking-api" successfully rolled out
```

---

## 6. Rollback and Freeze Windows

#### Rolling back by hand

When the automatic check does not catch a problem, the on call engineer needs one obvious path. Because each revision carries a change cause, the history is readable:

```bash
kubectl -n production rollout history deployment/booking-api
kubectl -n production rollout undo deployment/booking-api --to-revision=42
```

```plaintext
deployment.apps/booking-api
REVISION  CHANGE-CAUSE
41        ghcr.io/example-org/booking-api@sha256:0c1d58e2a9f4b7c3d6e1a8f05b2c9d4e7a3f6b1c8d2e5a9f0b4c7d1e6a3f8b25 run 11872034411
42        ghcr.io/example-org/booking-api@sha256:7ab93c0f2e5d4a1b8c6e9f03d2a7b5c1e4f8a90b3d6c2e7f1a5b8d0c4e9f2a63 run 11880542290
43        ghcr.io/example-org/booking-api@sha256:e41f07b3c9d2a5e8f1b4c7d0a3e6f9b2c5d8a1e4f7b0c3d6a9e2f5b8c1d4a7e0 run 11893327105

deployment.apps/booking-api rolled back
```

Since humans no longer have write access, a manual rollback needs a break glass route. Siya's team keeps a separate rollback role that requires a second approver and logs every use in CloudTrail.

> 💡 **Roll back first, debug later**
> 
> During an incident, the fastest safe action is to return to the last known good version, then investigate calmly. This only works if database changes are backwards compatible: add new columns first, ship code that uses them later, and drop old ones in a separate release.

#### Freeze windows

Siya also added a simple rule: no non urgent production deploys during big sale events or after 4 PM on Fridays. The required reviewers enforce it in practice, because nobody approves a routine change during a freeze. Urgent fixes still go through the same pipeline, just with a senior approver.

---

## 7. Siya's Fix, Step by Step

1. **Remove human write access:** old kubeconfigs were revoked and only the OIDC deploy role can change production.
2. **Gate the environment:** required reviewers, no self approval and main branch only.
3. **Ship only staged digests:** the workflow refuses any image that staging is not running.
4. **Switch to RollingUpdate:** maxUnavailable 0, real readiness probes and a PodDisruptionBudget.
5. **Verify every release:** 10 minutes of 5xx checks with automatic rollback.
6. **Make rollback boring:** change cause on every revision and a written one page runbook.

Six weeks later, during a weekend sale, a release broke a seat map call for one bus operator. The verify step saw the 5xx ratio hit 3.1% in the second minute and rolled back automatically. From first error to recovery took under four minutes, and fewer than 0.5% of requests in that window failed. Nobody had to be woken up to find out which image was running before.

---

## 8. Common Myths

**✅ Pros**

- Reality: teams that deploy small changes often have fewer and shorter incidents.
- Reality: ready pods only prove the process started; user facing errors need their own check.
- Reality: a rollback is only quick if it was designed and practised before the incident.
- Reality: removing direct access makes production safer and easier to audit.

**❌ Cons**

- Myth: the safest production is one you deploy to once a month.
- Myth: if rollout status succeeds, the release is healthy.
- Myth: you can always roll back quickly when something goes wrong.
- Myth: senior engineers need direct kubectl access to production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying from a laptop | Wrong image, wrong context, no audit trail | Deploy only through the gated pipeline |
| Using the Recreate strategy for an API | All old pods stop before new ones are ready | RollingUpdate with maxUnavailable 0 |
| Readiness probe that always returns 200 | Broken pods get traffic | Check real dependencies in /ready |
| Shipping the latest tag | Nobody knows what is running | Ship the staged digest and record it |
| Destructive migrations in the same release | Rollback breaks because columns are gone | Expand first, contract in a later release |
| Ending the deploy at rollout status | User errors go unnoticed for an hour | Watch error rates and roll back automatically |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you deploy to production safely? | Gated pipeline, staged digest, rolling update, verification, rollback |
| Who should have access to production? | The pipeline role; humans through audited break glass only |
| A deploy passed but users see errors. What now? | Roll back first, then check metrics, logs and recent changes |
| How do probes affect a rollout? | Readiness gates traffic; with maxUnavailable 0, bad pods never replace good ones |
| How do you make database changes reversible? | Expand and contract, backwards compatible migrations |

#### A weak answer and a strong one

> We test well in staging, so production deploys are fine, and if something breaks we fix it quickly.

> Only our pipeline can deploy, through an OIDC role, and the production environment needs a second approver. It ships the exact digest staging runs, as a RollingUpdate with maxUnavailable 0 and real readiness probes. After rollout, a script watches the 5xx ratio for 10 minutes and runs rollout undo above 1%. That once rolled back a bad release in under four minutes during a sale.

---

## 11. Try This Today

Practise a safe rollout and rollback on your laptop in about 30 minutes, for free.

- **Create a cluster:** run `kind create cluster` and `kubectl create deployment web --image=nginx:1.27 --replicas=4`.
- **Make it safe:** run `kubectl patch deployment web -p '{"spec":{"strategy":{"rollingUpdate":{"maxUnavailable":0,"maxSurge":1}}}}'`.
- **Ship a broken image:** run `kubectl set image deployment/web nginx=nginx:does-not-exist`, then `kubectl get pods`. The four old pods keep running while the new one fails to pull.
- **Roll back:** run `kubectl rollout history deployment/web` and `kubectl rollout undo deployment/web`, then confirm all pods are on `nginx:1.27`.

---

## 12. Key Takeaways

- Production serves real users, so every change must be controlled, observable and quickly reversible.
- Only the pipeline deploys, through a gated environment and short lived OIDC credentials.
- Ship the exact digest that passed staging and record it on every revision.
- RollingUpdate with maxUnavailable 0, real readiness probes and a PDB stop a bad image from taking everything down.
- Verify real traffic after rollout and roll back first, debug later.
- Next up is **Environment Promotion**, which shows how one artifact moves from dev to staging to production with the right checks at each step.
