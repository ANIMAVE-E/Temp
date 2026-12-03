# Rollback Ready

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-rollback-ready

Rudra was a platform engineer at an online pharmacy in Pune. The checkout service ran as six pods on Amazon EKS, and on a Friday at 9 PM the team shipped release 4.2.0. Within four minutes the error rate on checkout jumped to 18%. Nobody panicked at first. Everyone knew the plan: run `kubectl rollout undo` and look at the bug on Monday.

The undo ran, and things got worse. Release 4.2.0 had shipped a database migration that renamed the `delivery_slot` column to `slot_id`. The old pods came up, queried a column that no longer existed and crashed. Then Rudra tried to pin the image from two releases back and found that an Amazon ECR lifecycle rule, set to keep only the last 5 images, had already deleted it, because CI pushed an image for every pull request commit. Checkout was down for 52 minutes. About 1,900 orders failed, close to ₹9 lakh of business on a weekend night. The team had a rollback command. It did not have a rollback that worked.

![Map of this topic. At the top is Rollback Ready. Below it are six parts: the idea, plan the way back first. Why rollbacks fail, lost images and one way schemas. Last good version, with kubectl rollout undo and helm rollback. Database changes, expand and then contract. Automatic rollback, a smoke test and then revert. And interview questions, what they really ask.](../images/ci-cd-rollback-ready/1796025374746-588215593.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Rollback Ready Means

> 💡 **In one line**
> 
> A team is rollback ready when, before every deployment starts, the previous working version is still available, the data it needs is still compatible, and a tested, ideally automatic, way to return to it exists.

A rollback is not a single command. It is a promise that three things are true at the same moment: the old artefact still exists, the old code can still run against today's database and config, and someone or something knows how to switch back fast. Rudra's team had only the third one, and even that was untested.

Rollback ready is a habit you keep on every release, not a feature you set up once. The rest of this lesson turns each of those three promises into something you can check inside the pipeline.

---

## 2. Why Rollbacks Fail Exactly When You Need Them

Post incident reviews from many teams keep finding the same handful of causes. None of them are exotic.

| Cause | What happens during the incident | How to prevent it |
|---|---|---|
| Old image deleted | Registry cleanup removed the last good tag | Keep enough images and tag them by commit SHA |
| One way database change | Old code crashes on a renamed or dropped column | Expand and contract migrations across releases |
| Config changed outside the release | Undo restores old pods but keeps the new ConfigMap | Version config with the release (Helm, hashed ConfigMaps) |
| Mutable tags like latest | Nobody knows which image was running before | Deploy immutable tags and record the running one |
| Rollback never practised | Permissions, scripts or runbooks are broken | Run a rollback drill on staging every month |

---

## 3. Keep the Last Good Version One Command Away

Kubernetes already keeps old ReplicaSets so you can go back. The setting is `revisionHistoryLimit`, and its default is 10. Pair it with immutable image tags and a `change-cause` annotation so the history tells you what each revision was.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: prod
  annotations:
    kubernetes.io/change-cause: "release 4.2.0 sha 9f3c2e1"
spec:
  replicas: 6
  revisionHistoryLimit: 10
  selector:
    matchLabels:
      app: checkout
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 2
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout:9f3c2e1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
```

*The image tag is a commit SHA, never latest. maxUnavailable: 0 keeps old pods serving until new ones pass the readiness probe.*

#### Look at the history, then go back

```bash
kubectl -n prod rollout history deploy/checkout
kubectl -n prod rollout undo deploy/checkout --to-revision=14
kubectl -n prod rollout status deploy/checkout --timeout=5m
```

*Without --to-revision, undo goes to the previous revision.*

On an EKS 1.33 cluster the output looks like this; your revision numbers will differ.

```plaintext
deployment.apps/checkout
REVISION  CHANGE-CAUSE
13        release 4.1.2 sha 7c19e4a
14        release 4.1.3 sha a41d7b0
15        release 4.2.0 sha 9f3c2e1

deployment.apps/checkout rolled back
Waiting for deployment "checkout" rollout to finish: 2 of 6 updated replicas are available...
Waiting for deployment "checkout" rollout to finish: 4 of 6 updated replicas are available...
deployment "checkout" successfully rolled out
```

After the undo, revision 14 disappears from the list and comes back as revision 16. Kubernetes does not rewind history; it rolls forward to an old pod template. Also note what undo does *not* touch: ConfigMaps, Secrets, Services and the database. It only swaps the pod template.

#### If you deploy with Helm

```bash
helm history checkout -n prod --max 2
helm rollback checkout 5 -n prod --wait --timeout 5m
```

```plaintext
REVISION	UPDATED                 	STATUS    	CHART         	APP VERSION	DESCRIPTION
5       	Mon Nov 23 18:02:11 2026	superseded	checkout-1.8.0	4.1.3      	Upgrade complete
6       	Fri Nov 27 21:02:40 2026	deployed  	checkout-1.9.0	4.2.0      	Upgrade complete
Rollback was a success! Happy Helming!
```

Helm rolls back every resource in the release, including ConfigMaps it manages, which makes it safer than a plain pod template undo when config changed too.

#### Make sure the image still exists

Rudra's second problem was the registry. This Amazon ECR lifecycle policy expires untagged layers after a week but keeps the last 30 images, enough for several weeks of releases.

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Expire untagged images after 7 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 2,
      "description": "Keep the last 30 images",
      "selection": {
        "tagStatus": "any",
        "countType": "imageCountMoreThan",
        "countNumber": 30
      },
      "action": { "type": "expire" }
    }
  ]
}
```

*A rule with tagStatus any must have the highest rulePriority number. Push pull request images to a separate repository so they do not eat the release slots.*

---

## 4. Database Changes: Expand and Contract

Code rolls back in seconds. Data does not. If release N changes the schema in a way release N minus 1 cannot read, your rollback is already broken before you deploy. The fix is to split every breaking change across releases so each release works with both the old and the new shape.

![Expand and contract across releases. First row: release N expands, adding the slot_id column and writing to both columns, highlighted in yellow. Then a backfill copies old rows across. Then release N plus 1 reads from slot_id. Second row: release N plus 2 contracts by dropping delivery_slot. The final outcome is that every step is reversible, so a code rollback stays safe.](../images/ci-cd-rollback-ready/1796025376272-286242571.png)

*Rudra's rename, done in three small reversible steps instead of one risky one.*

| Release | Database change | Code behaviour | Safe to roll back to the previous release? |
|---|---|---|---|
| 4.2.0 (expand) | Add nullable slot_id column | Writes both columns, reads delivery_slot | Yes, the old code ignores the new column |
| Between releases | Backfill slot_id from delivery_slot | No code change | Yes, nothing reads it yet |
| 4.3.0 | None | Writes both, reads slot_id | Yes, 4.2.0 still has its column |
| 4.4.0 (contract) | Drop delivery_slot | Uses only slot_id | Yes, 4.3.0 already reads slot_id |

```bash
psql "$DATABASE_URL" -c 'ALTER TABLE orders ADD COLUMN slot_id integer;'
```

*Adding a nullable column is cheap and backward compatible on PostgreSQL. A rename or drop is never part of the same release that first needs the change.*

> **Note**
> 
> Tools like Flyway and Liquibase run migrations in order, but they do not make a destructive change safe. Free Flyway versions do not include undo migrations, and an undo cannot bring back dropped data anyway. Compatibility across two releases is what keeps you safe.

---

## 5. Automatic Rollback in the Pipeline

The fastest rollback is the one nobody has to type. The idea is simple: record what is running, deploy, check, and redeploy the recorded image if any check fails.

![Pipeline flow from top to bottom. Record the running image, checkout:a41d7b0. Deploy the new image, checkout:9f3c2e1. Then a yellow decision: do the rollout and smoke test pass within 5 minutes? If yes, keep the release and the pipeline goes green, shown in black. If no, redeploy the recorded image so the service is back on a41d7b0, then alert the team so they can fix forward calmly.](../images/ci-cd-rollback-ready/1796025375577-397971725.png)

*The pipeline remembers the last good image before it changes anything.*

```yaml
name: deploy-checkout

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

concurrency:
  group: deploy-prod
  cancel-in-progress: false

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-deploy-prod
          aws-region: ap-south-1
      - run: aws eks update-kubeconfig --name shop-prod --region ap-south-1
      - name: Record the running image
        id: before
        run: |
          image=$(kubectl -n prod get deploy/checkout -o jsonpath='{.spec.template.spec.containers[0].image}')
          echo "image=$image" >> "$GITHUB_OUTPUT"
      - name: Deploy the new image
        run: |
          kubectl -n prod set image deploy/checkout checkout=123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout:${{ github.sha }}
          kubectl -n prod rollout status deploy/checkout --timeout=5m
      - name: Smoke test
        run: ./scripts/smoke-test.sh https://shop.example.in/api/checkout/health
      - name: Roll back to the recorded image
        if: failure() && steps.before.outputs.image != ''
        run: |
          kubectl -n prod set image deploy/checkout checkout=${{ steps.before.outputs.image }}
          kubectl -n prod rollout status deploy/checkout --timeout=5m
```

*.github/workflows/deploy.yml for GitHub Actions*

- **Record the running image:** the job reads the current image from the cluster before touching anything, so it knows exactly where to return.
- **rollout status --timeout=5m:** fails the step if new pods never become ready, which also triggers the rollback.
- **if: failure() && steps.before.outputs.image != '':** rolls back only when something failed after the image was recorded. A plain `rollout undo` here would be risky: if the AWS login failed, undo would revert the previous, healthy release.
- **concurrency:** stops two production deploys from racing and recording each other's half finished image.

The smoke test is a small script that retries a few times before giving up.

```bash
#!/usr/bin/env bash
set -euo pipefail

url="$1"
for attempt in 1 2 3 4 5; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$url" || true)
  if [ "$code" = "200" ]; then
    echo "smoke test passed on attempt $attempt"
    exit 0
  fi
  echo "attempt $attempt got HTTP $code, retrying in 10s"
  sleep 10
done
echo "smoke test failed after 5 attempts"
exit 1
```

*scripts/smoke-test.sh*

```plaintext
attempt 1 got HTTP 503, retrying in 10s
attempt 2 got HTTP 503, retrying in 10s
attempt 3 got HTTP 503, retrying in 10s
attempt 4 got HTTP 503, retrying in 10s
attempt 5 got HTTP 503, retrying in 10s
smoke test failed after 5 attempts
Error: Process completed with exit code 1.
```

That is what a failed release looks like in the job log. The next step then sets the recorded image back and waits for the rollout to finish.

---

## 6. Rollback Options Compared

| Method | What it reverts | Typical time | Watch out for |
|---|---|---|---|
| kubectl rollout undo | Pod template only | 1 to 3 minutes | Config and data stay on the new version |
| helm rollback | All resources in the release | 1 to 3 minutes | Hooks and CRDs may need care |
| Redeploy the previous SHA through the pipeline | Whatever the pipeline deploys | 5 to 15 minutes | Needs the old image to still exist |
| Revert the Git commit (GitOps with Argo CD or Flux) | Everything in the repo | A few minutes after sync | Git becomes the true record of the rollback |
| Turn off a feature flag | Only the new behaviour | Seconds | The flag must exist before the release |
| Switch traffic back (blue green) | The whole environment | Seconds | The old environment must still be running |

Mature teams combine them: new risky features ship behind a flag, the deploy itself has an automatic rollback, and Git stays the record of what is live.

---

## 7. Rudra's Release, Replayed Properly

Three weeks after the outage the team shipped release 4.3.0, which had a bug in the new slot lookup. This time the plan was written down and tested.

1. **Before the release:** the team checks that the last 30 images exist in ECR and that the migration in 4.3.0 is additive only.
2. **Record:** the pipeline stores `checkout:a41d7b0` as the running image.
3. **Deploy:** six new pods roll out one surge at a time and pass readiness.
4. **Check:** the smoke test hits the checkout health endpoint and gets HTTP 503 five times.
5. **Revert:** the rollback step sets the recorded image and the rollout finishes 2 minutes and 10 seconds after the first failed check.
6. **Follow up:** Slack gets the failure alert, and the team fixes the bug on Monday morning with no customer impact.

> 💡 **What changed**
> 
> The command was the same kind of rollback the team tried on that Friday night. What changed was that the old image was kept, the schema was still compatible with the old code, and the pipeline had practised the way back on staging every month.

The team also added a monthly drill: deploy a deliberately broken build to staging, let the pipeline roll it back, and time it. The first drill took 9 minutes because the staging role lacked a permission. That was the cheapest possible place to find it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes keeps old ReplicaSets, but only the pod template comes back on undo.
- Reality: a rollback is only as good as the schema compatibility behind it.
- Reality: an untested rollback should be treated as no rollback at all.
- Reality: fixing forward is fine once users are safe, and rolling back first usually gets them safe sooner.

**❌ Cons**

- Myth: Kubernetes makes every rollback automatic and complete.
- Myth: database migrations can always be undone with a down script.
- Myth: if the deploy command works, the rollback command will too.
- Myth: good teams never roll back; they always fix forward.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | No record of what ran before | Tag images with the commit SHA |
| Renaming a column in one release | Old code crashes after rollback | Expand, backfill, then contract over three releases |
| Aggressive registry cleanup | The rollback image is gone | Keep 30 or more release images |
| Blind rollout undo in CI | A failed login step reverts a healthy release | Redeploy the image recorded at the start |
| Never practising | Broken permissions found during an outage | Run a monthly rollback drill on staging |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you roll back a Kubernetes deployment? | rollout history, rollout undo with --to-revision, revisionHistoryLimit, and what undo does not revert |
| How do you keep database changes rollback safe? | Expand and contract, backward compatible migrations, never a destructive change in the same release |
| How would you automate rollbacks? | Record the running version, rollout status with a timeout, smoke tests, conditional rollback step |
| Rollback or fix forward? | Restore users first, usually by rollback or flag, then fix forward without pressure |
| How do you know a rollback works? | Regular drills on staging, timed, with gaps fixed |

#### A weak answer and a strong one

> If a deployment fails, I just run kubectl rollout undo and it goes back to the old version.

> Before a release I make sure three things hold: the previous image still exists with an immutable tag, the schema change is additive so the old code still runs, and the pipeline records the running image. If rollout status or the smoke test fails, the pipeline redeploys that recorded image. I also remember that undo only reverts the pod template, so config goes through Helm. We drill this on staging monthly, and the last drill took about two minutes.

The strong answer shows the candidate knows rollbacks fail on data and artefacts, not on commands, and it ends with a measured result.

---

## 11. Try This Today

You need Docker and kind, both free, and about 20 minutes.

- **Create a cluster:** `kind create cluster --name rb`.
- **Deploy version one:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Ship a broken release:** `kubectl set image deploy/web nginx=nginx:does-not-exist`, then run `kubectl rollout status deploy/web --timeout=60s` and watch it fail.
- **Roll back:** `kubectl rollout history deploy/web`, then `kubectl rollout undo deploy/web`, and confirm with `kubectl get pods`.
- **Notice the renumbering:** run history again and see that revision 1 has become revision 3.
- **Clean up:** `kind delete cluster --name rb`.

---

## 12. Key Takeaways

- Rollback ready means the old artefact exists, the data is still compatible and the way back is tested.
- Tag images by commit SHA and keep enough of them in the registry to cover several releases.
- kubectl rollout undo reverts only the pod template; Helm rollback reverts the whole release.
- Split breaking schema changes into expand, backfill and contract so every release can roll back.
- Let the pipeline record the running image and redeploy it when the rollout or smoke test fails.
- Next up is **Environment Isolation**, which shows how separate accounts, clusters and credentials stop a staging mistake from ever reaching production.
