# Source Checkout

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-source-checkout

Anaya was the only DevOps engineer at an edtech company in Pune with about 35 developers. Everything lived in one monorepo that was nine years old: the web app, four backend services, the mobile app and a folder of old training videos someone had committed by mistake in 2019. The `.git` folder alone was 4.2 GB. Every pull request triggered a GitHub Actions workflow, and the very first step, the checkout, took close to 6 minutes before a single test ran.

The team ran about 180 pipeline runs a day, so roughly 18 hours of runner time went into downloading the same history again and again. Developers had started pushing fewer, bigger commits just to avoid waiting. Then a well meaning developer changed one setting to speed things up, and the next release went out labelled `v0.0.0-unknown` because the versioning script could no longer see any Git tags. Anaya was asked to make checkout fast without breaking anything else, and that meant understanding what this first step really does.

![Map of this topic. A black header node reads Source Checkout and points to six parts. What checkout does, the exact commit on a fresh runner. Depth choices, shallow, partial and sparse. How it works, fetch and then checkout. Anaya's monorepo, 6 minutes down to 25 seconds. Three CI tools, GitHub, GitLab and Jenkins. And interview questions, what they really ask.](../images/ci-cd-source-checkout/1796024113193-167118454.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Source Checkout Actually Is

> 💡 **In one line**
> 
> Source checkout is the first step of a CI pipeline, where the runner downloads the repository and puts the files of the exact commit that triggered the run into its workspace, so every later step builds and tests that commit and nothing else.

A CI runner is usually a fresh virtual machine or container. It starts with no code at all. Before you can install dependencies, compile or run tests, the code has to arrive on that machine. That arrival is the checkout.

The important word is **exact**. A pipeline is not testing "the main branch". It is testing one specific commit, identified by its SHA, such as `3f9c2a1e`. If two developers push within seconds of each other, each run must check out its own commit. Otherwise a green tick can belong to code that was never tested.

> A pipeline result is only meaningful if you know exactly which commit it ran on.

---

## 2. What Happens During a Checkout

Whether you use GitHub Actions, GitLab CI or Jenkins, the mechanics underneath are plain Git commands. The CI system tells the runner which repository, which ref and which SHA to use, and the runner does the rest.

![Flow of a checkout in two rows. First row: a push of commit 3f9c2a1, the CI event sends the SHA to the runner, and the runner starts an empty workspace with git init. Second row: fetch downloads only the needed objects, highlighted in yellow, checkout writes the files of that SHA, also yellow, and the next steps install, build and test, shown in black.](../images/ci-cd-source-checkout/1796024114072-80086752.png)

*Checkout is just git init, fetch and checkout, driven by the SHA the CI event provides.*

- **Init:** an empty Git repository is created in the workspace, and the remote URL is added with a token so private repos work.
- **Fetch:** only the objects needed are downloaded. With a depth of 1, that is one commit and its files, not years of history.
- **Checkout:** the files for that SHA are written to disk. Often the result is a *detached HEAD*, meaning you are on a commit, not on a local branch.
- **Clean:** on reused runners, leftover files from the previous job are removed so they cannot leak into this build.

Pull requests add one twist. On GitHub, the `pull_request` event checks out a temporary **merge commit** under `refs/pull/42/merge`. That commit is your branch already merged into the target branch, so the tests show what main would look like after merging.

---

## 3. Checkout in GitHub Actions

GitHub Actions does not check out anything by itself. You add the official `actions/checkout` action as the first step.

```yaml
name: ci
on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - name: Show the checked out commit
        run: git log -1 --format='%H %an %s'
```

*A minimal workflow. The permissions block gives the job a read only token, which is all checkout needs.*

Here is a trimmed log of that step on a GitHub hosted Ubuntu runner for a push to main. Your paths and SHA will differ.

```plaintext
Run actions/checkout@v5
Syncing repository: learnhub/platform
Initializing the repository
/usr/bin/git init /home/runner/work/platform/platform
/usr/bin/git remote add origin https://github.com/learnhub/platform
Fetching the repository
/usr/bin/git -c protocol.version=2 fetch --no-tags --prune --no-recurse-submodules --depth=1 origin +3f9c2a1e7b04d55c8a9e2f6d1b3c4a5e6f7d8c9b:refs/remotes/origin/main
Checking out the ref
/usr/bin/git checkout --progress --force -B main refs/remotes/origin/main
Switched to a new branch 'main'
/usr/bin/git log -1 --format=%H
3f9c2a1e7b04d55c8a9e2f6d1b3c4a5e6f7d8c9b
```

Notice `--depth=1` and `--no-tags`. By default the action fetches a single commit and no tags. That is why it is fast, and also why Anaya's versioning script broke. These are the inputs you will actually use:

| Input | Default | When to change it |
|---|---|---|
| fetch-depth | 1 | Set 0 for full history, or a number like 50 for recent history |
| fetch-tags | false | Set true when a step reads tags with a shallow fetch |
| ref | The triggering commit | Check out a different branch, tag or SHA |
| filter | None | blob:none downloads file contents only when needed |
| sparse-checkout | None | List folders to write only part of a big repo |
| submodules | false | true or recursive when the repo uses submodules |
| lfs | false | true when large files are stored with Git LFS |
| persist-credentials | true | false so later steps cannot reuse the token |
| path | Workspace root | Check out a second repo into its own folder |

---

## 4. Checkout in GitLab CI and Jenkins

GitLab CI checks out the code automatically before every job. You control it with predefined variables instead of a step.

```yaml
variables:
  GIT_DEPTH: "10"
  GIT_STRATEGY: fetch
  GIT_SUBMODULE_STRATEGY: none

unit-tests:
  image: node:22
  script:
    - git log -1 --format='%H %s'
    - npm test

release-notes:
  image: node:22
  variables:
    GIT_DEPTH: "0"
  script:
    - git describe --tags --abbrev=0
```

*GIT_DEPTH 0 means full history, and a job level variable overrides the global one.*

- **GIT_DEPTH:** how many commits to fetch. New GitLab projects get a shallow default of 20, set under Settings, CI/CD, General pipelines.
- **GIT_STRATEGY:** `clone` starts fresh every time, `fetch` reuses the existing workspace on that runner and is faster, `none` skips Git entirely for jobs that only use artifacts.
- **GIT_SUBMODULE_STRATEGY:** `none`, `normal` or `recursive`.

The job log shows the checkout before your script runs:

```plaintext
Getting source from Git repository
Fetching changes with git depth set to 10...
Initialized empty Git repository in /builds/learnhub/platform/.git/
Created fresh repository.
Checking out 3f9c2a1e as detached HEAD (ref is main)...
Skipping Git submodules setup
```

In a Jenkins declarative pipeline, the agent does a full `checkout scm` automatically. To control depth, turn that off and check out explicitly with the Git plugin's `scmGit` step.

```groovy
pipeline {
  agent any
  options {
    skipDefaultCheckout()
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scmGit(
          branches: [[name: 'main']],
          extensions: [cloneOption(depth: 1, shallow: true, noTags: true, timeout: 10)],
          userRemoteConfigs: [[url: 'https://github.com/learnhub/platform.git', credentialsId: 'github-app']]
        )
        sh 'git log -1 --oneline'
      }
    }
  }
}
```

*skipDefaultCheckout stops the automatic full clone, and cloneOption makes the explicit one shallow.*

|  | GitHub Actions | GitLab CI | Jenkins |
|---|---|---|---|
| Who triggers checkout | You, with actions/checkout | Runner, before every job | Agent, with checkout scm |
| Default depth | 1 commit | Project setting, 20 for new projects | Full history |
| Skip checkout | Leave out the step | GIT_STRATEGY: none | skipDefaultCheckout() |
| Typical HEAD state | Branch for push, detached for PRs | Detached HEAD | Detached HEAD |

---

## 5. Shallow, Partial and Sparse Clones

Speed comes from downloading less. Git gives you three separate knobs, and they combine well.

| Technique | Git flag | What it skips | Good for |
|---|---|---|---|
| Shallow clone | --depth 1 | Old commits | Most build and test jobs |
| Blobless partial clone | --filter=blob:none | File contents until needed | Big repos where you need history but not old files |
| Sparse checkout | git sparse-checkout set | Folders you do not list | Monorepo jobs that touch one service |
| Full clone | --depth 0 in CI, or no flag | Nothing | Versioning, changelogs, git blame |

You can try all three by hand. This command clones one commit, skips file contents outside the folders you choose, and writes only those folders to disk.

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/learnhub/platform.git
cd platform
git sparse-checkout set services/payments libs/common
git sparse-checkout list
du -sh .git
```

*Sparse checkout uses cone mode by default, so you list folders, not file patterns.*

```plaintext
services/payments
libs/common
38M	.git
```

![Decision diagram. A black node asks what does this job need, with three answers. Just the latest files, for lint, build and unit tests, leads to a yellow node: fetch-depth 1, the default and fastest. One folder of a monorepo, for a single service job, leads to sparse checkout plus a blob filter, only those folders. History or tags, for versioning and changed files, leads to fetch-depth 0, full history and tags.](../images/ci-cd-source-checkout/1796024114881-222258213.png)

*Pick the checkout per job, not once for the whole pipeline.*

---

## 6. When a Job Needs History, Tags or Other Repos

Shallow clones break any step that looks backwards. On a depth 1 checkout, `git describe --tags` fails because no tag is reachable:

```plaintext
fatal: No names found, cannot describe anything.
```

The same problem hits scripts that compare against main to find changed files, tools that compute semantic versions from commit messages, and code coverage tools that blame lines. The fix is to fetch history only in the job that needs it.

```yaml
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
          filter: blob:none
      - name: Work out the version
        run: echo "VERSION=$(git describe --tags --abbrev=0)" >> "$GITHUB_ENV"
```

*Full commit history with a blob filter: every commit and tag arrives, but old file contents do not.*

If you are already on a shallow clone, you can deepen it later inside the job with `git fetch --unshallow` or `git fetch --deepen=50`.

#### Submodules, LFS and private access

- **Submodules:** set `submodules: recursive`. If a submodule is in another private repo, the default token cannot read it, so pass a token or GitHub App token with access through the `token` input.
- **Git LFS:** set `lfs: true` only in jobs that need the large files. LFS files are big, so pulling them in every job wastes time and LFS bandwidth.
- **Credentials:** `persist-credentials: false` removes the token from the local Git config after checkout, so a compromised build script cannot push with it.

> 💡 **The real rule**
> 
> Checkout is not one setting for the whole pipeline. Each job asks for exactly what it needs: lint jobs want one commit, a payments job wants one folder, and only the release job wants every tag.

---

## 7. Anaya's Pipeline, Fixed Properly

Anaya did not just flip `fetch-depth` back. The fix was a checkout per job type.

1. **Measure first:** the job timing showed checkout at 5 minutes 50 seconds, mostly downloading old blobs including the 2019 video folder.
2. **Default jobs:** lint and unit tests went back to the action's default depth of 1.
3. **Service jobs:** each backend service job used a sparse checkout of its own folder plus `libs/common`, with `filter: blob:none`.
4. **Release job:** only this one used `fetch-depth: 0`, so `git describe` found the tags again.
5. **Security:** every checkout got `persist-credentials: false` and the workflow got `contents: read`.
6. **Verify:** each job printed `git log -1 --format=%H` so the logged SHA could be matched against the pull request.

```yaml
  test-payments:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
        with:
          filter: blob:none
          sparse-checkout: |
            services/payments
            libs/common
          persist-credentials: false
      - run: git log -1 --format=%H
```

*The payments job now downloads one commit and two folders.*

Checkout for normal jobs dropped from about 6 minutes to 25 seconds, and the release job took 1 minute 10 seconds with full history. Across 180 runs a day, that gave back more than 16 hours of runner time daily, and the next release was tagged `v4.12.0` as expected.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI runs check out one exact SHA, so the result belongs to that commit only.
- Reality: a depth of 1 is the right default for most jobs, and history is fetched only where needed.
- Reality: checkout settings can and should differ per job in the same pipeline.
- Reality: the token can stay in the Git config after checkout unless you turn that off.

**❌ Cons**

- Myth: CI tests whatever is on the branch at the moment the job starts.
- Myth: a full clone is safer, so every job should use one.
- Myth: checkout is one global setting you configure once.
- Myth: checkout is harmless and has nothing to do with security.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running git pull origin main inside a job | The job tests a newer commit than the one that triggered it | Use the checked out SHA and never pull mid job |
| fetch-depth: 0 on every job | Big repos waste minutes downloading history | Full history only for jobs that read it |
| Shallow clone in the release job | git describe fails and versions come out wrong | fetch-depth: 0 or fetch-tags in that job |
| Forgetting the checkout step in GitHub Actions | Later steps fail with file not found errors | Make actions/checkout the first step |
| Leaving persist-credentials on | Any later script can push with the job token | Set persist-credentials: false |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the checkout step do? | Init, fetch and checkout of the exact triggering SHA into the runner workspace |
| Why use a shallow clone in CI? | Less data and faster jobs, plus which steps break without history |
| What is checked out for a pull request? | A merge commit of the branch into the target, under refs/pull/N/merge |
| How do you speed up checkout in a monorepo? | Shallow depth, blob filter, sparse checkout, per job settings |
| How can checkout be a security risk? | Persisted tokens, broad permissions, untrusted PR code |

#### A weak answer and a strong one

> Checkout clones the repo so the pipeline can use the code. I usually just use the default action.

> Checkout puts the exact commit that triggered the run onto the runner, with git init, fetch and checkout. actions/checkout fetches one commit and no tags by default, which is fast but breaks git describe, so I set fetch-depth 0 only in the release job. In a 4 GB monorepo I used sparse checkout with a blob filter and cut checkout from 6 minutes to 25 seconds, and I turn off persist-credentials so build scripts cannot reuse the token.

The second answer explains the mechanism, names the trade off and backs it up with a measured result.

---

## 11. Try This Today

This takes about 20 minutes on a free public GitHub repository.

- **Create a workflow:** add `.github/workflows/ci.yml` with the minimal workflow from section 3 and push it.
- **Read the log:** open the Actions tab, expand the checkout step and find the `--depth=1` fetch and the SHA.
- **Break it on purpose:** add a step that runs `git describe --tags` after creating a tag, and watch it fail.
- **Fix it:** set `fetch-depth: 0` on that job only and compare the checkout time on both jobs.
- **Bonus:** on your laptop, clone any big open source repo with and without `--depth 1 --filter=blob:none` and compare `du -sh .git`.

---

## 12. Key Takeaways

- Checkout puts the files of the exact triggering commit onto a fresh runner, and every later step depends on it.
- Under the hood it is git init, fetch and checkout, often leaving a detached HEAD.
- actions/checkout fetches one commit and no tags by default; GitLab uses GIT_DEPTH; Jenkins needs cloneOption for shallow clones.
- Shallow, blobless and sparse clones combine to make monorepo checkouts fast.
- Fetch full history only in jobs that need tags or history, and turn off persisted credentials.
- Next up is **Dependency Installation**, which covers how the pipeline installs libraries reliably and quickly once the code is on the runner.
