# Deployment

*CI/CD › GitLab CI (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment

Diya was the only DevOps engineer at a direct to consumer snacks brand in Indore. The online store ran on a small Kubernetes cluster in the AWS Mumbai region, and the GitLab pipeline only built images. Deploying was a shell script that two senior developers ran from their laptops. Nobody could say for sure which version was live. The answer usually came from a Slack message that said "I pushed it, I think".

During the Diwali sale both developers deployed within the same minute. One shipped a cart fix, the other a payment change built on an older branch. For 12 minutes the pods ran two different versions, and about 1,900 checkouts failed. Rolling back took 40 minutes because someone had to dig the previous image tag out of old terminal history. A week later the AWS bill showed ₹18,000 a month for 14 preview environments that nobody had deleted since September. Diya decided that every deploy would go through GitLab, and that GitLab would keep the record.

![Map of this topic. A black header node labelled Deployment points to six parts. Environments, name, url and tier. Review apps, one per merge request. Deployment history, who shipped what and when. Rolling back, re-run an older deploy. Gates and locks, manual and resource_group. And interview questions, what they really ask.](../images/ci-cd-deployment/1796025445003-430310722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment Means in GitLab CI

> 💡 **In one line**
> 
> In GitLab CI, a deployment is a run of a job that declares the environment keyword; GitLab records each such run against a named environment such as staging or production, so you can see what is live, who shipped it and roll back from the UI.

GitLab does not deploy anything by itself. Your job script still does the real work: `kubectl`, `helm`, `rsync`, `aws ecs update-service` or whatever fits your platform. What the `environment` keyword adds is **tracking and control**. Without it, a deploy is just another green job in a long list. With it, GitLab knows that this job changed production, links it to a commit and a person, and gives you buttons to re-deploy or roll back.

The earlier module on deployment strategies covered rolling, blue green and canary releases. This topic is about how GitLab wraps any of those strategies with history, gates and locks.

---

## 2. The environment Keyword

Here is Diya's staging deploy. It uses the GitLab agent for Kubernetes, so the job gets a ready kubeconfig context named after the agent's project and agent name, and no cluster credentials are stored in CI variables.

```yaml
deploy-staging:
  stage: deploy
  image:
    name: alpine/k8s:1.33.4
    entrypoint: [""]
  script:
    - kubectl config use-context "$AGENT_PROJECT:staging"
    - kubectl -n shop-staging set image deployment/shop-api app="$IMAGE"
    - kubectl -n shop-staging rollout status deployment/shop-api --timeout=300s
  environment:
    name: staging
    url: https://staging.example.com
    deployment_tier: staging
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

*A deploy job tied to the staging environment.*

- **name:** the environment name. GitLab creates the environment the first time a job with this name runs.
- **url:** where the running app lives. GitLab shows it as an Open button on the environment and in merge requests.
- **deployment_tier:** one of `production`, `staging`, `testing`, `development` or `other`. GitLab guesses it from common names, but setting it is clearer.
- **on_stop and auto_stop_in:** name the job that tears the environment down and how long it may live. Used for review apps in section 5.
- **action:** `start` is the default. `stop` marks a teardown job, and `prepare`, `verify` and `access` mark jobs that touch an environment without counting as a deployment.

When the job runs, the rollout output in the job log looks like this on a three replica deployment; your names and counts will differ.

```plaintext
$ kubectl -n shop-staging set image deployment/shop-api app="$IMAGE"
deployment.apps/shop-api image updated
$ kubectl -n shop-staging rollout status deployment/shop-api --timeout=300s
Waiting for deployment "shop-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "shop-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "shop-api" successfully rolled out
```

> **Note**
> 
> The rollout status line is what makes the job honest. Without it, the job goes green as soon as Kubernetes accepts the change, even if every new pod then crashes.

---

## 3. What GitLab Records

Open **Operate > Environments** in the project. Each environment shows its latest deployment, the commit, the person who triggered it, the time and the job that did it. Clicking an environment lists every deployment in order, each with Re-deploy or Rollback buttons.

The same history is available over the REST API, which is handy for chat bots and release notes. The token needs the `read_api` scope.

```bash
curl --silent --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://gitlab.com/api/v4/projects/48213907/deployments?environment=production&order_by=created_at&sort=desc&per_page=3" \
  | jq -r '.[] | "\(.iid) \(.status) \(.sha[0:7]) \(.created_at)"'
```

*List the last three production deployments with their status and commit.*

```plaintext
214 success 4f9c2ab 2026-11-27T10:42:18.311Z
213 success 9d01e6c 2026-11-26T16:05:51.920Z
212 failed 77b3a10 2026-11-26T15:48:02.457Z
```

| Keyword or setting | What it does | Tier |
|---|---|---|
| environment:name and url | Tracks deployments and links the live app | Free |
| environment:on_stop, auto_stop_in | Tears down temporary environments | Free |
| when: manual in rules | Job waits for someone to press play | Free |
| resource_group | Only one job in the group runs at a time | Free |
| Protected environments | Only chosen users or groups can deploy | Premium |
| Deployment approvals | Named people must approve before the job runs | Premium |

---

## 4. Gating Production and Deploying One at a Time

![Pipeline flow from top to bottom. Merge to main starts the pipeline. build-image pushes an image tagged with the commit SHA. deploy-staging runs automatically, highlighted in yellow. deploy-production waits for a manual play, also yellow. resource_group allows only one production deploy at a time. Finally the deployment is recorded and visible under Environments, shown as the black outcome node.](../images/ci-cd-deployment/1796025445738-801762383.png)

*Staging deploys on every merge; production waits for a person and a free lock.*

#### Manual gates

Adding `when: manual` inside a `rules` entry makes the job wait for someone to click play. There is a subtle default here. A manual job defined inside `rules` has `allow_failure: false`, so the pipeline shows as blocked until someone acts. A manual job defined with a plain top level `when: manual` defaults to `allow_failure: true`, so the pipeline can show as passed while production was never deployed. For production, the blocked behaviour is usually what you want.

On GitLab Premium, **protected environments** limit who can run the production job, and **deployment approvals** require named approvers first. On the Free tier, the manual gate plus protected branches is a reasonable start.

#### One deploy at a time

`resource_group: production` is the fix for Diya's Diwali collision. GitLab lets only one job in a resource group run at a time across all pipelines in the project. If a second production deploy is triggered while the first is running, it shows *waiting for resource* and starts only after the first finishes.

A related project setting, **Prevent outdated deployment jobs** under Settings > CI/CD, stops an older pipeline's deploy job from overwriting a newer deployment by accident. Deliberate rollbacks from the Environments page still work as long as the option that allows job retries for rollback deployments stays enabled.

---

## 5. Review Apps: One Environment per Merge Request

A review app is a temporary copy of the application for one merge request, so testers and product managers can click through the change before it merges. GitLab supports this with **dynamic environment names**.

```yaml
deploy-review:
  stage: deploy
  image:
    name: alpine/k8s:1.33.4
    entrypoint: [""]
  script:
    - kubectl config use-context "$AGENT_PROJECT:review"
    - >
      helm upgrade --install shop-api ./chart
      --namespace "review-$CI_COMMIT_REF_SLUG" --create-namespace
      --set image.tag="$CI_COMMIT_SHORT_SHA"
      --set ingress.host="$CI_COMMIT_REF_SLUG.review.example.com"
      --wait --timeout 5m
  environment:
    name: review/$CI_COMMIT_REF_SLUG
    url: https://$CI_COMMIT_REF_SLUG.review.example.com
    on_stop: stop-review
    auto_stop_in: 2 days
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"

stop-review:
  stage: deploy
  image:
    name: alpine/k8s:1.33.4
    entrypoint: [""]
  variables:
    GIT_STRATEGY: none
  script:
    - kubectl config use-context "$AGENT_PROJECT:review"
    - helm uninstall shop-api --namespace "review-$CI_COMMIT_REF_SLUG"
    - kubectl delete namespace "review-$CI_COMMIT_REF_SLUG" --ignore-not-found
  environment:
    name: review/$CI_COMMIT_REF_SLUG
    action: stop
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      when: manual
```

*A review app per branch, with a manual stop job and a two day safety net.*

![Review app lifecycle in two rows. First row: a merge request is opened on branch fix-cart, deploy-review creates the environment review/fix-cart, highlighted in yellow, and a link appears in the merge request so testers can click and check. Second row: the merge request is merged or closed, or auto_stop_in passes, then stop-review runs as the on_stop job, also yellow, and the environment is stopped with its namespace deleted, shown as the black outcome node.](../images/ci-cd-deployment/1796025446425-138017118.png)

*on_stop and auto_stop_in make sure preview environments do not live forever.*

- **review/$CI_COMMIT_REF_SLUG:** the slash groups all review apps into one folder on the Environments page, and the slug is a safe lowercase version of the branch name.
- **on_stop:** names the job GitLab runs when the merge request is merged or closed, or when someone clicks Stop.
- **auto_stop_in:** stops the environment automatically after two days, even if nobody remembers. This is what would have saved Diya's ₹18,000.
- **GIT_STRATEGY: none:** the branch may already be deleted when the stop job runs, so the job does not try to fetch it. That is also why its commands are written inline instead of calling a script from the repository.

---

## 6. Rolling Back

Because every deployment is recorded, rollback becomes a click. On **Operate > Environments > production**, find the last good deployment and choose **Rollback environment**. GitLab re-runs that older deploy job with that older commit's variables. In Diya's pipeline the image tag is the commit SHA, so the old job sets the old image, and the rollout finishes in about two minutes.

1. **Confirm the bad version:** the environment page shows deployment 214 with commit `4f9c2ab` went out at 10:42.
2. **Pick the last good one:** deployment 213 with commit `9d01e6c`.
3. **Click Rollback environment** on 213 and watch the job log for *successfully rolled out*.
4. **Fix forward later:** revert or fix the bad commit on main, then deploy again through the normal pipeline.

This only works if every deploy job is *repeatable*: it uses an immutable image tag and does not depend on files that change between runs. A job that deploys `:latest` cannot roll back, because re-running it simply deploys whatever `latest` points to today.

---

## 7. Diya's Pipeline, Done Properly

```yaml
stages:
  - build
  - deploy

variables:
  IMAGE: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA
  AGENT_PROJECT: masala-box/platform/k8s-agents

build-image:
  stage: build
  image: docker:27
  services:
    - docker:27-dind
  script:
    - echo "$CI_REGISTRY_PASSWORD" | docker login -u "$CI_REGISTRY_USER" --password-stdin "$CI_REGISTRY"
    - docker build -t "$IMAGE" .
    - docker push "$IMAGE"
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

.deploy:
  stage: deploy
  image:
    name: alpine/k8s:1.33.4
    entrypoint: [""]
  script:
    - kubectl config use-context "$AGENT_PROJECT:$AGENT_NAME"
    - kubectl -n "$NAMESPACE" set image deployment/shop-api app="$IMAGE"
    - kubectl -n "$NAMESPACE" rollout status deployment/shop-api --timeout=300s

deploy-staging:
  extends: .deploy
  needs:
    - build-image
  variables:
    AGENT_NAME: staging
    NAMESPACE: shop-staging
  environment:
    name: staging
    url: https://staging.example.com
  resource_group: staging
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

deploy-production:
  extends: .deploy
  needs:
    - build-image
    - deploy-staging
  variables:
    AGENT_NAME: production
    NAMESPACE: shop-prod
  environment:
    name: production
    url: https://shop.example.com
    deployment_tier: production
  resource_group: production
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

*Build once, auto deploy to staging, manual and locked deploy to production.*

A hidden `.deploy` template holds the shared script, and each environment only sets its own variables, environment block, resource group and rule. The production job needs both the image and a successful staging deploy, so nothing reaches customers without passing staging first.

> 💡 **What changed**
> 
> Diya removed the laptop script entirely. The next sale had 9 production deploys, all from the pipeline, never two at once thanks to resource_group. One bad release was rolled back from the Environments page in 2 minutes instead of 40, and the 14 forgotten preview environments were replaced by review apps that stop themselves after two days.

---

## 8. Common Myths

**✅ Pros**

- Reality: your script deploys; the environment keyword adds tracking, links and rollback.
- Reality: resource_group is free and prevents overlapping deploys across pipelines.
- Reality: rollback re-runs an older job, so it needs immutable image tags to be safe.
- Reality: review apps cost little when on_stop and auto_stop_in clean them up.

**❌ Cons**

- Myth: GitLab environments deploy your app for you.
- Myth: only paid tiers can stop two deploys running together.
- Myth: the Rollback button works no matter how the deploy job is written.
- Myth: review apps are too expensive for small teams.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploy jobs without environment | No history, no Open link, no rollback button | Add environment:name and url to every deploy job |
| Deploying the latest tag | Rollback re-deploys the same broken image | Tag images with the commit SHA |
| No resource_group on production | Two pipelines deploy at once and mix versions | Set resource_group: production |
| Top level when: manual for production | Pipeline looks green though nothing was deployed | Put when: manual inside rules |
| Review apps without on_stop | Old environments run for months and cost money | Add on_stop and auto_stop_in |
| Stop job that clones the repo | Fails once the branch is deleted | Use GIT_STRATEGY: none and inline commands |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the environment keyword do? | Records deployments per environment, links the URL, enables re-deploy and rollback |
| How do you stop two deploys overlapping? | resource_group, plus Prevent outdated deployment jobs |
| How do you add an approval before production? | when: manual in rules on Free; protected environments and approvals on Premium |
| What is a review app? | Dynamic environment per merge request with on_stop and auto_stop_in |
| How do you roll back in GitLab? | Rollback environment on an older deployment, which needs immutable tags |

#### A weak answer and a strong one

> We deploy using a deploy stage in GitLab and if something breaks we fix it and deploy again.

> Every deploy job declares an environment with a name, a URL and a tier, so GitLab records each deployment and gives us rollback from the Environments page. Staging deploys automatically from main. Production is a manual job inside rules with resource_group: production, so it blocks the pipeline until someone plays it and never overlaps another deploy. Images are tagged with the commit SHA, which makes rollback a re-run of the older job. Merge requests get review apps with on_stop and a two day auto_stop_in. That setup took our rollback from 40 minutes to about 2.

The strong answer names concrete keywords, explains why each one exists and finishes with a measured improvement.

---

## 11. Try This Today

You can practise the GitLab side for free without any cluster. Use a GitLab.com project with shared runners.

- **Create:** two jobs in a deploy stage that only run `echo` commands, one with `environment: name: staging` and one with `environment: name: production`, the second with `when: manual` inside rules.
- **Run:** the pipeline twice with small commits, play the production job each time, then open Operate > Environments and look at the history.
- **Roll back:** production to the first deployment with the Rollback environment button and check which commit the job log shows.
- **Add:** `resource_group: production`, start two pipelines quickly and watch the second production job wait for the resource.
- **Bonus:** make a review job with `review/$CI_COMMIT_REF_SLUG`, `on_stop` and `auto_stop_in: 1 hour` on a merge request branch, then close the merge request and see it stop.

---

## 12. Key Takeaways

- The environment keyword turns a deploy job into a recorded deployment with history, a live link and rollback.
- Your script still does the deploying; GitLab adds tracking, gates and locks around it.
- Use when: manual inside rules for production, and resource_group so deploys never overlap.
- Review apps use dynamic environment names with on_stop and auto_stop_in to clean up after themselves.
- Rollback is a re-run of an older deploy job, so always deploy immutable, SHA tagged images.
- Next up is **Secret Management**, which opens the security module by looking at how the passwords, tokens and keys these deploy jobs depend on should be stored, shared and rotated.
