# What is CD?

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-what-is-cd

Dev worked as a backend engineer at a home appliances e-commerce company in Pune. The code was decent and CI was already in place: every pull request ran 640 unit tests on GitHub Actions in about six minutes. The trouble started after the merge. Releases happened every second Saturday night, from 11 PM to roughly 4 AM, following a 37 step checklist on a wiki page. Three engineers copied JAR files to six servers, edited config files by hand and restarted services one by one.

One Saturday in October, step 22 was skipped. A new environment variable for the payment gateway never reached two of the six servers. For 52 minutes, one in three checkout attempts failed, and the business team later estimated about ₹4 lakh in lost orders. On Monday the CTO asked a simple question in the retro: "Our code is tested in six minutes. Why does it take five hours and three people to ship it?" Dev volunteered to fix the release process, and the fix had a name: CD.

![Map of this topic. A black header node reads What is CD. It points to six parts in a dashed box. Two meanings, delivery and deployment. Why teams need it, small boring releases. How changes move, build once deploy many. A real pipeline, GitHub Actions. CD at work, Dev's release night. And interview questions, what they really ask.](../images/ci-cd-what-is-cd/1796023793826-173580818.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CD Actually Means

> 💡 **In one line**
> 
> CD is the practice of taking every change that passes CI and moving it automatically through packaging, testing and environments so it is always ready to release, either on a human decision (Continuous Delivery) or with no human step at all (Continuous Deployment).

The letters CD stand for two different things, and people mix them up all the time. **Continuous Delivery** means every green build is packaged, deployed to staging and proven releasable, and a person presses a button to send it to production. **Continuous Deployment** goes one step further and removes that button. If the pipeline passes, the change goes live.

Both start where Continuous Integration stops. CI answers the question "does this code work with everyone else's code?" CD answers the next one: "can we get this working code to users safely, at any time, without a release night?"

> CI keeps the code healthy. CD keeps the code shippable.

---

## 2. Why Teams Need CD

Dev's checklist was not unusual. Many Indian product companies and service teams still release this way. The pain shows up in the same places every time.

- **Big batches:** two weeks of changes go out together, so when something breaks, nobody knows which of 40 commits caused it.
- **Human steps:** a copy, an edit or a restart done by hand will eventually be skipped or done twice.
- **Drift:** servers that were configured by hand slowly stop matching each other, like the two servers that missed the payment variable.
- **Fear:** because releases hurt, teams release less often, which makes each release bigger and riskier.

CD breaks that loop. The release steps live in a pipeline file, so they run the same way every time. Releases get small, so a failure points at one change. The research behind the DORA metrics has shown for years that teams who deploy often also tend to have lower change failure rates and recover faster. Speed and stability move together when the process is automated.

---

## 3. Delivery vs Deployment: The One Difference

Everything up to staging is identical in both styles. The only difference is who triggers the production release.

![Decision flow from top to bottom. CI passed, build and tests are green. Then a release candidate, a versioned image in the registry. Then a staging deploy, automatic, where smoke tests run, highlighted yellow. Then a yellow decision: who triggers production? If a person clicks approve, the result is Continuous Delivery, ready always and released on decision. If the pipeline does it with no human, the result is Continuous Deployment, every green change goes live. Both outcomes are black boxes.](../images/ci-cd-what-is-cd/1796023800631-783030250.png)

*The pipeline is the same. Only the last trigger changes.*

|  | Manual releases | Continuous Delivery | Continuous Deployment |
|---|---|---|---|
| Who deploys to production | Engineers by hand | Pipeline, after a person approves | Pipeline, automatically |
| Typical release frequency | Every 2 to 4 weeks | Daily or several times a week | Many times a day |
| Is main always releasable | Rarely | Yes | Yes, and it is released |
| Where verification happens | Partly at release time | Fully in the pipeline | Fully in the pipeline, plus live monitoring |
| Common in | Legacy and vendor managed apps | Banks, fintech, regulated teams | Consumer web apps, internal tools |

> **Note**
> 
> The approval button in Continuous Delivery is a business decision, not a testing step. If someone has to manually test the build before clicking it, the pipeline is not done yet.

---

## 4. How a Change Moves Through a CD Pipeline

The most important rule in CD is **build once, deploy many**. The pipeline builds one artifact, usually a container image tagged with the git commit SHA, and promotes that exact artifact from staging to production. Only the configuration changes between environments.

![Flow of one change in two rows. Top row from left to right: commit, merged to main. Build and test, tag with the SHA. Registry, one artifact, highlighted yellow. Bottom row: staging, the same image. Gate, approve or check, highlighted yellow. Production, the same image going live, in black.](../images/ci-cd-what-is-cd/1796023805438-34679761.png)

*The image that passed staging is byte for byte the image that reaches production.*

- **Artifact:** the built, versioned output: a Docker image, a JAR, a zip. Never rebuilt per environment.
- **Environment:** a target such as staging or production, with its own config, secrets and protection rules.
- **Gate:** a check that must pass before promotion: a manual approval, a smoke test or a wait timer.
- **Rollback:** deploying the previous known good artifact again, which is easy because it still sits in the registry.

---

## 5. A Real CD Pipeline in GitHub Actions

Here is the workflow Dev wrote. It builds and pushes one image, deploys it to staging automatically, then waits at the production environment. Required reviewers are set on the `production` environment under the repository's Settings, Environments page, which is what turns this into Continuous Delivery.

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  contents: read
  packages: write

jobs:
  build:
    runs-on: ubuntu-24.04
    outputs:
      image: ${{ steps.meta.outputs.image }}
    steps:
      - uses: actions/checkout@v4
      - name: Run tests
        run: ./mvnw -B verify
      - name: Log in to GHCR
        uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - name: Set image name
        id: meta
        run: echo "image=ghcr.io/shopkart/checkout:${{ github.sha }}" >> "$GITHUB_OUTPUT"
      - name: Build and push once
        env:
          IMAGE: ${{ steps.meta.outputs.image }}
        run: |
          docker build -t "$IMAGE" .
          docker push "$IMAGE"

  deploy-staging:
    needs: build
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - name: Deploy to staging
        run: ./scripts/deploy.sh staging "${{ needs.build.outputs.image }}"

  deploy-production:
    needs: [build, deploy-staging]
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - name: Deploy to production
        run: ./scripts/deploy.sh production "${{ needs.build.outputs.image }}"
```

*`.github/workflows/deploy.yml`. The production job pauses until a reviewer on the production environment approves it.*

- **on.push.branches:** every merge to main starts the pipeline, so main must always be releasable.
- **outputs.image:** the build job passes the exact image name to later jobs, so nothing is rebuilt.
- **environment:** links a job to a GitHub environment. Protection rules on that environment, such as required reviewers or a wait timer, decide when the job may start.
- **needs:** orders the jobs: production can only run after staging succeeded.

The deploy script is deliberately small. It points the Kubernetes deployment at the new image and waits until the rollout is healthy.

```bash
#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="$1"
IMAGE="$2"

kubectl --context "$ENVIRONMENT" -n shop set image deployment/checkout app="$IMAGE"
kubectl --context "$ENVIRONMENT" -n shop rollout status deployment/checkout --timeout=180s
```

*`scripts/deploy.sh`. If the rollout is not healthy in 180 seconds, the command fails and so does the job.*

In the staging job log, the output looks like this. Your SHA and replica counts will differ.

```plaintext
deployment.apps/checkout image updated
Waiting for deployment "checkout" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 1 old replicas are pending termination...
deployment "checkout" successfully rolled out
```

#### Checking which runs are waiting for approval

```bash
gh run list --workflow deploy.yml --limit 3 --json displayTitle,status,conclusion --jq '.[] | [.displayTitle, .status, .conclusion] | @tsv'
```

*The GitHub CLI lists recent runs. A run paused at a protected environment shows the status `waiting`.*

```plaintext
Add UPI retry on gateway timeout	waiting
Fix GST rounding on invoices	completed	success
Bump Spring Boot to 3.5.6	completed	success
```

---

## 6. Turning Delivery Into Deployment

Moving from Continuous Delivery to Continuous Deployment is often a one line change in the platform: remove the required reviewers from the production environment. The real work is earning the confidence to do it.

- Automated tests that the team actually trusts, including a few end to end smoke tests after each deploy.
- Feature flags, so unfinished work can be merged and deployed while staying switched off for users.
- Gradual rollouts such as canary releases, so a bad change reaches 5% of traffic before 100%.
- Monitoring and alerts that catch a rise in errors within minutes, plus a tested rollback.

> 💡 **The real difference**
> 
> Continuous Delivery and Continuous Deployment use the same pipeline. What separates them is trust. When the team trusts its tests, flags and monitoring more than a person glancing at a dashboard, the approval button stops adding safety and only adds delay.

---

## 7. Dev's Release Night, Replayed Properly

It took Dev's team about five weeks to move the checkout service onto the new pipeline. Here is what a release looks like now.

1. **Merge:** a reviewed pull request lands on main at 3:40 PM on a Tuesday.
2. **Build once:** tests pass and the image `checkout:9f2c41a` is pushed to GHCR in about 7 minutes.
3. **Staging:** the same image rolls out to staging automatically and smoke tests place a test order.
4. **Approve:** the release manager sees the waiting run and approves production in one click.
5. **Roll out:** `kubectl rollout status` confirms all three replicas are healthy.
6. **Roll back if needed:** redeploying the previous SHA takes about 2 minutes, and nobody logs in to a server.

The 37 step wiki page is gone, because every step now lives in `deploy.yml`. The payment variable that was missed on that October night now sits in the environment's config and reaches every pod the same way. Releases went from one every two weeks to three or four a week, each about 12 minutes from merge to production, and the Saturday night shift no longer exists.

---

## 8. Common Myths

**✅ Pros**

- Reality: CD is a set of practices, and a pipeline tool is just where those practices run.
- Reality: Continuous Delivery keeps a human approval, which suits banks and regulated teams well.
- Reality: smaller, frequent releases are usually safer because each one changes less.
- Reality: Kubernetes helps, but CD works for VMs, serverless functions and mobile apps too.

**❌ Cons**

- Myth: installing Jenkins or GitHub Actions means you are doing CD.
- Myth: CD always means code goes to production with no human check.
- Myth: releasing more often means breaking production more often.
- Myth: you need Kubernetes before you can practise CD.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the artifact for each environment | Production runs code that was never tested in staging | Build once, tag with the SHA, promote the same artifact |
| Using the latest tag | Nobody knows which version is live, and rollback is guesswork | Use immutable tags such as the commit SHA |
| Manual testing behind the approval button | Releases queue up and the pipeline stalls | Automate the checks; keep approval as a business decision |
| Config edited by hand on servers | Servers drift apart, like Dev's missing payment variable | Keep config per environment in the pipeline or in Git |
| No post deploy check | A broken rollout is reported as success | Wait for rollout status and run smoke tests |

---

## 10. Interview Questions on This Topic

CD questions come up early in most DevOps and SRE interviews, usually right after the CI questions.

| Question | What a strong answer includes |
|---|---|
| What does CD stand for? | Both meanings, and that the difference is the manual production trigger |
| Delivery vs deployment? | Same pipeline; delivery waits for approval, deployment releases every green build |
| What is build once, deploy many? | One immutable artifact promoted across environments, only config changes |
| How do you add an approval in GitHub Actions? | A job with environment: production and required reviewers on that environment |
| When would you not use Continuous Deployment? | Regulated releases, weak test coverage, release timing tied to business events |

#### A weak answer and a strong one

> CD means continuous deployment, where code is deployed automatically using Jenkins.

> CD can mean Continuous Delivery or Continuous Deployment. Both build one artifact after CI, tag it with the commit SHA and promote it through staging. In delivery, a person approves production; in deployment, every green build goes live. At my last team we used a GitHub environment with required reviewers for production, and rollback was just redeploying the previous SHA in about two minutes.

The strong answer names both meanings, explains the one real difference, mentions build once deploy many and ends with a concrete setup the candidate has used.

---

## 11. Try This Today

You can build a small Continuous Delivery pipeline for free in about 30 minutes using a public GitHub repository.

- **Create:** a public repository with a tiny app and a Dockerfile, or reuse any small project you have.
- **Add environments:** under Settings, Environments, create `staging` and `production`, and add yourself as a required reviewer on production.
- **Write the workflow:** copy the `deploy.yml` above and replace the deploy steps with `echo "deploying $IMAGE"` so no real cluster is needed.
- **Push to main:** watch build and staging finish, see production wait, then approve it from the run page.
- **Then remove:** the required reviewer and push again. You have just switched from Continuous Delivery to Continuous Deployment.

---

## 12. Key Takeaways

- CD means Continuous Delivery or Continuous Deployment, and both start where CI ends.
- In Continuous Delivery a person triggers production; in Continuous Deployment the pipeline does.
- Build one immutable artifact, tag it with the commit SHA and promote the same artifact everywhere.
- Environments, gates and rollout checks turn a risky release night into a short, boring routine.
- Removing the approval button is easy; earning the trust to remove it takes tests, flags and monitoring.
- Next up is **Continuous Integration**, which goes deep into the merge habits and checks that keep main green enough for CD to work.
