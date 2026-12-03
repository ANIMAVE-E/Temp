# Continuous Delivery

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-continuous-delivery

Rishi was a platform engineer at a digital lending NBFC in Mumbai. The company served about 2 lakh borrowers through its app, and as a regulated lender it had to keep a clear record of who approved every production change. The release process was built around that rule. Code was frozen on a release branch two weeks before the monthly release, QA ran a three day manual regression, and a change advisory board met every Thursday to sign off.

In August, a rounding bug in the EMI calculator started showing about 1,800 borrowers an EMI that was ₹1 to ₹3 higher than their loan agreement. The fix was four lines and was ready in an hour. Getting it to production took nine days: a hotfix branch, a separate QA cycle, an emergency board meeting and a Saturday deployment. The support team handled more than 600 tickets in that time. Rishi's manager put it bluntly: "We do not have a compliance problem. We have a pipeline problem." The answer was Continuous Delivery.

![Map of this topic. A black header node reads Continuous Delivery. It points to six parts in a dashed box. Always releasable, the core promise. Deployment pipeline, stages and gates. Release candidates, one versioned artifact. A GitLab pipeline, manual production job. Delivery at work, Rishi's 9 day hotfix. And interview questions, what they really ask.](../images/ci-cd-continuous-delivery/1796024127360-263687565.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Continuous Delivery Is

> 💡 **In one line**
> 
> Continuous Delivery is the practice of keeping every change that passes the automated pipeline in a releasable state, so the team can deploy any version to production at any time with one approved, automated step.

In the previous topics you saw that CI keeps main working, and that CD has two meanings. Continuous Delivery is the version that keeps a human decision. Everything up to production is automated: build, tests, packaging, deployment to staging and checks. The production deploy is also automated, but it starts only when an authorised person approves it.

The key promise is **always releasable**. On any day, at any hour, the latest green build of main could go to production. Whether it goes today or on Thursday is a business decision, not a technical one.

> If releasing feels like an event, you are not doing Continuous Delivery yet.

---

## 2. Why Regulated Teams Like Continuous Delivery

Banks, NBFCs, insurance companies and healthcare providers often believe they cannot automate releases because auditors want approvals. Continuous Delivery fits them well, because it keeps the approval and makes it better.

|  | Monthly release train | Continuous Delivery |
|---|---|---|
| Changes per release | Hundreds, frozen for two weeks | One or a few |
| Time from fix to production | Days or weeks | Hours |
| Testing | Manual regression at release time | Automated on every change |
| Approval evidence | Meeting minutes and emails | Recorded in the pipeline: who, when, which commit |
| Hotfix path | Special branch and special process | The same pipeline as every change |
| Rollback | Manual, often rushed | Redeploy the previous candidate in minutes |

Notice the approval row. A pipeline approval records the approver, the time, the exact commit and the test results it was based on. That is stronger audit evidence than minutes from a Thursday meeting.

---

## 3. The Deployment Pipeline

The heart of Continuous Delivery is the **deployment pipeline**: an automated path every change follows from commit to production. Each stage gives more confidence than the last, and a failure at any stage stops the candidate from moving on.

![Deployment pipeline from top to bottom. Commit stage, build, unit tests and scans. Release candidate, an image tagged with the SHA, highlighted yellow. Acceptance stage, API and integration tests. Staging, deploy and smoke test. Approval gate, where a person picks the time, highlighted yellow. Production, the same candidate verified, in black.](../images/ci-cd-continuous-delivery/1796024128080-228471932.png)

*Every stage tests the same release candidate. Only the gate needs a person.*

- **Commit stage:** compiles, runs unit tests and security scans in about 10 minutes, then produces the release candidate.
- **Acceptance stage:** runs slower API and integration tests against the candidate in a test environment.
- **Staging:** deploys the candidate with production like config and runs smoke tests, such as creating a test loan application.
- **Approval gate:** an authorised person approves, ideally with a change ticket linked, and the production job starts.
- **Production:** the same automated script deploys the candidate and waits until it is healthy.

---

## 4. Release Candidates and Versioning

A **release candidate** is the one artifact the pipeline built for a commit. Every later stage tests that artifact, and if it passes everything, that artifact is what goes live. Rebuilding it for production would throw away all the evidence collected about it.

- **Immutable tag:** tag the image with the commit SHA, for example `loans-api:3f9a1c2`. A tag that never moves tells you exactly what is running.
- **Human friendly version:** add a release tag like `v2.9.0` when it is approved, but keep the SHA as the source of truth.
- **Config outside the artifact:** environment specific values such as database URLs come from the environment, never baked into the image.
- **Keep old candidates:** the registry should keep recent candidates, so rollback means deploying an older tag, not rebuilding old code.

> **Note**
> 
> If your staging and production images have different digests, you are not promoting a release candidate. You are building two different things and hoping they behave the same.

---

## 5. A Continuous Delivery Pipeline in GitLab CI

Rishi's team used GitLab. This `.gitlab-ci.yml` builds one image, deploys it to staging automatically and adds a manual production job. Because the manual job is defined in `rules`, the pipeline shows as blocked until someone runs it.

```yaml
stages:
  - build
  - test
  - staging
  - production

variables:
  IMAGE: "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA"

build:
  stage: build
  image: docker:27
  services:
    - docker:27-dind
  variables:
    DOCKER_TLS_CERTDIR: "/certs"
  script:
    - echo "$CI_REGISTRY_PASSWORD" | docker login -u "$CI_REGISTRY_USER" --password-stdin "$CI_REGISTRY"
    - docker build -t "$IMAGE" .
    - docker push "$IMAGE"

acceptance:
  stage: test
  image: python:3.13-slim
  script:
    - pip install -r tests/requirements.txt
    - pytest tests/acceptance -q

deploy_staging:
  stage: staging
  image: alpine/helm:3.16.3
  environment:
    name: staging
    url: https://staging.loans.example.in
  script:
    - helm upgrade --install loans ./chart --kube-context "$KUBE_CONTEXT" -n loans -f chart/values-staging.yaml --set image.tag="$CI_COMMIT_SHORT_SHA" --wait --timeout 5m
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

deploy_production:
  stage: production
  image: alpine/helm:3.16.3
  environment:
    name: production
    url: https://loans.example.in
  script:
    - helm upgrade --install loans ./chart --kube-context "$KUBE_CONTEXT" -n loans -f chart/values-production.yaml --set image.tag="$CI_COMMIT_SHORT_SHA" --wait --timeout 5m
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

*`.gitlab-ci.yml`. `KUBE_CONTEXT` is a CI/CD variable set per environment, pointing at the GitLab agent for Kubernetes.*

- **IMAGE:** built from predefined variables, so each pipeline produces one image tagged with its short SHA.
- **--password-stdin:** keeps the registry password out of the process list and job log.
- **environment:** records every deployment in GitLab under Operate, Environments, with the commit and the person who triggered it.
- **when: manual:** the production job waits for a click. Inside `rules`, a manual job blocks the pipeline until it runs.
- **--wait:** Helm waits until the new pods are ready, so a broken rollout fails the job instead of passing quietly.

When the approved production job runs, the end of its log looks like this. Your revision number and date will differ.

```plaintext
Release "loans" has been upgraded. Happy Helming!
NAME: loans
LAST DEPLOYED: Tue Nov 24 15:42:10 2026
NAMESPACE: loans
STATUS: deployed
REVISION: 37
TEST SUITE: None
```

If the new version misbehaves, rolling back to the previous Helm revision takes one command, run from the same pipeline or a job with the same access.

```bash
helm rollback loans --kube-context "$KUBE_CONTEXT" -n loans --wait
```

*Without a revision number, Helm rolls back to the previous release.*

```plaintext
Rollback was a success! Happy Helming!
```

---

## 6. The Approval Gate Done Right

A plain manual job lets anyone with Developer access click it. Regulated teams need more. In GitLab Premium and Ultimate, a **protected environment** limits who can deploy to production, and **deployment approvals** can require one or more named approvers before the job runs. On GitHub, the same idea is an environment with required reviewers. On the Free tier, restricting who can merge to main plus a manual job still gives a useful basic gate.

What should the approver actually check? Not the code, and not a manual test run. Those were the pipeline's job.

1. Is the pipeline fully green for this exact commit?
2. Is the change ticket linked, with a short description of what changes for users?
3. Is this a sensible time, for example not during the 10 AM EMI collection run?
4. Is someone available to watch dashboards for 30 minutes after the release?

> 💡 **The gate is about timing**
> 
> In Continuous Delivery, the human decides *when*, never *whether it works*. If approvers are reading diffs or clicking through the app before approving, push those checks back into the automated stages, where they run on every change for free.

---

## 7. Rishi's Hotfix, Replayed Properly

Rishi's team moved the lending API onto the new pipeline over six weeks, with the compliance officer reviewing the approval setup. In November, a similar bug appeared: the late fee for one loan product was calculated a day early. This time the path looked very different.

![The hotfix path in two rows. Top row from left to right: bug reported, a wrong late fee. Fix merged with a new test. Same pipeline, no special path, highlighted yellow. Bottom row: staging green, candidate ready. Approved, change ticket linked, highlighted yellow. Live in hours, audit trail kept, in black.](../images/ci-cd-continuous-delivery/1796024128782-304369593.png)

*A hotfix is just a normal change that someone approves quickly.*

1. **11:20 AM:** support reports the wrong late fee; a developer writes a test that reproduces it.
2. **12:05 PM:** the fix and its test are merged to main after review.
3. **12:25 PM:** the pipeline has built `loans-api:3f9a1c2`, passed acceptance tests and deployed to staging.
4. **12:40 PM:** the head of lending operations approves the production deployment with the change ticket linked.
5. **12:47 PM:** Helm reports the release deployed and smoke tests pass in production.

From report to fix in production took under two hours instead of nine days. Normal releases now go out twice a week, each with a handful of changes. When the auditors visited, Rishi exported the deployment history for the production environment: every release, its commit, its approver and its timestamp. The Thursday board meeting still exists, but it now reviews trends instead of signing off individual deployments.

---

## 8. Common Myths

**✅ Pros**

- Reality: Continuous Delivery keeps a human approval, and records it better than meetings do.
- Reality: Continuous Delivery means you can release any time; how often you do is your choice.
- Reality: hotfixes should use the same pipeline, just with a faster approval.
- Reality: the approval is a timing decision; testing happens automatically before it.

**❌ Cons**

- Myth: regulated companies cannot use Continuous Delivery because auditors need sign off.
- Myth: Continuous Delivery means deploying to production many times a day.
- Myth: urgent fixes need a separate, faster process that skips the pipeline.
- Myth: the approver should test the release by hand before approving.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the image for production | Production runs an artifact nobody tested | Promote the same SHA tagged candidate |
| A separate hotfix process | The riskiest changes skip the most checks | Send hotfixes through the normal pipeline |
| Anyone can click the production job | No real control and weak audit evidence | Protected environments or required reviewers |
| Manual testing before approval | Releases queue up and slow down | Automate those checks in earlier stages |
| Deploy job that does not wait | A failed rollout shows as success | Use helm --wait or kubectl rollout status |

---

## 10. Interview Questions on This Topic

Expect these in DevOps interviews, especially at banks, fintechs and large IT services firms with regulated clients.

| Question | What a strong answer includes |
|---|---|
| What is Continuous Delivery? | Every green build is releasable; production deploy is automated but triggered by approval |
| What is a deployment pipeline? | Commit stage, acceptance stage, staging, gate, production, all on one candidate |
| What is a release candidate? | One immutable artifact per commit, promoted unchanged through every stage |
| How do you add an approval in GitLab? | Manual job in rules, plus protected environments and deployment approvals on Premium |
| How do you handle hotfixes? | Same pipeline, test that reproduces the bug, quick approval, rollback ready |

#### A weak answer and a strong one

> Continuous Delivery is when we deploy code to production after testing, with a manager's approval.

> Continuous Delivery means every change that passes the pipeline is a releasable candidate, and production deployment is a single automated step started by an approval. We built one image per commit tagged with the SHA, promoted it through acceptance tests and staging, and used a protected production environment with deployment approvals in GitLab. Hotfixes went through the same pipeline, which cut our fix time from days to under two hours and gave auditors a full deployment history.

The strong answer explains always releasable, the single candidate, how the gate works and a measurable result.

---

## 11. Try This Today

Build a small Continuous Delivery pipeline on a free GitLab.com account in about 30 minutes.

- **Create:** a new blank project on GitLab.com with a simple Dockerfile, for example one based on `nginx:alpine` serving an `index.html`.
- **Add the pipeline:** copy the build job above, and replace the Helm commands in the two deploy jobs with `echo "deploying $IMAGE"`.
- **Push to main:** watch build and staging run on their own, and see the pipeline show as blocked at `deploy_production`.
- **Approve:** click the play button on the production job, then open Operate, Environments and see who deployed which commit.
- **Check the registry:** under Deploy, Container registry, confirm there is exactly one image per commit.

---

## 12. Key Takeaways

- Continuous Delivery keeps every green build releasable, with production deployment started by an approval.
- A deployment pipeline moves one release candidate through commit, acceptance, staging and production stages.
- Tag candidates with the commit SHA and promote them unchanged; never rebuild for production.
- The approval decides timing, and protected environments make it real audit evidence.
- Hotfixes use the same pipeline, which is what makes them fast and safe.
- Next up is **Continuous Deployment**, which removes the approval step entirely and shows what a team needs before it can trust every green build to go live on its own.
