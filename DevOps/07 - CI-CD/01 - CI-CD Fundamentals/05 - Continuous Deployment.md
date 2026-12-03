# Continuous Deployment

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-continuous-deployment

Esha was a platform engineer at a quick commerce startup in Bengaluru that delivered groceries in about 15 minutes. The company shipped code the way many Indian startups did in their early years: a release train every Thursday night. Around 50 merged changes from the week went out together in a three hour window, with four engineers on a call and the CTO watching Slack.

One Thursday the release included 52 changes. Twenty minutes after it went live, the coupon service started applying the ₹150 first order discount to every order, not just first orders. It took 50 minutes to work out which of the 52 changes caused it, because they had all landed at once. By the time the whole release was rolled back, the company had given away about ₹4.5 lakh in wrong discounts, and 51 perfectly good changes had been pulled back along with the bad one.

In the postmortem Esha said something that surprised the room: the problem was not that the team deployed too often. It was that they deployed too rarely, so every release was huge and every rollback was blunt.

![Map of this topic. A black header node, Continuous Deployment, points to six parts. The idea, a green merge goes live. Delivery vs deploy, who clicks release. Needed first, tests, alerts and rollback. A real pipeline, GitHub Actions to EKS. Safe rollouts, probes, canary and flags. Interview questions, what they really ask.](../images/ci-cd-continuous-deployment/1796034480752-903596414.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Continuous Deployment Is

> 💡 **In one line**
> 
> Continuous Deployment is the practice where every change that passes the automated pipeline is released to production automatically, with no human approval step, so code reaches users minutes after it is merged.

It is the last step of a chain. **Continuous Integration** builds and tests every change. **Continuous Delivery** keeps every passing build ready to release, and a person decides when. **Continuous Deployment** removes that last manual decision: if the pipeline is green, the change goes live.

That sounds risky, and done carelessly it is. Done properly, it is safer than a weekly release, because each deployment carries one or two small changes. When something breaks, you know exactly which change did it, and rolling back affects nothing else.

> Small changes, shipped often, fail small.

---

## 2. Delivery vs Deployment

Both are called CD, which confuses beginners and sometimes interviewers too. The difference is one question: who presses the button for production?

|  | Continuous Integration | Continuous Delivery | Continuous Deployment |
|---|---|---|---|
| What is automated | Build and test on every change | Build, test and deploy up to a production ready stage | Everything, including the production deploy |
| Production release | Not covered | A person approves it | Automatic when the pipeline is green |
| Typical release rate | Not about releases | Daily to weekly, on demand | Many times a day |
| Good fit | Every team | Banks, healthcare, regulated releases | Web apps and APIs with strong tests and monitoring |
| Main risk | A green build with weak tests | Approvals pile up into big batches | Weak tests or monitoring let bugs straight through |

Many mature teams use both: continuous deployment for web services and continuous delivery with an approval for, say, payment ledger changes that auditors care about.

---

## 3. What You Need Before Turning It On

Continuous deployment is the reward for getting several other things right. Switch it on too early and you simply ship bugs faster.

- **A test suite you trust:** unit and integration tests that catch real breakages, run on every change, and rarely fail for no reason.
- **Small changes on main:** trunk based development with short branches, so each deploy is one or two pull requests.
- **Zero downtime deploys:** rolling or canary updates with health checks, so users never see a gap.
- **Monitoring and alerts:** error rate, latency and business signals such as orders per minute, watched right after each deploy.
- **Automatic rollback:** if health checks or metrics go bad, the pipeline undoes the change without waiting for a person.
- **Backward compatible database changes:** add new columns first, deploy code that uses them, and only later remove old ones. This is often called expand and contract.
- **Feature flags:** so unfinished features can be deployed switched off.

> **Note**
> 
> Deploying is not the same as releasing. With feature flags, code can be live in production but switched off, and product teams turn it on for 1%, then 10%, then everyone. Continuous deployment ships code; flags decide who sees the feature.

---

## 4. The Pipeline From Merge to Production

Here is the path Esha built for the coupon service, which ran on Amazon EKS in the Mumbai region.

![Continuous deployment pipeline in two rows. First row, left to right: merge one small change to main, test and build with the same checks as CI, highlighted in yellow, then push the image to the registry tagged with the commit SHA. An arrow goes down to the second row: a rolling update creates new pods on EKS, health checks either pass or trigger an automatic undo, highlighted in yellow, and the change is live for users with no human approval, shown in black.](../images/ci-cd-continuous-deployment/1796034481469-601210581.png)

*No person sits between a green merge and production. Health checks and automatic rollback take that role.*

- The image is tagged with the Git commit SHA, never `latest`, so you always know exactly what is running.
- Only one production deploy runs at a time, so two merges a minute apart do not fight each other.
- The pipeline waits for the rollout to finish and fails loudly if it does not.

---

## 5. A Real Pipeline in GitHub Actions

This is the workflow Esha wrote. It runs on every push to main, tests the code, builds and pushes an image to Amazon ECR, and rolls it out to EKS. It logs in to AWS with OpenID Connect, so no long lived access keys are stored in GitHub.

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

concurrency:
  group: deploy-production
  cancel-in-progress: false

env:
  AWS_REGION: ap-south-1
  ECR_REPO: coupon-service
  CLUSTER: prod-mumbai

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm test

  deploy:
    needs: test
    runs-on: ubuntu-latest
    environment: production
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ${{ env.AWS_REGION }}
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - name: Build and push image
        env:
          IMAGE: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPO }}:${{ github.sha }}
        run: |
          docker build -t "$IMAGE" .
          docker push "$IMAGE"
      - name: Roll out to EKS
        env:
          IMAGE: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPO }}:${{ github.sha }}
        run: |
          aws eks update-kubeconfig --name "$CLUSTER" --region "$AWS_REGION"
          kubectl -n coupons set image deployment/coupon-service app="$IMAGE"
          if ! kubectl -n coupons rollout status deployment/coupon-service --timeout=300s; then
            kubectl -n coupons rollout undo deployment/coupon-service
            exit 1
          fi
```

*.github/workflows/deploy.yml*

- **permissions: id-token: write:** lets the job request an OIDC token that AWS trades for short lived credentials of the `github-deploy` role.
- **concurrency with cancel-in-progress: false:** queues deploys one after another instead of cancelling one halfway through.
- **environment: production:** gives the job its own secrets and a deployment history in GitHub. It has no required reviewers, and that missing approval is exactly what makes this continuous deployment.
- **needs: test:** the deploy job never starts unless the tests passed.
- **rollout status, then rollout undo:** wait up to five minutes for healthy pods. If they never become ready, put the previous version back and fail the run so the author gets notified.

A healthy run prints this in the Roll out to EKS step; your pod counts will differ.

```plaintext
Updated context arn:aws:eks:ap-south-1:123456789012:cluster/prod-mumbai in /home/runner/.kube/config
deployment.apps/coupon-service image updated
Waiting for deployment "coupon-service" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "coupon-service" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "coupon-service" rollout to finish: 1 old replicas are pending termination...
deployment "coupon-service" successfully rolled out
```

---

## 6. Making Every Deploy Safe

The pipeline is only as safe as the Deployment it updates. Two settings matter most: a readiness probe, so traffic reaches a new pod only when it is truly ready, and `maxUnavailable: 0`, so old pods stay up until new ones pass.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: coupon-service
  namespace: coupons
spec:
  replicas: 6
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app: coupon-service
  template:
    metadata:
      labels:
        app: coupon-service
    spec:
      containers:
        - name: app
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/coupon-service:3f9c2ab
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*deployment.yaml: the container name app matches the name used in kubectl set image.*

A rolling update catches pods that crash or never become ready. It does not catch a pod that is healthy but wrong, like a coupon service that happily applies the wrong discount. For that you need a **canary**: send a small share of real traffic to the new version and watch business and error metrics before going further.

![Canary release decision, top to bottom. The new version gets 10% of traffic while 90% stays on the old version. Watch for 5 minutes, highlighted in yellow, checking error rate and p99 latency. A decision, healthy? If yes, promote to 100%, shown in black, and old pods are removed. If no, automatic rollback, and the author gets an alert.](../images/ci-cd-continuous-deployment/1796034482226-979212703.png)

*A canary limits how many users a bad change can reach before the pipeline stops it.*

| Tool | Where it fits | How it rolls out |
|---|---|---|
| Kubernetes Deployment | Any cluster | Rolling update with readiness probes |
| Argo Rollouts | Kubernetes | Canary and blue green steps, with automatic analysis of metrics |
| Flagger | Kubernetes with a service mesh or ingress | Canary driven by Prometheus metrics |
| AWS CodeDeploy | EC2, ECS and Lambda | Canary, linear and all at once, with CloudWatch alarm rollback |
| Amazon ECS | ECS services | Rolling update with a deployment circuit breaker that can roll back |

---

## 7. Esha's Release, Replayed Properly

Esha moved the team over in six weeks, one service at a time, starting with the coupon service because it had hurt the most.

1. **Shrink the batches:** the team agreed to merge small pull requests to main every day, behind feature flags where needed.
2. **Fix the tests:** added tests for every coupon rule, including first order only, and removed seven flaky tests that everyone had learned to ignore.
3. **Automate the deploy:** the workflow above went live, with OIDC and commit SHA tags.
4. **Make rollouts safe:** added readiness probes and `maxUnavailable: 0` to every Deployment.
5. **Add a canary:** moved the coupon service to Argo Rollouts with a 10% step and an analysis on error rate and discount per order.
6. **Watch the numbers:** tracked the four DORA metrics: deployment frequency, lead time for changes, change failure rate and recovery time after a failed deployment.

Two months later the team was deploying 9 to 14 times a day, each deploy carrying one or two changes, about 18 minutes from merge to production. Then a familiar bug came back: a change made a festival coupon stack with the first order discount. The canary saw average discount per order jump within three minutes and rolled back automatically. Only 10% of traffic saw it, for four minutes. The cost was about ₹6,000 instead of ₹4.5 lakh, and every other change that day stayed live.

> 💡 **What changed**
> 
> The team did not slow down to stay safe. They sped up, making each change so small and so well watched that a bad one was caught on a slice of traffic and undone by the pipeline before most users ever saw it.

---

## 8. Common Myths

**✅ Pros**

- Reality: small frequent deploys fail smaller and are easier to roll back than weekly batches.
- Reality: health checks, canaries and automatic rollback replace the manual approval, not good judgement.
- Reality: feature flags let you deploy code that users cannot see yet.
- Reality: regulated parts of a system can keep an approval step while the rest deploys continuously.

**❌ Cons**

- Myth: deploying many times a day must be riskier than once a week.
- Myth: no approval step means nobody is checking anything.
- Myth: every deployed change is immediately visible to every user.
- Myth: it is all or nothing for the whole company.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning it on with weak or flaky tests | Bugs reach production faster than before | Build a test suite the team trusts first |
| Tagging images as latest | Nobody knows which commit is live or how to roll back | Tag every image with the commit SHA |
| No readiness probe | Traffic hits pods that are still starting up | Add a readiness probe and set maxUnavailable to 0 |
| Dropping a database column in the same deploy | Old pods still running crash during the rollout | Expand first, deploy, then contract in a later change |
| Watching only pod health | Healthy but wrong code goes to every user | Canary on error rate and business metrics too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Continuous delivery vs continuous deployment? | Delivery keeps builds releasable with a manual approval; deployment releases automatically when green |
| What do you need before continuous deployment? | Trusted tests, small changes, monitoring, zero downtime rollouts, automatic rollback, flags |
| How do you roll back automatically? | Rollout status with undo, canary analysis, or CloudWatch alarm rollback in CodeDeploy |
| How do you handle database changes? | Backward compatible expand and contract migrations across separate deploys |
| How do you measure if it is working? | DORA metrics: deployment frequency, lead time, change failure rate, recovery time |

#### A weak answer and a strong one

> Continuous deployment means we deploy to production using Jenkins whenever we want.

> Continuous deployment means every change that passes the pipeline goes to production with no manual approval. It only works with trusted tests, small changes, readiness probes and automatic rollback. In my last team we replaced a weekly 50 change release with 10 or more small deploys a day on EKS, and a 10% canary caught a coupon bug in four minutes instead of costing lakhs.

The strong answer defines the term precisely, names the safety nets, and proves it with a real before and after.

---

## 11. Try This Today

Practise continuous deployment for free with GitHub Actions and GitHub Pages.

- **Create a site:** make a public repository with a single `index.html` and a tiny test, for example a script that fails if the page has no title.
- **Add a deploy workflow:** use the official `actions/upload-pages-artifact` and `actions/deploy-pages` actions in a job that `needs` the test job, triggered on push to main.
- **Ship small changes:** push five tiny changes and watch each one go live within a minute or two, with no button to press.
- **Break it on purpose:** remove the title and push. The test fails, the deploy job never runs, and the live site stays on the last good version.

---

## 12. Key Takeaways

- Continuous deployment releases every green change to production automatically, with no manual approval.
- Continuous delivery stops one step earlier, with a person deciding when to release.
- It is safe only with trusted tests, small changes, health checks, monitoring and automatic rollback.
- Tag images with the commit SHA, use readiness probes, and add canaries to catch healthy but wrong code.
- Feature flags separate deploying code from releasing features to users.
- Next up is **Why CI/CD?**, which looks at the business case: what teams gain in speed, quality and cost when the whole pipeline is automated.
