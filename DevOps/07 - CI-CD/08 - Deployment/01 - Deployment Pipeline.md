# Deployment Pipeline

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-pipeline

Aarav was the platform engineer at a B2B logistics startup in Pune. The orders API ran on Amazon EKS in the Mumbai region, and about 1,200 delivery partners used it all day to update parcel status. Deploying was a ritual on Aarav's laptop: `docker build`, push the image as `orders-api:latest`, then `kubectl apply`. It took 20 minutes when nothing went wrong, and only Aarav knew the exact order of steps.

One Thursday evening the laptop still had an uncommitted change in it, a half finished refund feature behind a flag that was switched on by default. That code went straight to production. For 35 minutes, delivery updates failed, about 4,000 of them, and the support team took calls from angry warehouse managers. Worse, nobody could say which code was running, because every image was called `latest`. Rolling back meant rebuilding the old version from Git by hand.

The CTO asked one question in the review: "Why can a laptop ship to production at all?" That question is what a deployment pipeline answers.

![Map of this topic. At the top is Deployment Pipeline. Below it are six parts. What it is, commit to prod, automated. A real workflow, GitHub Actions to EKS. The stages, build, staging and prod. Verify and roll back, health check and undo. Build once, one image per commit. And interview questions, what they really ask.](../images/ci-cd-deployment-pipeline/1796034197799-659462341.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Pipeline Is

> 💡 **In one line**
> 
> A deployment pipeline is the automated path every change takes from a commit to running in production, building one artifact, testing it, deploying it through each environment in order and verifying it at every step, so no human ever ships by hand.

Your CI pipeline already builds and tests code on every push. A deployment pipeline carries on from there. It takes the artifact CI produced, usually a container image or a JAR, and moves it through staging and into production with checks between each step. The term was made popular by the book *Continuous Delivery* by Jez Humble and David Farley, and the idea has not changed much since: make the release path a single, visible, repeatable process.

Three properties matter most. It is **automated**, so a deploy is a pipeline run, not a person typing commands. It is **ordered**, so production can only receive something that already passed staging. And it is **traceable**, so for any running version you can find the commit, the pipeline run and the person who approved it.

---

## 2. The Stages, From Commit to Production

Every company names its stages a little differently, but most pipelines follow the same shape.

![Stages of a deployment pipeline in three rows. First row: merge to main starts the pipeline, build and test runs npm ci and npm test, push image where the tag is the commit SHA, highlighted. Second row: deploy to staging runs automatically, smoke test where /healthz must answer, highlighted, then approval by production reviewers. Third row: deploy to production with the same image and same script, ending in a verified release recorded in history.](../images/ci-cd-deployment-pipeline/1796034198608-370949699.png)

*Each stage only runs when the one before it passed. A failure anywhere stops the line.*

| Stage | What happens | What stops the line |
|---|---|---|
| Commit stage | Install dependencies, unit tests, lint, build the image | A failing test or a broken build |
| Publish | Push the image to a registry with an immutable tag | Registry login or push failure |
| Deploy to staging | Roll out the new image to the staging cluster | Pods that never become ready |
| Acceptance checks | Smoke tests, API tests, maybe a short load test | Any check returning an error |
| Approval gate | A named reviewer approves the production deploy | Rejection, or nobody approves |
| Deploy to production | Same image, same script, production settings | Rollout or smoke test failure |

The order matters more than the tools. Jenkins, GitLab CI, GitHub Actions, Azure Pipelines and AWS CodePipeline can all express these stages. In this lesson we use GitHub Actions because the YAML is short and readable.

---

## 3. Build Once, Deploy the Same Artifact

The single most important rule of a deployment pipeline: **build the artifact once and deploy that exact artifact everywhere**. If production gets a fresh build, you are shipping something staging never saw. A base image may have changed, or a dependency may have moved a patch version in between.

Tag the image with the Git commit SHA, not `latest`. A SHA tag tells you exactly which code is inside, and it never gets overwritten by the next build. Aarav's incident was really two failures: code that was never committed, and a tag that could not tell one version from another.

| Tag style | Example | Good for deploys? |
|---|---|---|
| latest | orders-api:latest | No, it moves on every build and hides what is running |
| Commit SHA | orders-api:3f9c2e1a... | Yes, unique and traceable to one commit |
| Semantic version | orders-api:2.14.0 | Yes, for released products, if never reused |
| Image digest | orders-api@sha256:7b1d... | Strongest, content addressed and cannot change |

> **Note**
> 
> Turn on tag immutability in your registry. In Amazon ECR it is a repository setting, and it makes a second push to the same tag fail instead of silently replacing the image.

---

## 4. A Real Pipeline in GitHub Actions

This is the workflow Aarav's team ended up with. It builds once in the `build` job, then two deploy jobs reuse the image name from that job's output. The cluster names, account ID and URLs are examples.

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

env:
  AWS_REGION: ap-south-1
  REPO: orders-api

jobs:
  build:
    runs-on: ubuntu-24.04
    outputs:
      image: ${{ steps.img.outputs.image }}
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gha-build
          aws-region: ${{ env.AWS_REGION }}
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - id: img
        run: echo "image=${{ steps.ecr.outputs.registry }}/$REPO:$GITHUB_SHA" >> "$GITHUB_OUTPUT"
      - run: |
          docker build -t "${{ steps.img.outputs.image }}" .
          docker push "${{ steps.img.outputs.image }}"

  deploy-staging:
    needs: build
    runs-on: ubuntu-24.04
    environment:
      name: staging
      url: https://staging.orders.example.com
    concurrency: deploy-staging
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gha-deploy-staging
          aws-region: ${{ env.AWS_REGION }}
      - run: aws eks update-kubeconfig --name routely-staging --region "$AWS_REGION"
      - run: ./scripts/deploy.sh staging "${{ needs.build.outputs.image }}" https://staging.orders.example.com

  deploy-production:
    needs: [build, deploy-staging]
    runs-on: ubuntu-24.04
    environment:
      name: production
      url: https://orders.example.com
    concurrency: deploy-production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gha-deploy-production
          aws-region: ${{ env.AWS_REGION }}
      - run: aws eks update-kubeconfig --name routely-prod --region "$AWS_REGION"
      - run: ./scripts/deploy.sh prod "${{ needs.build.outputs.image }}" https://orders.example.com
```

*.github/workflows/deploy.yml: one build job and two deploy jobs that share a single image.*

- **on.push.branches:** the pipeline runs only for commits that reach `main`, so nothing unmerged can deploy.
- **id-token: write:** lets the job use GitHub's OIDC token to assume an AWS IAM role. No long lived AWS keys sit in repository secrets.
- **outputs.image:** the build job publishes the full image name, and both deploy jobs read it with `needs.build.outputs.image`.
- **needs:** creates the order. Production needs staging, so it cannot start until staging passed.
- **environment:** ties the job to a GitHub environment. You configure required reviewers on `production` in the repository settings, and the job waits for approval.
- **concurrency:** allows only one deploy per environment at a time, so two merges cannot fight over the same cluster.

---

## 5. The Deploy Step and Proving It Worked

Both deploy jobs call one script. Using the same script for staging and production means production runs a path that has already worked minutes earlier.

```bash
#!/usr/bin/env bash
set -euo pipefail

ENV_NAME="$1"
IMAGE="$2"
URL="$3"
NS="orders-${ENV_NAME}"

rollback() {
  echo "$1, rolling back"
  kubectl -n "$NS" rollout undo deployment/orders-api
  kubectl -n "$NS" rollout status deployment/orders-api --timeout=300s
  exit 1
}

kubectl -n "$NS" set image deployment/orders-api app="$IMAGE"
kubectl -n "$NS" rollout status deployment/orders-api --timeout=300s || rollback "Rollout did not finish"

for attempt in 1 2 3 4 5; do
  if curl -fsS --max-time 5 "$URL/healthz" > /dev/null; then
    echo "Smoke test passed on attempt $attempt"
    exit 0
  fi
  sleep 6
done

rollback "Smoke test failed"
```

*scripts/deploy.sh: update the image, wait for the rollout, smoke test, and roll back on any failure.*

`kubectl set image` changes the container image in the Deployment, which starts a rolling update. `kubectl rollout status` blocks until every new pod is ready, or fails after the timeout. A Deployment being updated is not the same as a working service, so the script then calls `/healthz` up to five times. Here is what a healthy staging run prints in the job log; your pod counts will differ.

```plaintext
deployment.apps/orders-api image updated
Waiting for deployment "orders-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "orders-api" rollout to finish: 1 old replicas are pending termination...
deployment "orders-api" successfully rolled out
Smoke test passed on attempt 1
```

![Decision flow of the deploy script from top to bottom. kubectl set image puts the new image on orders-api. Then a yellow check: rollout finished, waiting up to 300 seconds? If yes, a second yellow check: smoke test passed, does /healthz return 200? If yes, the job passes and the next stage may run. If the rollout check or the smoke test says no, kubectl rollout undo goes back to the last version, and then the job fails, the pipeline stops and the team is alerted.](../images/ci-cd-deployment-pipeline/1796034199218-393109032.png)

*Every path ends in either a verified release or a rollback. There is no half deployed state left behind.*

When the smoke test fails, the log ends like this instead, and the job turns red:

```plaintext
deployment.apps/orders-api image updated
deployment "orders-api" successfully rolled out
curl: (22) The requested URL returned error: 500
Smoke test failed, rolling back
deployment.apps/orders-api rolled back
deployment "orders-api" successfully rolled out
Error: Process completed with exit code 1.
```

---

## 6. What a Good Pipeline Gives You

Once the pipeline exists, a few questions that used to need a meeting can be answered from the screen.

| Question | Without a pipeline | With a pipeline |
|---|---|---|
| What is running in production? | Ask the person who deployed | The environment page shows the commit SHA |
| Who approved this release? | Search Slack | Recorded on the run |
| How do we roll back? | Rebuild the old version by hand | Re-run the previous successful deploy, or rollout undo |
| Can a new joiner deploy? | Only after shadowing someone | Merge a pull request, approve the run |
| How long does a release take? | 20 minutes on a good day | About 11 minutes, mostly waiting on tests |

> 💡 **Pipeline as the only door**
> 
> A pipeline only protects you if it is the only way in. Remove direct kubectl write access to production from personal accounts, and give the deploy role to the pipeline alone. Keep an audited break glass role for real emergencies.

---

## 7. Aarav's Pipeline, Done Properly

Here is how the team rebuilt their release path over one sprint.

1. **Move the build into CI:** the image is built only by the `build` job, from a commit on `main`.
2. **Tag by commit:** every image is pushed as `orders-api:<sha>` and ECR tag immutability is turned on.
3. **Deploy staging automatically:** every merge lands in staging within about six minutes.
4. **Verify, not hope:** `rollout status` plus a `/healthz` smoke test, with automatic rollback.
5. **Gate production:** the `production` environment requires one approval from the on call lead.
6. **Close the side door:** personal IAM users lose write access to the production cluster.

Three weeks later a developer merged a change that read a new environment variable nobody had added to the cluster. The pods started, but `/healthz` returned 500 in staging. The script rolled staging back, the run went red, and production never saw the change. The fix went in 15 minutes later through the same pipeline. Nobody outside the team even noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: even a two person team saves hours a month, and the first pipeline takes a day or two.
- Reality: an approval gate keeps humans in charge of when production changes, while the steps stay automatic.
- Reality: a pipeline that deploys to staging only is already a big step, and production can come later.
- Reality: the pipeline is code in the repository, reviewed like any other change.

**❌ Cons**

- Myth: deployment pipelines are only for big companies.
- Myth: automating deploys means anything merged goes straight to users.
- Myth: you need all environments and every test before it is worth building.
- Myth: the pipeline is a black box that only the DevOps team understands.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | You cannot tell versions apart or roll back cleanly | Tag with the commit SHA and make tags immutable |
| Rebuilding for each environment | Production runs an image staging never tested | Build once and pass the image name between jobs |
| Treating kubectl apply as success | Broken pods sit there while the job is green | Wait on rollout status and run a smoke test |
| Long lived cloud keys in secrets | A leaked key gives anyone deploy access | Use OIDC and short lived IAM roles per environment |
| Leaving manual deploys possible | Someone bypasses the pipeline during a rush | Make the pipeline role the only one with write access |
| Two deploys at once | Rollouts overlap and leave mixed versions | Use concurrency groups per environment |

---

## 10. Interview Questions on This Topic

Expect at least one of these in any DevOps or SRE interview that touches CI/CD.

| Question | What a strong answer includes |
|---|---|
| What is a deployment pipeline? | Automated path from commit to production, ordered stages, gates, one artifact |
| Why build once? | Production must run exactly what was tested; rebuilds can pick up new dependencies |
| How do you know a deploy worked? | Rollout status, readiness probes, smoke tests, error rate after release |
| How do you roll back? | Redeploy the previous image or rollout undo; immutable tags make it safe |
| How do pipelines get cloud access? | OIDC federation to short lived roles, separate roles per environment |

#### A weak answer and a strong one

> A deployment pipeline is Jenkins jobs that deploy the code to the server after building it.

> It is the automated path from a merge to production. We build one image, tag it with the commit SHA, deploy it to staging, run smoke tests, then a reviewer approves the same image for production. Each deploy waits on rollout status and rolls back on a failed health check. At my last job that caught a missing environment variable in staging before any user saw it.

The strong answer names the artifact rule, the verification step and the rollback, then backs it up with a real event. Interviewers usually follow up on whichever detail you mention, so mention ones you can explain.

---

## 11. Try This Today

Build a small deployment pipeline for free in about an hour.

- **Set up:** create a public GitHub repository with a tiny web app and a Dockerfile. GitHub Actions minutes are free for public repositories.
- **Local cluster:** on your laptop, run a cluster with `kind create cluster` and practise `kubectl set image`, `rollout status` and `rollout undo` by hand.
- **Workflow:** write a workflow that builds the image, pushes it to GitHub Container Registry tagged with `${{ github.sha }}`, and has two jobs called staging and production linked with `needs`.
- **Gate:** create a `production` environment in the repository settings and add yourself as a required reviewer, then watch the run pause for approval.
- **Break it:** make the health endpoint return 500 and confirm the smoke test fails before production.

---

## 12. Key Takeaways

- A deployment pipeline is the automated, ordered and traceable path from commit to production.
- Build the artifact once, tag it with the commit SHA, and deploy that same artifact to every environment.
- A deploy step is only done when the rollout finished and a smoke test passed; otherwise roll back.
- Use OIDC roles, concurrency groups and approval gates so the pipeline is safe and the only way in.
- Next up is **Deployment Environments**, which explains what staging, production and the other environments are for and how to keep them properly separate.
