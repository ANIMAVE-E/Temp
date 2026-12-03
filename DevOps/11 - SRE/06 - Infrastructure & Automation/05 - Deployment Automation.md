# Deployment Automation

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-deployment-automation

Rohan was an SRE at a food delivery startup in Pune. Every Thursday at 11 PM, two engineers released the week's changes to the checkout service by following a 23 step runbook on Confluence. Build the image on a laptop, push it, edit the image tag in a YAML file, run `kubectl apply`, then stare at Grafana for half an hour. A normal release took 90 minutes and nobody enjoyed it.

One Thursday in October, the person on release duty was tired and pushed an image built from a stale local branch. Nothing looked wrong at midnight because traffic was low. At 8 PM on Friday, during the dinner rush, the old code hit a payment API version that the provider had switched off. Checkout returned errors for 38 minutes, about 4,100 orders failed and the company lost close to ₹9 lakh in refunds and coupons. The postmortem had one clear line: the release process depended on a human doing 23 things right, late at night, every single week. Rohan was asked to fix the process, not the person.

![Map of this topic. A black header node reads Deployment Automation and points to six parts. What it means, no human copy pasting. Why SRE cares, changes cause most outages. The pipeline, merge to production. Canary steps, Argo Rollouts in practice. Automated rollback, metrics decide, not eyes. And interview questions, what they really ask.](../images/sre-deployment-automation/1796025206847-719643186.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment Automation Actually Is

> 💡 **In one line**
> 
> Deployment automation means every release to production runs through the same scripted, versioned pipeline, which builds a known artifact, ships it in small steps, checks real health signals and rolls back on its own, so no human has to type commands on a production system.

The key word is *every*. A pipeline that people bypass on busy days is not automation, it is a suggestion. In an automated setup the only way to change production is to merge code, and the pipeline does the rest the same way at 3 PM on a Tuesday and at 11 PM on a Thursday.

- **Artifact:** the exact thing you deploy, usually a container image tagged with the git commit SHA. It is built once and promoted, never rebuilt per environment.
- **Pipeline:** the scripted steps from merge to production, stored in the same repository as the code, for example a GitHub Actions or GitLab CI file.
- **Progressive delivery:** sending a new version to a small share of users first and widening it only while the metrics stay healthy.
- **Automated rollback:** the system, not a person, decides to undo a release when a health signal crosses a threshold.

---

## 2. Why SRE Cares So Much About Releases

The Google SRE book notes that roughly 70% of outages come from changes to a live system. Servers rarely fail on their own on a quiet afternoon. They fail when someone ships new code, new config or a new dependency. That makes the release process the single biggest lever an SRE has on reliability.

Automation helps in three concrete ways:

- **Consistency:** the same steps run every time, so the stale branch mistake from Rohan's story cannot happen. The pipeline builds from the merged commit, full stop.
- **Smaller blast radius:** a canary exposes a bad build to 10% of users for a few minutes instead of 100% of users for an evening.
- **Faster recovery:** a machine watching an error rate reacts in about a minute. A human has to notice, open dashboards, discuss and act, which usually takes 10 minutes or more.

This also moves the DORA numbers that many teams track: deployment frequency goes up, change failure rate goes down and the time to recover from a failed deployment shrinks.

---

## 3. The Shape of a Release Pipeline

Rohan sketched the target pipeline on a whiteboard before writing a single line of YAML. It has two halves: building a trustworthy artifact, and getting it into production safely.

![Two rows showing the release pipeline. Top row from left to right: merge to main, a reviewed pull request. Then test and build, one image per commit. Then image in ECR, tagged with the git SHA, highlighted in yellow. An arrow drops to the second row: approval gate, the production environment. Then canary rollout at 10, 30 and 60 percent, highlighted in yellow. Then a black node, fully live or rolled back.](../images/sre-deployment-automation/1796025207889-568334063.png)

*Build once, then promote the same image through a gated, gradual rollout.*

| Stage | What it guarantees | Typical tool |
|---|---|---|
| Merge to main | Code was reviewed and passed checks | GitHub branch protection |
| Test and build | One immutable image per commit | GitHub Actions, GitLab CI, Jenkins |
| Registry | The artifact is stored and scannable | Amazon ECR, Azure Container Registry, Artifact Registry |
| Approval gate | A human or rule allows production | GitHub environments, GitLab protected environments |
| Progressive rollout | Bad builds reach few users | Argo Rollouts, Flagger, AWS CodeDeploy |
| Verification | Real metrics decide success | Prometheus, Datadog, CloudWatch alarms |

---

## 4. Writing the Pipeline

The checkout service runs on Amazon EKS in the Mumbai region. Here is the GitHub Actions workflow Rohan wrote. It lives at `.github/workflows/deploy.yml` in the service repository.

```yaml
name: deploy-checkout

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

concurrency:
  group: deploy-checkout-production
  cancel-in-progress: false

env:
  AWS_REGION: ap-south-1
  IMAGE: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/checkout:${{ github.sha }}

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Run tests
        run: make test
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gha-deploy-checkout
          aws-region: ${{ env.AWS_REGION }}
      - uses: aws-actions/amazon-ecr-login@v2
      - name: Build and push the image
        run: |
          docker build -t "$IMAGE" .
          docker push "$IMAGE"

  deploy:
    needs: build
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gha-deploy-checkout
          aws-region: ${{ env.AWS_REGION }}
      - name: Connect to the cluster
        run: aws eks update-kubeconfig --name prod-mumbai --region "$AWS_REGION"
      - name: Install the Argo Rollouts plugin
        run: |
          curl -sSLo kubectl-argo-rollouts https://github.com/argoproj/argo-rollouts/releases/latest/download/kubectl-argo-rollouts-linux-amd64
          chmod +x kubectl-argo-rollouts
          sudo mv kubectl-argo-rollouts /usr/local/bin/
      - name: Start the canary
        run: kubectl argo rollouts set image checkout checkout="$IMAGE" -n shop
      - name: Wait for the canary to finish
        run: kubectl argo rollouts status checkout -n shop --timeout 30m
```

*A two job workflow: build and push one image per commit, then hand it to Argo Rollouts and wait for the verdict.*

- **`id-token: write`:** lets the job get a short lived OIDC token and assume an IAM role. No long lived AWS keys sit in repository secrets.
- **`concurrency`:** only one production deploy runs at a time. A second merge waits instead of racing the first.
- **`IMAGE` with `github.sha`:** the tag is the commit SHA, so you always know exactly which code is running. No `latest` tag.
- **`environment: production`:** attaches the GitHub environment, where you can require reviewers, restrict which branches may deploy and keep production secrets separate.
- **`kubectl argo rollouts status`:** waits until the rollout is healthy or degraded and exits non zero on failure, so the workflow run turns red when a canary is aborted.

---

## 5. Progressive Delivery With Argo Rollouts

A plain Kubernetes Deployment only knows rolling updates: it swaps pods a few at a time and checks readiness probes. Readiness tells you a pod started. It does not tell you that payments are failing. That is why Rohan picked Argo Rollouts, an open source controller from the Argo project that adds a `Rollout` resource with canary and blue green strategies.

| Strategy | How it works | Rollback speed | Extra cost |
|---|---|---|---|
| Recreate | Stop all old pods, start all new ones | Slow, a full redeploy | None, but causes downtime |
| Rolling update | Replace pods in small batches | Minutes, another rollout | Almost none |
| Blue green | Run a full new copy, then switch traffic | Seconds, switch back | Double capacity during release |
| Canary | Shift a small share of traffic, then widen | Seconds, drop the canary | A few extra pods |

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 10
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/checkout:9f8e7d6
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
  strategy:
    canary:
      analysis:
        templates:
          - templateName: checkout-error-rate
        startingStep: 1
        args:
          - name: canary-hash
            valueFrom:
              podTemplateHashValue: Latest
      steps:
        - setWeight: 10
        - pause:
            duration: 5m
        - setWeight: 30
        - pause:
            duration: 5m
        - setWeight: 60
        - pause:
            duration: 5m
```

*The pod template looks like a normal Deployment. The strategy block is where the release plan lives.*

The `steps` list is the release plan in code: 10% for five minutes, then 30%, then 60%, then full rollout. With no service mesh or ingress traffic routing configured, Argo Rollouts approximates the weight with pod counts, so 10% of 10 replicas means one canary pod. The `analysis` block starts a background check after the first step and keeps it running until the rollout completes.

---

## 6. Letting Metrics Decide the Rollback

The background check comes from an `AnalysisTemplate`. It runs a Prometheus query every minute against the canary pods only, using the pod template hash that Argo Rollouts puts on every pod it creates.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AnalysisTemplate
metadata:
  name: checkout-error-rate
  namespace: shop
spec:
  args:
    - name: canary-hash
  metrics:
    - name: error-rate
      interval: 1m
      failureLimit: 2
      successCondition: result[0] < 0.01
      provider:
        prometheus:
          address: http://prometheus-server.monitoring.svc:80
          query: |
            sum(rate(http_requests_total{app="checkout",rollouts_pod_template_hash="{{args.canary-hash}}",status=~"5.."}[2m]))
            /
            sum(rate(http_requests_total{app="checkout",rollouts_pod_template_hash="{{args.canary-hash}}"}[2m]))
```

*The query divides 5xx responses by all responses for the canary pods. Your Prometheus scrape config must copy the pod label into the metric for this filter to work.*

![Two rows showing automated analysis. Top row from left to right: canary pods receiving 10 percent of traffic. Then the AnalysisRun, running PromQL every minute. Then a yellow decision node, error rate under 1 percent? Arrows lead to the second row: Yes, pass, next weight then 100 percent. And a black node, No three times, abort, and the stable version keeps traffic.](../images/sre-deployment-automation/1796025208889-32940522.png)

*The canary only moves forward while the measured error rate stays under the threshold.*

With `failureLimit: 2`, the third failed measurement marks the analysis as Failed. The rollout then aborts, scales the canary down and leaves all traffic on the stable version. You can watch it from any laptop with the plugin installed. Below is a trimmed and simplified view of the top of that output after a failed release on Rohan's cluster. The exact message wording depends on your Argo Rollouts version, and your names and numbers will differ.

```bash
kubectl argo rollouts get rollout checkout -n shop
```

```plaintext
Name:            checkout
Namespace:       shop
Status:          ✖ Degraded
Message:         RolloutAborted: metric "error-rate" assessed Failed
Strategy:        Canary
  Step:          0/6
  SetWeight:     0
  ActualWeight:  0
Images:          111122223333.dkr.ecr.ap-south-1.amazonaws.com/checkout:9f8e7d6 (stable)
Replicas:
  Desired:       10
  Current:       10
  Updated:       0
  Ready:         10
  Available:     10
```

Two more commands matter on call. `kubectl argo rollouts promote checkout -n shop` skips the current pause when you are confident, and `kubectl argo rollouts abort checkout -n shop` stops a canary by hand if you see a problem the metric does not cover. After an abort, the fix still goes through a new commit and the same pipeline.

> **Note**
> 
> An automated rollback is only as good as its metric. Pick a signal tied to your SLO, such as the checkout error rate or p99 latency, and make sure the canary gets enough traffic for the number to mean something. One request a minute is not a measurement.

---

## 7. Rohan's Thursday Night, Replayed Properly

Six weeks after the outage, the runbook was archived. Here is what a release looks like now.

1. **Merge:** a developer merges a reviewed pull request at 3 PM, not 11 PM. Releases happen during working hours because they are boring.
2. **Build:** GitHub Actions runs the tests and pushes `checkout:4c1e2a9` to ECR in about 7 minutes.
3. **Approve:** the production environment asks one reviewer to approve. That takes a click in the pull request.
4. **Canary:** Argo Rollouts sends 10% of traffic to one new pod and starts the error rate analysis.
5. **Widen or abort:** healthy builds reach 100% in about 20 minutes. Unhealthy ones are aborted without a human.
6. **Record:** the workflow run, the commit and the AnalysisRun result together form the audit trail for the change.

The proof came in December. A build with a broken coupon validation passed every unit test. Four minutes into the canary, the error rate on the single canary pod hit 6%, the third failed measurement came in and the rollout aborted. Around 40 orders saw an error and retried successfully. Nobody was paged. The developer saw the red workflow run, fixed the bug and merged again before tea.

> 💡 **What changed**
> 
> The engineers did not get more careful. The process stopped needing them to be careful. Consistency came from the pipeline, safety came from the canary, and speed of rollback came from a metric watching every minute.

---

## 8. Common Myths

**✅ Pros**

- Reality: automation makes releases boring enough to run during working hours, several times a day.
- Reality: small teams gain the most, because nobody has spare hours for 90 minute releases.
- Reality: tests catch logic bugs, canaries catch what only real traffic reveals.
- Reality: humans still own the design of the pipeline, the thresholds and the postmortems.

**❌ Cons**

- Myth: automated deployments are riskier, so release rarely and late at night.
- Myth: deployment automation is only worth it at Google or Flipkart scale.
- Myth: good test coverage makes canary releases unnecessary.
- Myth: once releases are automated, SREs have nothing left to do.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Nobody knows which code runs, rollback is guesswork | Tag images with the git SHA |
| Rebuilding the image for each environment | Production runs something staging never tested | Build once, promote the same image |
| Canary without analysis | A human must still watch dashboards | Attach an AnalysisTemplate tied to the SLO |
| Thresholds on low traffic | One error out of five requests aborts good releases | Use rates over a window and enough canary traffic |
| Keeping a manual back door | People bypass the pipeline when busy | Remove direct kubectl access to production for humans |
| Long lived cloud keys in CI | Leaked keys give attackers production | Use OIDC roles with short lived tokens |

---

## 10. Interview Questions on This Topic

SRE and DevOps interviews often ask about releases, because they show how a candidate thinks about risk.

| Question | What a strong answer includes |
|---|---|
| How do you deploy safely to production? | Immutable artifact, gated pipeline, progressive rollout, metric based rollback |
| Canary versus blue green? | Traffic share versus full switch, cost of double capacity, rollback speed of each |
| How does automated rollback decide? | SLO linked metric, query per interval, failure limit, enough traffic to be meaningful |
| Why not tag images as latest? | No traceability, caching surprises, impossible to roll back to a known version |
| How do you measure release health over time? | DORA metrics: deployment frequency, lead time, change failure rate, recovery time |

#### A weak answer and a strong one

> We use Jenkins to deploy, and if something breaks we roll back quickly.

> Every merge to main builds one image tagged with the commit SHA. A gated GitHub Actions job hands it to Argo Rollouts, which runs a canary at 10, 30 and 60 percent while an AnalysisTemplate checks the canary's 5xx rate in Prometheus every minute. Three failed checks abort the rollout automatically. In December that caught a coupon bug at 10% traffic in four minutes without paging anyone.

The strong answer names the artifact, the gate, the rollout steps and the exact rollback signal, then proves it with a real result.

---

## 11. Try This Today

Run a real canary with automated control on your laptop in about 30 minutes. Everything here is free.

- **Create a cluster:** install Docker and kind, then run `kind create cluster --name lab`.
- **Install Argo Rollouts:** `kubectl create namespace argo-rollouts` then `kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml`, and install the kubectl plugin from the same releases page.
- **Deploy the demo:** apply `rollout.yaml` and `service.yaml` from the `docs/getting-started/basic` folder of the argo-rollouts GitHub repository.
- **Release a new version:** `kubectl argo rollouts set image rollouts-demo rollouts-demo=argoproj/rollouts-demo:yellow`, then watch it with `kubectl argo rollouts get rollout rollouts-demo --watch`.
- **Practise both endings:** promote one release with `kubectl argo rollouts promote rollouts-demo`, then start another and stop it with `kubectl argo rollouts abort rollouts-demo`. Note how the stable pods never stop serving.

---

## 12. Key Takeaways

- Most outages come from changes, so the release process is one of the biggest reliability levers an SRE has.
- Build one image per commit, tag it with the SHA and promote that same image everywhere.
- A gated pipeline with OIDC credentials and a concurrency lock removes the human copy paste steps.
- Canary releases with Argo Rollouts limit the blast radius, and an AnalysisTemplate lets an SLO metric trigger the rollback.
- Measure the effect with deployment frequency, change failure rate and recovery time.
- Next up is **Configuration Management**, which keeps every server set up the same way so a release behaves the same everywhere.
