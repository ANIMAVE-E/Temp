# GitLab CI

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/gitlab-ci

GitLab CI reads one file at the root of the repository and builds a pipeline of stages from it.

---

## 1. The File

![A pipeline built from stages](../images/gitlab-ci/1785586506892-960191211.png)

```yaml
# .gitlab-ci.yml
stages:
  - build
  - test
  - deploy

build:
  stage: build
  script:
    - npm ci
    - npm run build
  artifacts:
    paths: [dist/]

test:
  stage: test
  script: npm test

deploy:
  stage: deploy
  script: ./deploy.sh
  only: [main]
```

---

## 2. Stages Run in Order

Every job in a stage runs in parallel, and the next stage starts only when all of them pass. That gives you fast feedback with a clear ordering.

```yaml
test:unit:
  stage: test
test:integration:
  stage: test        # both run at the same time
```

---

## 3. A Real-Life Analogy

A production line with checkpoints.

Several things happen at each station simultaneously. Nothing moves to the next station until everything at this one has passed.

---

## 4. Artifacts and Cache

```yaml
build:
  artifacts:
    paths: [dist/]
    expire_in: 1 week

.cache_template:
  cache:
    key:
      files: [package-lock.json]
    paths: [node_modules/]
```

Artifacts pass between stages. Cache speeds up repeated runs. Confusing the two is the usual reason a pipeline rebuilds everything every time.

---

## 5. Rules

```yaml
deploy:
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: on_success
    - if: $CI_COMMIT_TAG
      when: manual
    - when: never
```

`rules` replaced `only` and `except` and is much more expressive. `when: manual` gives you a button rather than an automatic run.

---

## 6. Environments

```yaml
deploy:staging:
  environment:
    name: staging
    url: https://staging.example.com

deploy:production:
  environment:
    name: production
  when: manual
```

GitLab tracks what is deployed where and offers a rollback button. It is one of the better parts of the product and needs the `environment` key to work.

---

## 7. Merge Request Pipelines

```yaml
workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == "main"
```

Without this, you get two pipelines per push on a merge request. This runs one, against the merged result, which is what you actually want to test.

---

