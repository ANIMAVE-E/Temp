# CI/CD

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-cicd

Kashvi was an SRE at a digital lending company in Bengaluru with about 1.2 lakh active borrowers. Releases happened every second Friday at 9 PM. A 34 step wiki page told the release engineer what to do: build the Docker image on a laptop, tag it, push it, edit the Kubernetes manifest, apply it, then click around the app to check. A release took about three hours, and nobody enjoyed it.

One Friday, step 11 used the wrong image tag. The tag pointed to a build from a feature branch that was never merged. Loan repayments started failing at 9:52 PM, and it took 47 minutes to work out what was actually running, because nothing recorded which commit was in production. Around 3,800 repayment attempts failed, and the support team spent the weekend explaining late fee reversals. Kashvi's postmortem had one line in bold: "A human should never type an image tag into production."

![Map of this topic. A black header node says CI/CD and points to six parts. CI and CD, three terms and one flow. Safety gates, error budget and approval. Pipeline stages, test, build and deploy. DORA metrics, measuring delivery. Rollback on failure, Kashvi's release fix. And interview questions, what they really ask.](../images/sre-cicd/1796027165937-515412636.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CI/CD Actually Is

> 💡 **In one line**
> 
> CI/CD is the automated path from a code change to production, where every change is built and tested the same way (continuous integration) and the tested result is released through repeatable, gated steps (continuous delivery or deployment).

The slash hides three different ideas, and interviewers like to check that you know them apart.

| Term | What it means | Who presses the final button |
|---|---|---|
| Continuous integration | Every push is merged often, built and tested automatically | Nobody, it runs on every push and PR |
| Continuous delivery | Every change on main is always ready to release, with production one approved step away | A human approves the production step |
| Continuous deployment | Every change that passes all checks goes to production by itself | Nobody, the pipeline decides |

For an SRE, CI/CD is not a developer convenience. Most outages start with a change, so the pipeline is the single biggest control point for reliability. A good one makes every release small, recorded, tested and easy to undo.

---

## 2. Why SREs Own the Pipeline Too

- **Small changes fail small:** a release with 3 commits is easy to debug; one with 140 commits from two weeks is not.
- **Every release is recorded:** the commit SHA in the image tag tells you exactly what is running, which would have saved Kashvi 47 minutes.
- **Rollback becomes boring:** if deploying is one command, undoing is one command too.
- **Error budgets get teeth:** a pipeline can refuse risky releases when the service has used up its error budget.
- **Toil disappears:** three hours of manual Friday steps turn into a few minutes of watched automation.

---

## 3. The Shape of a Good Pipeline

Kashvi's new pipeline follows one rule above all: **build once, deploy the same image everywhere**. Staging and production run byte for byte the same artifact.

![The CI/CD pipeline in two rows. First row, left to right: a pull request runs lint and tests. Merge to main builds one image. That image is pushed to Amazon ECR, tagged with the commit SHA. Second row: staging, where the image is deployed and smoke tested. Then gates, highlighted in yellow, an error budget check and a human approval. Finally, in black, production, which gets the same image and is watched.](../images/sre-cicd/1796027166846-66130327.png)

*One image moves through every environment. Only configuration changes between them.*

| Stage | What runs | Fails when |
|---|---|---|
| Pull request | ruff lint, pytest unit tests | Any test fails, so the PR cannot merge |
| Build | docker build, push to ECR with the commit SHA as tag | The image does not build |
| Staging | Deploy, wait for rollout, smoke test /healthz | Pods are not ready or health check fails |
| Gates | Error budget check, then a required reviewer | Budget spent or approval refused |
| Production | Deploy, rollout status, automatic undo on failure | New pods do not become ready in time |

---

## 4. Writing the Pipeline in GitHub Actions

Here is the workflow, trimmed only of the app specific parts. It uses GitHub OIDC to get short lived AWS credentials, so no access keys sit in repository secrets.

```yaml
name: ci-cd

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

env:
  AWS_REGION: ap-south-1
  REPO: loan-api

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: ruff check .
      - run: pytest -q

  build:
    needs: test
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    outputs:
      image: ${{ steps.push.outputs.image }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.AWS_DEPLOY_ROLE }}
          aws-region: ${{ env.AWS_REGION }}
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - id: push
        env:
          IMAGE: ${{ steps.ecr.outputs.registry }}/${{ env.REPO }}:${{ github.sha }}
        run: |
          docker build -t "$IMAGE" .
          docker push "$IMAGE"
          echo "image=$IMAGE" >> "$GITHUB_OUTPUT"

  deploy-staging:
    needs: build
    runs-on: ubuntu-latest
    environment: staging
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.AWS_DEPLOY_ROLE }}
          aws-region: ${{ env.AWS_REGION }}
      - run: aws eks update-kubeconfig --name staging --region "$AWS_REGION"
      - run: ./scripts/deploy.sh "${{ needs.build.outputs.image }}"
      - run: curl -fsS --retry 5 --retry-delay 3 https://staging.example.in/healthz

  deploy-prod:
    needs: [build, deploy-staging]
    runs-on: ubuntu-latest
    environment: production
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/budget-gate.sh
        env:
          PROM_URL: ${{ vars.PROM_URL }}
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.AWS_DEPLOY_ROLE }}
          aws-region: ${{ env.AWS_REGION }}
      - run: aws eks update-kubeconfig --name prod --region "$AWS_REGION"
      - run: ./scripts/deploy.sh "${{ needs.build.outputs.image }}"
```

*.github/workflows/ci-cd.yml. Checked with actionlint.*

- **on:** pull requests only run the test job; pushes to main run everything.
- **concurrency:** cancels old runs on a PR when new commits arrive, but never cancels a deploy that is already going on main.
- **tag with github.sha:** every image points to one exact commit. No more typed tags.
- **environment: production:** lets you add protection rules in the repository settings, such as required reviewers and limiting which branches can deploy, where your GitHub plan supports them.

---

## 5. Deploying With an Automatic Undo

Both deploy jobs call the same small script. It changes the image, waits for Kubernetes to report the rollout healthy, and undoes the change if it does not.

```bash
#!/usr/bin/env bash
set -euo pipefail

image="${1:?usage: deploy.sh IMAGE}"

kubectl -n loan set image deployment/loan-api api="$image"

if ! kubectl -n loan rollout status deployment/loan-api --timeout=180s; then
  echo "Rollout failed, rolling back" >&2
  kubectl -n loan rollout undo deployment/loan-api
  kubectl -n loan rollout status deployment/loan-api --timeout=180s
  exit 1
fi
```

*scripts/deploy.sh. Passes shellcheck. `rollout status` exits non zero if the rollout does not finish within the timeout.*

![What happens when a bad image ships, in two rows. First row: a new image is set on the Deployment. Readiness probes fail, so the new pods never become ready. Then rollout status, in yellow, times out after 180 seconds. Second row: rollout undo, in yellow, brings back the previous ReplicaSet. The old version keeps serving, so users barely notice. Finally, in black, the pipeline goes red and the team fixes the bug in daylight.](../images/sre-cicd/1796027167755-328164431.png)

*With readiness probes and a rolling update, a bad release never takes all the traffic.*

On a healthy release in Kashvi's EKS cluster, the deploy step prints this. Your replica counts will differ.

```plaintext
deployment.apps/loan-api image updated
Waiting for deployment "loan-api" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 1 old replicas are pending termination...
deployment "loan-api" successfully rolled out
```

> **Note**
> 
> The undo only protects you if the app has a real readiness probe and the Deployment uses a rolling update. If pods report ready before they can serve requests, Kubernetes happily sends traffic to a broken version. Gradual canary releases with automatic analysis are covered in the next topic.

---

## 6. An Error Budget Gate

The production job first asks Prometheus how much error budget is left on the 99.9% availability SLO. If the budget is spent, only fixes and rollbacks should ship, and the gate enforces that instead of relying on memory.

```bash
#!/usr/bin/env bash
set -euo pipefail

prom_url="${PROM_URL:?set PROM_URL}"
query='1 - sum(increase(http_requests_total{job="loan-api",code=~"5.."}[30d])) / sum(increase(http_requests_total{job="loan-api"}[30d]))'

availability=$(curl -fsS --get "${prom_url}/api/v1/query" --data-urlencode "query=${query}" | jq -r '.data.result[0].value[1]')
budget_left=$(awk -v a="$availability" -v slo=0.999 'BEGIN { printf "%.1f", (a - slo) / (1 - slo) * 100 }')

echo "30 day availability: ${availability}, error budget left: ${budget_left}%"

if awk -v b="$budget_left" 'BEGIN { exit !(b <= 0) }'; then
  echo "Error budget spent. Only fixes and rollbacks may ship." >&2
  exit 1
fi
```

*scripts/budget-gate.sh. Passes shellcheck. Prometheus must be reachable from the runner, so many teams run this job on a self hosted runner inside the VPC.*

```plaintext
30 day availability: 0.99962, error budget left: 62.0%
```

With 62% of the budget left, the job continues and waits for the required reviewer. Teams usually allow an override label for urgent fixes, so the gate never blocks the change that would restore reliability.

> 💡 **The SRE way to see a pipeline**
> 
> A pipeline is a reliability system in its own right. If it is slow or flaky, people bypass it with manual deploys, and every safety check you built disappears in the one release that needed it most. Keep it fast, keep it green and treat a broken pipeline like a production incident.

---

## 7. Measuring Delivery With DORA Metrics

The DORA research programme, now part of Google Cloud, found four metrics that separate strong delivery teams from weak ones. They balance speed against stability, so you cannot game one without hurting another.

| Metric | What it measures | Kashvi's team before | After three months |
|---|---|---|---|
| Deployment frequency | How often you release to production | Every 2 weeks | About 3 times a day |
| Lead time for changes | Commit to running in production | Up to 14 days | Under 40 minutes |
| Change failure rate | Share of releases that cause a failure | About 1 in 4 | About 1 in 20 |
| Failed deployment recovery time | Time to recover from a bad release | 47 minutes or more | Under 5 minutes |

---

## 8. Kashvi's Release, Replayed Properly

Three months later, the same kind of mistake happened, and almost nobody noticed.

1. **Merge:** a developer merged a repayment change at 2:15 PM on a Tuesday after tests passed on the PR.
2. **Build:** the pipeline built one image tagged with the commit SHA and pushed it to ECR in about 4 minutes.
3. **Staging:** the deploy and smoke test passed, and the error budget gate showed 62% left.
4. **Approve:** Kashvi approved the production step after reading the change summary.
5. **Catch:** new pods failed readiness because a config key was missing in production, so `rollout status` timed out and the script ran `rollout undo`.
6. **Result:** the old version never stopped serving, zero repayments failed, and the fix shipped 25 minutes later through the same pipeline.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: small, frequent releases are safer because each one changes less.
- Reality: continuous delivery can keep a human approval before production.
- Reality: the pipeline needs owners, reviews and monitoring like any production system.
- Reality: a good pipeline also makes rollback fast and routine.

**❌ Cons**

- Myth: deploying more often means more outages.
- Myth: CD means code goes to production with no human ever involved.
- Myth: once the pipeline is set up, it can be left alone.
- Myth: CI/CD is only about shipping faster.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the image for each environment | Production runs something staging never tested | Build once, promote the same image by digest or SHA tag |
| Using the latest tag | Nobody knows what is running, rollbacks are guesswork | Tag with the commit SHA |
| Long lived AWS keys in secrets | A leaked key gives lasting access to your account | GitHub OIDC with a narrowly scoped IAM role |
| Ignoring flaky tests | People rerun until green and stop trusting the pipeline | Quarantine and fix flaky tests quickly |
| No readiness probe | Broken pods get traffic and the rollout looks successful | Real readiness checks plus rollout status with a timeout |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| CI vs continuous delivery vs continuous deployment? | Integrate and test every change; always releasable with an approval; or fully automatic release |
| How do you make deployments safe? | Build once, SHA tags, staging smoke tests, readiness probes, rollout status, automatic undo, gradual rollout |
| How do error budgets affect releases? | Gate production on budget left, allow fixes and rollbacks, use an override for urgent repairs |
| Which metrics show delivery health? | The four DORA metrics and why they balance speed with stability |
| How do pipelines get cloud credentials? | OIDC federation to short lived roles instead of stored keys, least privilege per environment |

#### A weak answer and a strong one

> CI/CD means we use Jenkins or GitHub Actions to automatically build and deploy our code to production.

> CI tests and builds every change; CD keeps main always releasable. We build one image per commit, tag it with the SHA, deploy it to staging, then promote the same image to production behind an error budget gate and an approval. The deploy waits on rollout status and undoes itself on failure. That took our change failure rate from about one in four to one in twenty.

The strong answer separates the terms, names concrete safety controls and backs them with a number the candidate can explain.

---

## 11. Try This Today

Build a small but real pipeline for free on GitHub in about 45 minutes.

- **Create:** a public GitHub repository with a tiny Python app, a `/healthz` route and one pytest test.
- **Add CI:** a workflow that runs `ruff check .` and `pytest -q` on every pull request. GitHub hosted runners are free for public repositories.
- **Break it:** open a PR with a failing test and watch the check block the merge once you turn on branch protection.
- **Add CD:** start a free local Kubernetes cluster with kind, deploy the app with your `deploy.sh`, then deploy a broken image and watch `rollout undo` save you.
- **Measure:** note your lead time from commit to running app. That is your first DORA number.

---

## 12. Key Takeaways

- CI tests every change; continuous delivery keeps main releasable; continuous deployment releases automatically.
- Build one image per commit, tag it with the SHA and promote the same image through every environment.
- Use OIDC for cloud credentials, never long lived keys in secrets.
- rollout status with a timeout plus rollout undo turns a bad release into a red pipeline instead of an outage.
- Error budget gates and DORA metrics connect the pipeline to reliability goals.
- Next up is **Deployment Automation**, which goes deeper into progressive delivery, canaries and letting metrics decide rollbacks.
