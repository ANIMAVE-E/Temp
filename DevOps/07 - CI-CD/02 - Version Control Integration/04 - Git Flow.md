# Git Flow

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-git-flow

Kashvi was the release engineer at a health insurance company in Pune. The team of 22 developers shipped an Android app, an iOS app and a claims backend. App store releases went out every two weeks, and the QA team needed three full days in UAT before each one. Everybody pushed straight to `main`, and for a while that worked.

Then a bug in version 2.7 stopped the claim upload screen for policyholders with more than one family member. Support had 400 tickets by lunch. The fix was four lines, but `main` already held 14 commits of a half built *family floater* feature. There was no clean place to make the fix, so the team shipped it from `main` anyway. About 1,800 users then saw a broken floater screen that was never meant to be visible, and because the app stores take a day or two to review each build, the mess stayed live for most of a week.

In the retro Kashvi said it plainly: the problem was not the bug, it was that the team had no branch that matched what was actually in production. This lesson is about the branching model that gave them one.

![Map of this topic. A black header node, Git Flow, points to six parts. Five branch types: main, develop and the helper branches. Feature and release work with plain git commands. When it fits: versioned releases. Hotfix path: Kashvi's claims bug. CI per branch: staging, UAT and prod. And interview questions, what they really ask.](../images/ci-cd-git-flow/1796023999820-191149623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Git Flow Actually Is

> 💡 **In one line**
> 
> Git Flow is a branching model with two long lived branches, `main` for what is released and `develop` for what is coming next, plus short lived feature, release and hotfix branches that move work between them in a fixed way.

Vincent Driessen described the model in a 2010 blog post called *A successful Git branching model*, and it spread quickly because it gave teams a clear answer to a common question: where does each kind of change go? In 2020 Driessen added a note to the same post saying that for web apps delivered continuously, a simpler workflow is often the better choice. Both parts of that history matter. Git Flow is a real, useful model, and it is also not the default for every team.

Git Flow fits best when you ship **versioned releases** that you cannot undo instantly: mobile apps, desktop software, on premise products, firmware, or anything where customers run version 2.8 for months. That was exactly Kashvi's situation.

---

## 2. The Five Branch Types

| Branch | Created from | Merges into | Lives for | Purpose |
|---|---|---|---|---|
| `main` | Start of the project | Nothing | Forever | Exactly what is in production, every commit tagged |
| `develop` | `main`, once | Release branches | Forever | Integration of finished features for the next release |
| `feature/*` | `develop` | `develop` | Days, ideally | One feature or change |
| `release/*` | `develop` | `main` and `develop` | Until the release ships | Stabilise one version: only bug fixes, version bump |
| `hotfix/*` | `main` or a tag | `main` and `develop` | Hours | Urgent fix to what is live right now |

The original post called the production branch `master`. Today most repositories use `main`, and the model is the same. The key rule is that `main` only ever moves when a release or hotfix is merged, so every commit on it is something that was shipped.

---

## 3. How a Change Travels Through Git Flow

![Flow of one change in two rows. Top row: feature/family-floater, branched from develop, merges into develop, which deploys automatically to staging and is highlighted in yellow. Develop then starts release/2.8.0, which accepts only bug fixes and is tested in UAT. Bottom row: the release merges into main and gets the tag v2.8.0, the production build, shown in black. Finally the release branch merges back so its fixes reach develop.](../images/ci-cd-git-flow/1796024000703-229372904.png)

*A feature reaches production only by riding a release branch.*

A developer starts every piece of work from `develop` on a `feature/` branch and opens a pull request back into `develop`. When enough features are in for the next version, the release manager cuts a `release/` branch. From that moment `develop` is free for the version after, while QA tests the release branch. Fixes found in UAT are committed to the release branch, and when it is approved it is merged into `main`, tagged, and merged back into `develop` so those fixes are not lost.

---

## 4. Features and Releases With Plain Git

You may see the `git flow` command extension in older teams. The original version and the popular AVH edition are no longer maintained, so this lesson uses plain git. Every step below is a normal command that works anywhere.

#### Set up develop once

```bash
git switch main
git pull
git switch -c develop
git push -u origin develop
```

*Create `develop` from `main` and push it. In GitHub or GitLab, protect both branches so changes arrive only through pull requests.*

#### Work on a feature

```bash
git switch develop
git pull
git switch -c feature/family-floater
git add .
git commit -m "feat: add family floater premium screen"
git push -u origin feature/family-floater
```

*Branch from the latest `develop`, commit, push and open a pull request into `develop`.*

When the pull request is approved, it is merged with a merge commit. Git Flow prefers `--no-ff` so the history shows that a group of commits belonged to one feature.

```bash
git switch develop
git merge --no-ff feature/family-floater
git push origin develop
git branch -d feature/family-floater
```

#### Cut and finish a release

```bash
git switch -c release/2.8.0 develop
npm version 2.8.0 --no-git-tag-version
git commit -am "chore: bump version to 2.8.0"
git push -u origin release/2.8.0
```

*`npm version` with `--no-git-tag-version` updates `package.json` without creating a tag. Use whatever bumps the version in your stack.*

After UAT signs off, the release goes to `main` with a tag and back to `develop`.

```bash
git switch main
git merge --no-ff release/2.8.0
git tag -a v2.8.0 -m "Release 2.8.0"
git switch develop
git merge --no-ff release/2.8.0
git push origin main develop v2.8.0
git branch -d release/2.8.0
git log --oneline --graph --decorate -5 main
```

*The last command shows the shape of the history on `main`.*

On Kashvi's repository the output looked like this; your hashes will differ.

```plaintext
*   9c41e2a (HEAD -> main, tag: v2.8.0) Merge branch 'release/2.8.0'
|\
| * 5d7f0b3 fix: correct floater premium rounding
| * 2a9e811 chore: bump version to 2.8.0
| *   b80c6d4 Merge branch 'feature/family-floater' into develop
| |\
| | * 71fa2c9 feat: add family floater premium screen
```

---

## 5. Hotfixes Without Shipping Half Done Work

This is the part of Git Flow that would have saved Kashvi's team. A hotfix branch starts from `main`, which holds only what is live, so unfinished features on `develop` cannot sneak into the fix.

![Hotfix flow from top to bottom. A black node, bug in production: the v2.8.0 claim screen fails. It leads to hotfix/2.8.1, branched from main, in yellow. Then fix and test with CI plus a UAT check. From there two paths: merge into main and tag v2.8.1 to ship, in yellow, and merge into develop so the fix is not lost. Both lead to the final black node: production fixed with no unfinished work shipped.](../images/ci-cd-git-flow/1796024001567-160797254.png)

*A hotfix touches only what is live, then flows back into develop.*

```bash
git switch -c hotfix/2.8.1 v2.8.0
git commit -am "fix: allow claim upload for multi member policies"
git push -u origin hotfix/2.8.1
```

*Starting from the tag makes it explicit which release you are fixing.*

```bash
git switch main
git merge --no-ff hotfix/2.8.1
git tag -a v2.8.1 -m "Hotfix 2.8.1"
git switch develop
git merge --no-ff hotfix/2.8.1
git push origin main develop v2.8.1
```

If a release branch is open when the hotfix lands, merge the hotfix into that release branch instead of `develop`. The release will carry it into `develop` when it finishes.

> **Note**
> 
> Every hotfix gets a patch version: 2.8.0 becomes 2.8.1. That number is what support, QA and the app stores use to talk about the fix, so never reuse a tag.

---

## 6. Wiring Git Flow Into a CI/CD Pipeline

Git Flow becomes really useful when each branch type maps to an environment. Kashvi set up one GitHub Actions workflow for the claims backend:

```yaml
name: gitflow-pipeline

on:
  push:
    branches: [develop, "release/**", "hotfix/**"]
    tags: ["v*.*.*"]
  pull_request:
    branches: [develop, main]

jobs:
  branch-rules:
    if: github.event_name == 'pull_request' && github.base_ref == 'main'
    runs-on: ubuntu-24.04
    steps:
      - name: Only release and hotfix branches may target main
        env:
          HEAD_REF: ${{ github.head_ref }}
        run: |
          case "$HEAD_REF" in
            release/*|hotfix/*) echo "ok: $HEAD_REF" ;;
            *) echo "::error::Only release/* or hotfix/* can merge into main, got $HEAD_REF"; exit 1 ;;
          esac

  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test

  deploy-staging:
    needs: test
    if: github.ref == 'refs/heads/develop'
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh staging

  deploy-uat:
    needs: test
    if: startsWith(github.ref, 'refs/heads/release/') || startsWith(github.ref, 'refs/heads/hotfix/')
    runs-on: ubuntu-24.04
    environment: uat
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh uat

  deploy-production:
    needs: test
    if: startsWith(github.ref, 'refs/tags/v')
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh production
```

*.github/workflows/gitflow-pipeline.yml*

- **branch-rules:** fails any pull request into `main` that does not come from a release or hotfix branch. The branch name is passed through an environment variable, not pasted into the script, which avoids script injection.
- **deploy-staging:** runs on every push to `develop`, so staging always shows the next release in progress.
- **deploy-uat:** runs for release and hotfix branches, which is where QA does its sign off.
- **deploy-production:** runs only for version tags. The `production` environment can require a named approver in the repository settings.

> 💡 **Why tags, not main**
> 
> Deploying production from a tag means the thing you shipped has a name, like v2.8.1. Rollback is redeploying the previous tag, and anyone can run `git show v2.8.1` to see exactly what went out.

---

## 7. When Git Flow Fits and When It Hurts

|  | Git Flow | GitHub Flow | Trunk based development |
|---|---|---|---|
| Long lived branches | `main` and `develop` | `main` only | `main` only |
| Release style | Versioned, scheduled | Deploy after each merge | Many deploys a day |
| Hotfix path | Dedicated hotfix branch from `main` | Normal pull request | Normal small commit, often behind a flag |
| Good fit | Mobile apps, on premise software, several supported versions | Web apps and APIs with simple pipelines | Teams with strong tests and feature flags |
| Main cost | More merges, slower integration | Needs good tests before merge | Needs discipline and flags |

The biggest risk in Git Flow is long feature branches. If a feature branch lives for three weeks, merging it into `develop` becomes painful and continuous integration stops being continuous. Teams that use Git Flow well keep feature branches to a few days and use the release branch only for stabilising, never for new work.

**✅ Pros**

- Reality: Git Flow suits products with versioned, slow to undo releases such as mobile and on premise software.
- Reality: short feature branches merged every day or two keep Git Flow close to real CI.
- Reality: plain git commands handle every step; no extra tool is required.
- Reality: even Driessen recommends simpler flows for continuously delivered web apps.

**❌ Cons**

- Myth: Git Flow is old, so no serious team uses it any more.
- Myth: in Git Flow it is fine for feature branches to live for weeks.
- Myth: you must install the git flow extension to follow Git Flow.
- Myth: Git Flow is the best branching model for every project.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting a hotfix from `develop` | Unfinished features ship with the fix | Branch hotfixes from `main` or the release tag |
| Forgetting to merge a release or hotfix back | The bug returns in the next release | Always merge into both `main` and `develop` |
| Adding new features to a release branch | UAT never stabilises and the date slips | Only bug fixes and version bumps on `release/*` |
| Feature branches that live for weeks | Huge merge conflicts in `develop` | Split work and merge every one or two days |
| Deploying production from `main` without tags | No clear name for what is live, rollback is guesswork | Tag every release and deploy from the tag |
| Using Git Flow for a web app deployed ten times a day | Merges and branches slow every change | Use GitHub Flow or trunk based development |

---

## 9. Interview Questions on This Topic

Branching strategy questions come up in most CI/CD interviews, usually as a comparison.

| Question | What a strong answer includes |
|---|---|
| Explain Git Flow. | main and develop, plus feature, release and hotfix branches, with where each starts and ends |
| Where does a hotfix branch start and where does it merge? | From main or the release tag; merged into main with a new patch tag and into develop or the open release |
| Why merge a release branch back into develop? | Fixes made during stabilisation must reach future releases |
| When would you not use Git Flow? | Continuously deployed web services; prefer GitHub Flow or trunk based development |
| How does Git Flow map to environments? | develop to staging, release and hotfix to UAT, tags to production |

#### A weak answer and a strong one

> Git Flow has a lot of branches like feature and release, and it is used by big companies.

> Git Flow keeps main as exactly what is in production and develop as the next release. Features branch from develop, a release branch is cut for stabilisation and merged into main with a tag, and hotfixes branch from main so unfinished work never ships. Our pipeline deployed develop to staging, release branches to UAT and tags to production. I would use it for our mobile app, but for a web API deployed many times a day I would choose trunk based development.

The strong answer names every branch's start and end, ties branches to environments and shows judgement about when the model does not fit.

---

## 10. Kashvi's Next Hotfix, Done Properly

Two months after the switch, version 2.8.0 had a bug: claims with hospital bills over ₹5 lakh failed validation. This time the team followed the model.

1. **Confirm what is live:** production runs tag `v2.8.0`, and `develop` already holds three features for 2.9.
2. **Branch from the tag:** `git switch -c hotfix/2.8.1 v2.8.0`.
3. **Fix with a test:** one commit changes the limit check and adds a test for a ₹6 lakh claim.
4. **Let CI deploy to UAT:** the hotfix branch triggers `deploy-uat`, and QA checks only the claim flow.
5. **Merge and tag:** into `main` with tag `v2.8.1`, which triggers the production deploy and the app store builds.
6. **Merge back:** into `develop`, so version 2.9 also has the fix.

The fix was in production 40 minutes after the first ticket, and the store builds went for review the same afternoon. Nobody saw an unfinished 2.9 screen, because none of that code was on the hotfix branch.

---

## 11. Try This Today

Practise the whole model in 20 minutes on a free GitHub repository.

- **Create:** a new repository, then a `develop` branch from `main`, and push both.
- **Feature:** make a `feature/hello` branch, add a file, and merge it into `develop` with `--no-ff`.
- **Release:** cut `release/1.0.0`, make one fix commit, merge it into `main`, tag `v1.0.0` and merge back into `develop`.
- **Hotfix:** branch `hotfix/1.0.1` from `v1.0.0`, fix something, tag `v1.0.1` and merge into both long lived branches.
- **Check:** run `git log --oneline --graph --all` and trace each branch's path.

---

## 12. Key Takeaways

- Git Flow uses `main` for what is released and `develop` for what comes next.
- Features branch from `develop`, releases stabilise on `release/*`, and hotfixes branch from `main` or a tag.
- Releases and hotfixes always merge into both `main` and `develop`, with a version tag on `main`.
- Map branches to environments: develop to staging, release and hotfix to UAT, tags to production.
- It fits versioned, slow to undo releases; continuously deployed web apps usually want something simpler.
- Next up is **Trunk-Based Development**, which drops the long lived `develop` branch and has everyone integrate into `main` many times a day.
