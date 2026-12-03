# Artifact Retention

*CI/CD › Artifact Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-retention

Arnav ran the platform team at an edtech company in Noida that streamed live classes to about 80,000 students every evening. The monorepo held 40 services, and every pull request built and pushed a Docker image for each service it touched. Nobody had ever deleted anything. After two years the Amazon ECR repositories held 3.8 TB of images, costing around ₹32,000 a month, and GitHub Actions artifacts had quietly filled the organisation's storage quota.

The quota broke first. One Tuesday morning every workflow that uploaded test reports failed, and 60 developers were blocked for half a day. A junior engineer wrote a quick script that deleted every image older than 60 days. It freed 2.9 TB. At 9:05 PM, during peak class time, the cluster scaled up and the new nodes tried to pull the `payments-worker` image. It had not been released in three months, so its image was 95 days old and now gone. The pods sat in `ImagePullBackOff` for 25 minutes while fee payments queued up. Keeping everything had been expensive. Deleting blindly had been worse.

![Map of this topic. In the centre is Artifact Retention. Around it are six parts: what retention is, keep, expire and delete. Retention tiers for release, main and PR builds. CI artifact expiry in GitHub and GitLab. Registry policies, ECR lifecycle rules. Safe cleanup, never delete what is running. And interview questions, what they really ask.](../images/ci-cd-artifact-retention/1796024662360-25211849.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Artifact Retention Means

> 💡 **In one line**
> 
> Artifact retention is the set of rules that decides how long each kind of build output, from test reports to release images, is kept before it expires automatically, balancing storage cost against the need to roll back, debug and audit.

Every pipeline run produces something: test reports, coverage files, compiled binaries, packages and container images. Some of it matters for years, like the image that is in production or a release that an auditor may ask about. Most of it matters for a few days, like the image from a pull request that was closed an hour later.

A retention policy turns that judgement into rules the tools enforce on their own. Done well, storage stays flat while the project grows, and every artifact you might need for a rollback is still there.

> Retention is not about deleting old things. It is about deciding, in advance, what you will never need again.

---

## 2. Why It Matters More Than It Looks

- **Cost:** registries and object storage charge per GB per month. Amazon ECR, for example, charges for every GB stored, and the bill only goes one way without cleanup.
- **Quotas:** GitHub Actions artifact storage counts against your plan, and when it fills up, uploads fail and pipelines go red.
- **Speed and noise:** a repository with 40,000 tags is slow to browse, and engineers pick the wrong image by mistake.
- **Security:** old images carry old vulnerabilities. Fewer stale images means fewer findings to triage.
- **Compliance:** some industries must keep release artifacts for a fixed period. Retention rules must respect that floor.

Here is where artifacts usually live and how retention is controlled in each place.

| Where artifacts live | Default behaviour | How you control it |
|---|---|---|
| GitHub Actions artifacts | Expire after 90 days | retention-days on upload, plus repo or org setting |
| GitLab job artifacts | Expire after 30 days on GitLab.com | artifacts:expire_in per job |
| Jenkins builds | Kept until discarded | buildDiscarder with logRotator in the Jenkinsfile |
| Amazon ECR | Kept forever | Lifecycle policy per repository |
| Google Artifact Registry | Kept forever | Cleanup policies with keep and delete rules |
| Artifactory, Nexus, Harbor | Kept forever | Cleanup or retention policies in the admin UI |
| Amazon S3 build outputs | Kept forever | S3 lifecycle rules to expire or move to cheaper storage |

---

## 3. Retention Tiers: Not Every Artifact Is Equal

The mistake in Arnav's team was treating all images the same, first by keeping all of them and then by deleting all of them by age. A working policy sorts artifacts into tiers.

![Retention tiers from top to bottom. A new artifact, an image or build output, shown in black, splits three ways. A release with tag v2.4.0, highlighted in yellow, is kept for 1 year or what audit needs. A main build with tag sha-9f2c1ab keeps the last 200, and older ones expire. A PR build with tag pr-1182 expires in 14 days because nobody deploys these. All three paths end at the guard rule, shown in black: never delete what runs.](../images/ci-cd-artifact-retention/1796024663126-559904662.png)

*Each tier gets its own clock, and one guard rule sits above all of them.*

| Tier | Example | Typical retention |
|---|---|---|
| Release | v2.4.0 image, signed release zip | 1 year or more, as audit requires |
| Main branch build | sha-9f2c1ab image | Last 100 to 200 builds |
| PR or feature branch | pr-1182 image, preview bundle | 7 to 14 days |
| Untagged images | Old images whose tag moved | 1 to 7 days, after checking they are not running |
| Test reports and logs | JUnit XML, coverage HTML | 7 to 30 days |

The numbers depend on how often you release and how far back you realistically roll back. If you have never rolled back more than five releases, keeping 200 main builds is already generous.

---

## 4. Expiring CI Artifacts in GitHub Actions and GitLab

Set retention where the artifact is created, so nobody has to remember it later. In GitHub Actions, `retention-days` on `actions/upload-artifact` overrides the repository default for that one artifact. It can be shorter than the repository limit, never longer.

```yaml
name: test
on:
  pull_request:
  push:
    branches: [main]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm test -- --reporters=default --reporters=jest-junit
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: junit-report
          path: junit.xml
          retention-days: 7
```

*.github/workflows/test.yml*

The repository default lives under Settings, Actions, General, in the artifact and log retention box. For public repositories it can be 1 to 90 days, and for private repositories 1 to 400 days. Lowering it there affects new artifacts, so set it early.

GitLab uses `expire_in` on each job. By default GitLab also keeps the artifacts of the latest successful pipeline on each branch even after they expire, which protects the one you are most likely to need.

```yaml
stages:
  - test
  - package

unit-tests:
  stage: test
  script:
    - npm ci
    - npm test
  artifacts:
    when: always
    reports:
      junit: junit.xml
    expire_in: 1 week

release-bundle:
  stage: package
  script:
    - npm run build
    - tar -czf web-$CI_COMMIT_TAG.tar.gz dist
  artifacts:
    paths:
      - web-$CI_COMMIT_TAG.tar.gz
    expire_in: 1 year
  rules:
    - if: $CI_COMMIT_TAG
```

*.gitlab-ci.yml*

- **when: always:** uploads the test report even when tests fail, which is exactly when you need it.
- **expire_in: 1 week:** short life for reports nobody reads after the PR merges.
- **expire_in: 1 year:** long life for the release bundle, created only on tag pipelines.

---

## 5. Lifecycle Policies for Container Registries

Images take far more space than reports, so registry rules matter most. An Amazon ECR lifecycle policy is a JSON list of rules. ECR evaluates them by `rulePriority`, lowest number first, and an image matched by a higher priority rule cannot be expired by a lower priority one. That detail is what lets you protect releases.

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Untagged images expire after 3 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 3
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 2,
      "description": "PR images expire after 14 days",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["pr-"],
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 14
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 3,
      "description": "Keep the last 500 releases",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["v"],
        "countType": "imageCountMoreThan",
        "countNumber": 500
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 4,
      "description": "Keep the last 200 main builds",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["sha-"],
        "countType": "imageCountMoreThan",
        "countNumber": 200
      },
      "action": { "type": "expire" }
    }
  ]
}
```

*ecr-lifecycle.json*

Rule 3 looks odd at first, since 500 releases is a lot. It is there for protection. A promoted image carries both `sha-9f2c1ab` and `v2.4.0`. Without rule 3, rule 4 would count it as an old main build and expire it. Because rule 3 matches it first, rule 4 can never touch a release.

Keep the policy in code next to the repository definition. In Terraform it is one resource.

```hcl
resource "aws_ecr_repository" "payments_worker" {
  name                 = "payments-worker"
  image_tag_mutability = "IMMUTABLE"
}

resource "aws_ecr_lifecycle_policy" "payments_worker" {
  repository = aws_ecr_repository.payments_worker.name
  policy     = file("${path.module}/ecr-lifecycle.json")
}
```

*ecr.tf*

Before applying a new policy, run a preview. ECR then lists which images the policy would expire without deleting anything.

```bash
aws ecr start-lifecycle-policy-preview --repository-name payments-worker --lifecycle-policy-text file://ecr-lifecycle.json
aws ecr get-lifecycle-policy-preview --repository-name payments-worker --query 'summary'
```

*The preview takes a little while to finish. Run the second command until the status is COMPLETE.*

```plaintext
{
    "expiringImageTotalCount": 3412
}
```

> **Note**
> 
> If you push multi platform images or attestations, some manifests are untagged on purpose because they belong to an image index. Always read the preview for such repositories before turning on an untagged rule.

---

## 6. Never Delete What Is Running

Lifecycle rules know about tags and ages. They do not know what your clusters are running. Arnav's outage came from that gap: an old image is not the same as an unused image. A safe cleanup job checks real usage first.

![Safe cleanup flow in two rows. First row: list candidates that are old or untagged, then remove digests running in clusters, highlighted in yellow, then remove releases so v tags stay. Second row: produce a dry run report with counts and sizes, then delete and log in a scheduled, reviewed job, shown in black.](../images/ci-cd-artifact-retention/1796024663999-845028915.png)

*Delete only what is old, not running and not a release, and look at the report first.*

This script builds that report for one repository. It reads running digests from the current cluster context, lists untagged images in ECR, and keeps only the difference.

```bash
#!/usr/bin/env bash
set -euo pipefail

repo="${1:?usage: cleanup-report.sh <ecr-repository>}"

kubectl get pods --all-namespaces \
  -o jsonpath='{range .items[*]}{range .status.containerStatuses[*]}{.imageID}{"\n"}{end}{end}' \
  | grep -o 'sha256:[a-f0-9]\{64\}' | sort -u > in-use.txt

aws ecr list-images --repository-name "$repo" \
  --filter tagStatus=UNTAGGED \
  --query 'imageIds[].imageDigest' --output text \
  | tr '\t' '\n' | sort -u > candidates.txt

comm -23 candidates.txt in-use.txt > safe-to-delete.txt
wc -l in-use.txt candidates.txt safe-to-delete.txt
```

*cleanup-report.sh, run once per cluster context. It only reads; deleting is a separate reviewed step.*

On Arnav's production cluster the report looked like this; your counts will differ.

```plaintext
      41 in-use.txt
     386 candidates.txt
     383 safe-to-delete.txt
     810 total
```

Three untagged images were still running. They were old `staging` builds whose tag had moved on, but some pods had started from them and never restarted. A blind untagged rule would have deleted them, and the next restart would have failed exactly like `payments-worker` did.

---

## 7. Arnav's Cleanup, Done Properly

After the outage, Arnav wrote the policy down before touching anything else, then rolled it out in a week.

1. **Agree the tiers:** releases for 1 year minimum, last 200 main builds, PR images for 14 days, test reports for 7 days.
2. **Set CI expiry:** `retention-days: 7` on report uploads and the organisation default lowered from 90 to 30 days.
3. **Write lifecycle rules:** the four rule ECR policy above, stored in Terraform for all 40 repositories.
4. **Preview:** run the lifecycle preview per repository and compare it with the running digest report.
5. **Guard running images:** pods older than the untagged window get restarted onto current tagged images before the untagged rule goes live.
6. **Watch the numbers:** a weekly dashboard of stored GB per repository and failed image pulls.

> 💡 **What changed**
> 
> Arnav did not pick between keeping everything and deleting by age. Each artifact got a tier and a clock, releases were protected by rule order, and nothing that was running could be expired. Storage fell from 3.8 TB to about 700 GB, the monthly bill dropped by over ₹25,000, and there has not been an ImagePullBackOff from missing images since.

---

## 8. Common Myths

**✅ Pros**

- Reality: different artifacts need different lifetimes, so one age limit for everything is wrong.
- Reality: a release image can be old and still be the one running in production.
- Reality: storage cost grows quietly every month until a quota or bill forces a rushed cleanup.
- Reality: rule order and previews let you clean up safely without hand written deletes.

**❌ Cons**

- Myth: delete everything older than 60 days and you are done.
- Myth: if an image is old, nobody is using it.
- Myth: storage is cheap, so retention can wait.
- Myth: cleanup always needs a risky custom script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting by age alone | Rarely released services lose their running image | Tier by tag type and protect running digests |
| No retention on PR images | Thousands of throwaway images pile up | Prefix them pr- and expire after 7 to 14 days |
| Release and build tags on the same image with no release rule | A count based rule expires a release | Add a higher priority rule that matches release tags |
| Applying a policy without preview | Surprise deletions in production repositories | Run the lifecycle preview and read it first |
| Keeping 90 day test reports | Quota fills and uploads start failing | Set retention-days or expire_in on every upload |

---

## 10. Interview Questions on This Topic

Retention questions test whether you think about cost and safety together. Many candidates only talk about one.

| Question | What a strong answer includes |
|---|---|
| How long would you keep build artifacts? | Tiers: releases long, main builds by count, PR builds by days, reports short |
| How do you clean up a container registry? | Lifecycle or cleanup policies in code, previewed, with releases protected |
| How do you avoid deleting a running image? | Compare candidates with running digests from clusters before deleting |
| Default retention in GitHub Actions? | 90 days, configurable per repo and per upload with retention-days |
| What breaks if retention is too aggressive? | Rollbacks, node scale up pulls, audits and debugging old releases |

#### A weak answer and a strong one

> We have a cron job that deletes images older than 30 days so the registry does not get too big.

> We tier artifacts. Release images stay at least a year, main builds keep the last 200, PR images expire after 14 days and test reports after 7. ECR lifecycle rules live in Terraform, with a higher priority rule matching v tags so count rules never expire a release. Before any policy change we run the preview and diff it against running digests from our clusters, because an old image can still be in production.

The strong answer shows both sides: it saves money and it proves nothing running can disappear. Mentioning rule priority and the preview shows real hands on experience.

---

## 11. Try This Today

This takes about 20 minutes and is free on a public GitHub repository.

- **Shorten report life:** add `retention-days: 3` to an `actions/upload-artifact` step and check the expiry date shown on the run summary page.
- **Check the default:** open Settings, Actions, General in the repository and note the current artifact and log retention value.
- **Write a policy:** copy the ECR lifecycle JSON above, adapt the prefixes to your own tag scheme and validate it with `python3 -m json.tool ecr-lifecycle.json`.
- **Find running digests:** on any Kubernetes cluster, even a local kind cluster, run the `kubectl get pods` line from the script and look at the digests it prints.

---

## 12. Key Takeaways

- Retention decides how long each kind of artifact lives before expiring on its own.
- Tier artifacts: releases long, main builds by count, PR builds and reports by days.
- Set expiry where artifacts are created: retention-days in GitHub Actions, expire_in in GitLab.
- Registry lifecycle rules run by priority; a higher priority release rule protects promoted images.
- Old does not mean unused: always remove running digests from a cleanup list and preview first.
- Next up is **Build Docker Images**, which opens the Docker in CI/CD module with how docker build, the build context and BuildKit work inside a pipeline.
