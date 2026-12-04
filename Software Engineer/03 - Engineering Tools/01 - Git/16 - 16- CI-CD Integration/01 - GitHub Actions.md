# GitHub Actions

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/github-actions

GitHub Actions runs a workflow when something happens in the repository. The configuration lives in the repository, so it is versioned with the code.

---

## 1. A Workflow File

![A push triggering a workflow on a runner](../images/github-actions/1785586506891-729647261.png)

```yaml
# .github/workflows/ci.yml
name: CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm ci
      - run: npm test
```

---

## 2. Triggers

```yaml
on:
  push:
    tags: ['v*']
  pull_request:
    types: [opened, synchronize]
  schedule:
    - cron: '0 2 * * *'
  workflow_dispatch:
```

`workflow_dispatch` adds a manual run button, which is what you want for a deploy workflow.

---

## 3. A Real-Life Analogy

Standing instructions pinned to the door.

Whenever a delivery arrives, do these things in this order. Nobody has to be asked and the instructions are visible to everyone.

---

## 4. Checkout Depth

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0        # full history, needed for changelogs and versioning
```

The default is a shallow clone of one commit. Anything reading history, such as generating release notes or computing a version, needs the full fetch.

---

## 5. Caching

```yaml
- uses: actions/setup-node@v4
  with:
    node-version: 20
    cache: npm

- uses: actions/cache@v4
  with:
    path: ~/.cache
    key: ${{ runner.os }}-${{ hashFiles('**/package-lock.json') }}
```

Caching dependencies usually takes a two minute job down to thirty seconds, which changes how often people are willing to push.

---

## 6. Secrets

```yaml
env:
  API_KEY: ${{ secrets.API_KEY }}

permissions:
  contents: read
```

Secrets are not available to workflows triggered by a pull request from a fork, which is deliberate. Setting minimal `permissions` limits what a compromised action can do.

---

## 7. Required Checks

```bash
gh run list
gh run watch
gh workflow run deploy.yml
```

Marking a workflow as a required status check in branch protection is what turns it from advice into a gate. Only do that for checks that are reliable.

---

