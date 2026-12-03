# Automated Deployment

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-automated-deployment

Yuvan was the only DevOps engineer at a cloud kitchen ordering platform in Hyderabad. The orders API served about 140 kitchens and 18,000 orders on a busy evening. Every Friday at 6 PM Yuvan ran a deploy script from a laptop that held the production kubeconfig. By Friday, about 35 merged pull requests were waiting, so every release was a big bundle.

One Friday the bundle broke menu sync. Kitchens stopped receiving new orders right at dinner time. It took 2 hours and 40 minutes to work out which of the 35 changes caused it, and roughly 1,200 orders were cancelled. The week after, Yuvan was on leave when a payment bug needed a one line fix. Nobody else had the laptop setup, so the fix waited two days. The CTO asked for one thing: any merged change should reach production on its own, safely, without depending on one person.

![Map of this topic. A black header node reads Automated Deployment and points to six parts. The core idea, a green build goes live. Automatic rollback, undo without a human. Delivery versus deployment, who presses the button. Safety nets, probes, deadlines and smoke tests. A real pipeline, GitHub Actions to EKS. Interview questions, what they really ask.](../images/ci-cd-automated-deployment/1796034045244-625739488.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Automated Deployment Actually Is

> 💡 **In one line**
> 
> Automated deployment means every change that passes the pipeline's checks is released to production by the pipeline itself, with no person clicking approve, and a failed release is detected and rolled back automatically too.

In the previous topic a human stood at the production gate. Here the gate is made of checks instead: tests, health probes, smoke tests and metrics. If they all pass, the release goes live. If any fails, the pipeline stops and puts the old version back.

This is not the same as having a script. Yuvan already had a script. What was missing was the trigger and the trust: the script ran only when a person ran it, from one laptop, with no automatic way to notice a bad release or undo it.

- **Trigger:** a merge to `main` starts the deploy, not a person.
- **Checks:** automated signals that decide whether a release is healthy.
- **Rollback:** an automatic step that restores the previous version when a check fails.
- **Small batches:** each deploy carries one or two changes, so a failure points straight at its cause.

---

## 2. Continuous Delivery or Continuous Deployment?

These two terms get mixed up in interviews all the time. The difference is one button.

|  | Continuous delivery | Continuous deployment |
|---|---|---|
| Every passing change is | Ready to release at any moment | Released to production automatically |
| Production step | A person approves or clicks deploy | The pipeline deploys on its own |
| Typical gate | Manual approval on the environment | Automated checks and rollback |
| Release frequency | Daily or weekly, by choice | Many times a day, per merge |
| Needs most | Reliable staging and a clear approver | Strong tests, health checks and monitoring |

Automated deployment is the mechanism behind continuous deployment. A team can also automate deployment to staging only and keep a human gate before production, which many regulated companies do. The skills are the same; only the last step differs.

---

## 3. How an Automated Release Flows

![Automated release flow. The first row runs from left to right. Merge to main, a small reviewed change. Tests pass, unit and integration. Image pushed, tagged with the commit SHA. Below it a yellow node: rollout and smoke test, where new pods must be ready. If healthy, a black node says live in production with no human involved. If it fails, a grey node says automatic rollback with kubectl rollout undo.](../images/ci-cd-automated-deployment/1796034047296-206844563.png)

*One merge in, one of two outcomes out: live, or rolled back without anyone waking up.*

The important part is that both outcomes are automatic. A pipeline that deploys on its own but needs a human to notice and fix a bad release is only half automated. Yuvan's goal was simple to state: a merge should end either live or rolled back within about 15 minutes, with nobody touching a keyboard.

---

## 4. A Real Pipeline: GitHub Actions to Amazon EKS

Here is the workflow Yuvan built. It runs tests, builds an image, deploys to an EKS cluster in Mumbai, waits for the rollout, runs a smoke test and undoes the release if anything after the image update fails.

```yaml
name: deploy-production

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

concurrency:
  group: production
  cancel-in-progress: false

env:
  AWS_REGION: ap-south-1
  ECR_REPO: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api
  CLUSTER: prod-mumbai

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test

  deploy:
    needs: test
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ${{ env.AWS_REGION }}
      - uses: aws-actions/amazon-ecr-login@v2
      - name: Build and push image
        run: |
          docker build -t "$ECR_REPO:$GITHUB_SHA" .
          docker push "$ECR_REPO:$GITHUB_SHA"
      - name: Point kubectl at the cluster
        run: aws eks update-kubeconfig --name "$CLUSTER" --region "$AWS_REGION"
      - name: Update the image
        id: set-image
        run: kubectl -n orders set image deployment/orders-api api="$ECR_REPO:$GITHUB_SHA"
      - name: Wait for the rollout
        run: kubectl -n orders rollout status deployment/orders-api --timeout=300s
      - name: Smoke test
        run: ./scripts/smoke.sh https://api.example.in
      - name: Roll back on failure
        if: failure() && steps.set-image.outcome == 'success'
        run: kubectl -n orders rollout undo deployment/orders-api
```

*.github/workflows/deploy.yml. A merge to main is the only trigger.*

- **id-token: write:** lets the job get short lived AWS credentials through OIDC. There are no long lived access keys stored in GitHub.
- **concurrency:** only one production deploy runs at a time. A second merge waits instead of racing the first.
- **$GITHUB_SHA tag:** every image is tagged with its commit, so production always runs a traceable, immutable build.
- **rollout status --timeout=300s:** blocks until all new pods are ready, and fails the step if they are not.
- **if: failure() && steps.set-image.outcome == 'success':** rolls back only when the image was actually changed. If the build fails earlier, there is nothing to undo, and undoing anyway would revert the last good release.

> **Note**
> 
> The `environment: production` line here has no required reviewers. It is still useful: it scopes production secrets to this job and keeps a deployment history in GitHub.

---

## 5. Safety Nets That Replace the Human

When nobody approves a release, the checks have to be good enough to catch what a person would. Yuvan layered them so that each one catches a different kind of problem.

![Safety nets in two rows. First row from left to right: tests in CI, which catch broken code. Readiness probe in yellow, where bad pods get no traffic. Progress deadline, where a stuck rollout fails. Second row: smoke test in yellow, where real endpoints must answer. Then alerts and rollback in black, the last line of defence.](../images/ci-cd-automated-deployment/1796034048355-598654276.png)

*Each layer catches what the one before it missed.*

#### Readiness probes and a progress deadline

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  replicas: 6
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 180
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:4e1c9a7
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 5
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*maxUnavailable: 0 keeps all six old pods serving until each new pod is ready. progressDeadlineSeconds: 180 marks the rollout as failed if it stalls.*

If a new pod never passes `/healthz`, Kubernetes never sends it traffic, and the old pods keep serving. That one probe turns many bad releases into a non event for users. The next topic covers how this rolling update works step by step.

#### A smoke test against real endpoints

```bash
#!/usr/bin/env bash
set -euo pipefail

base_url="$1"

for path in /healthz /v1/menu/ping; do
  for attempt in 1 2 3 4 5; do
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${base_url}${path}" || true)
    if [ "$code" = "200" ]; then
      echo "ok ${path}"
      break
    fi
    if [ "$attempt" -eq 5 ]; then
      echo "fail ${path} returned ${code}" >&2
      exit 1
    fi
    sleep 6
  done
done
```

*scripts/smoke.sh retries each endpoint up to five times, six seconds apart, and fails the job if one never returns 200.*

---

## 6. What a Good and a Bad Release Look Like

On a normal merge, the rollout step prints this in the Actions log. These lines come from kubectl against the EKS cluster; your counts will differ.

```plaintext
Waiting for deployment "orders-api" rollout to finish: 1 out of 6 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 3 out of 6 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 5 out of 6 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 1 old replicas are pending termination...
deployment "orders-api" successfully rolled out
```

When a release is broken, the new pod never becomes ready. After 180 seconds Kubernetes gives up on progress, the step fails and the rollback step runs:

```plaintext
Waiting for deployment "orders-api" rollout to finish: 1 out of 6 new replicas have been updated...
error: deployment "orders-api" exceeded its progress deadline
Error: Process completed with exit code 1.
deployment.apps/orders-api rolled back
```

Because `maxUnavailable` was 0, the six old pods were serving the whole time. Users never saw the broken version.

---

## 7. Yuvan's Platform, Three Months Later

Moving from Friday bundles to automated deploys did not happen in one day. Yuvan did it in this order:

1. **Tests first:** raised integration test coverage on the order and menu paths, and made the suite finish in under 6 minutes.
2. **Probes:** added a real `/healthz` that checks the database and the menu cache, not just that the process is up.
3. **Staging on autopilot:** ran automated deploys to staging for two weeks to build trust.
4. **Rollback drill:** pushed a deliberately broken image to staging and watched the pipeline undo it.
5. **Production:** removed the Friday release and let every merge deploy itself.
6. **Feature flags:** half finished features ship switched off, so code can merge daily without users seeing it.

Three months later the team averaged 11 production deploys a day, each carrying one or two changes. In week nine a release with a bad database connection string reached production. Its first pod never became ready, the progress deadline passed, and the pipeline rolled back in about 4 minutes. Not one order failed, and the developer saw the red run and fixed it before lunch. Yuvan took a full week of leave and nobody needed the laptop.

> 💡 **Why small batches matter**
> 
> When a deploy carries one change, a failure has one suspect. When it carries 35, finding the cause takes hours. Automated deployment is safer partly because it makes releases small enough to be boring.

---

## 8. Common Myths

**✅ Pros**

- Reality: teams that deploy often usually have fewer and smaller failures.
- Reality: the checks still run on every change, they just run faster than a human.
- Reality: feature flags let unfinished work merge safely while staying hidden.
- Reality: start with staging, then production, once the safety nets are proven.

**❌ Cons**

- Myth: deploying many times a day must be risky.
- Myth: removing manual approval means removing quality control.
- Myth: you can only deploy features that are fully finished.
- Myth: automated deployment is all or nothing from day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Automating with weak tests | Bugs reach production faster than before | Build test coverage on critical paths first |
| No readiness probe | Traffic hits pods that are not ready | Add a probe that checks real dependencies |
| Rolling back on any failure | A failed build reverts the last good release | Undo only after the image was changed |
| Using the latest tag | Nobody knows which build is live | Tag images with the commit SHA |
| Long lived cloud keys in CI | A leaked key gives lasting access | Use OIDC with a scoped IAM role |
| Big batched merges | Failures are hard to trace | Merge small changes, hide work behind flags |

---

## 10. Interview Questions on This Topic

Expect these in most CI/CD and SRE interviews, often with a follow up about how you would roll back.

| Question | What a strong answer includes |
|---|---|
| Continuous delivery vs continuous deployment? | Delivery keeps a human release step; deployment releases every passing change |
| What do you need before automating production deploys? | Good tests, readiness probes, monitoring, automatic rollback, small changes |
| How does your pipeline detect a bad release? | Rollout status with a deadline, smoke tests, error rate alerts |
| How do you roll back? | kubectl rollout undo or redeploying the previous SHA, triggered automatically |
| How do you handle unfinished features? | Feature flags, so code ships switched off |

#### A weak answer and a strong one

> Automated deployment means the pipeline deploys the code automatically after the build.

> Every merge to main runs tests, builds an image tagged with the commit SHA and rolls it out to EKS with maxUnavailable zero and a readiness probe. The pipeline waits on rollout status with a timeout, runs a smoke test and calls rollout undo if either fails. In my last team that took us from one risky weekly release to about ten small deploys a day, and a broken config rolled itself back in four minutes with no user impact.

The strong answer explains the checks, the rollback and the result. Interviewers want to hear how failure is handled, not just how success happens.

---

## 11. Try This Today

You can practise the whole loop for free with kind, which runs Kubernetes inside Docker on your laptop.

- **Create a cluster:** `kind create cluster --name lab`, then `kubectl create namespace orders`.
- **Deploy:** apply the Deployment from section 5 with the image changed to `nginx:1.27`, the probe path changed to `/` and both ports changed to 80.
- **Break it:** run `kubectl set image deployment/orders-api api=nginx:does-not-exist -n orders` and watch `kubectl rollout status` fail after the deadline.
- **Recover:** run `kubectl rollout undo deployment/orders-api -n orders` and confirm the old pods never stopped serving.
- **Automate:** put the same commands in a GitHub Actions workflow on a public repo using a kind action, and make the undo step conditional like section 4.

---

## 12. Key Takeaways

- Automated deployment releases every change that passes the checks, with no human gate.
- Both outcomes must be automatic: live when healthy, rolled back when not.
- Readiness probes, a progress deadline and a smoke test do the job a human approver used to do.
- Roll back only when the deploy actually changed something, or you may revert a good release.
- Small, frequent deploys are easier to trust and much easier to debug than weekly bundles.
- Next up is **Rolling Deployment**, which explains exactly how Kubernetes swaps old pods for new ones in batches and how maxSurge and maxUnavailable shape that swap.
