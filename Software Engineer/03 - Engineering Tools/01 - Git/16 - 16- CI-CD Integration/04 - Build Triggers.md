# Build Triggers

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/build-triggers

A trigger decides when a pipeline runs. Getting these right is the difference between fast feedback and a queue of pointless builds.

---

## 1. The Common Ones

![Pushes pull requests tags and schedules starting a build](../images/build-triggers/1785586506893-918342553.png)

| Trigger | Use for |
|---|---|
| Push to a branch | Fast feedback while working |
| Pull request | The gate before merging |
| Push to main | Deploy to staging |
| Tag push | Build and publish a release |
| Schedule | Nightly tests dependency checks |
| Manual | Production deploys |

---

## 2. Do Not Build Everything Twice

```yaml
on:
  push:
    branches: [main]
  pull_request:
```

Without the branch filter, a push to a branch with an open pull request triggers two identical runs. That doubles your queue for no benefit.

---

## 3. A Real-Life Analogy

Deciding what sets off the alarm.

Too sensitive and everyone ignores it. Not sensitive enough and it misses the thing it was installed for.

---

## 4. Path Filters

```yaml
on:
  push:
    paths:
      - 'api/**'
      - '!**.md'
```

On a monorepo, running every test for a documentation change wastes a lot of time. Path filters are the simplest form of only building what changed.

---

## 5. Cancelling Superseded Runs

```yaml
concurrency:
  group: ${{ github.ref }}
  cancel-in-progress: true
```

If someone pushes three times in a minute, only the last one matters. This cancels the earlier runs instead of queueing all three.

---

## 6. Manual for Production

```yaml
on:
  workflow_dispatch:
    inputs:
      version:
        required: true
```

Automatic deploys to staging and a button for production is the usual arrangement. It puts a human decision at the point where mistakes are expensive.

---

## 7. Scheduled Runs

```yaml
on:
  schedule:
    - cron: '0 2 * * *'
```

A nightly run against main catches problems that come from the outside world, such as a dependency that changed or an expiring certificate. Those never show up on a per commit build.

---

