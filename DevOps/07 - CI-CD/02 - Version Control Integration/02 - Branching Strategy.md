# Branching Strategy

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-branching-strategy

Kartik joined a logistics software company in Chennai as its second DevOps engineer. The product tracked about 2 lakh shipments a day for courier partners, and 18 developers worked on it in four squads. On paper there was one repository. In practice there were four ways of working. The routing squad pushed straight to `main`. The billing squad used a `develop` branch. The tracking squad kept `dev`, `qa` and `prod` branches and cherry picked commits between them. Nobody had ever written any of it down.

The cost showed up in two places. The CI config had grown to 14 separate branch rules, and every new branch name needed someone to edit the pipeline. Then in March a fix for wrong delivery charges went straight onto the `prod` branch at 11 PM. It never reached `main`. Three weeks later the next release brought the bug back, and about 6,000 shipments were billed wrongly before anyone noticed. Finance spent two days issuing credit notes.

Kartik's manager asked for a better tool. Kartik asked for one page of rules instead: a single branching strategy the whole team would follow. This lesson is about writing that page.

![Map of this topic. A black header node, Branching Strategy, points to six parts. What it decides: branches, lifetimes and releases. Four common models, from trunk-based to Git Flow. Choosing one, based on how you ship. Pipeline triggers: which branch runs what. Protecting main with rules and checks. And interview questions, what they really ask.](../images/ci-cd-branching-strategy/1796034172874-465490097.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Branching Strategy Actually Is

> 💡 **In one line**
> 
> A branching strategy is a team's written agreement on which long lived branches exist, where new work starts, how long branches may live, how changes reach production and how fixes flow back, so that every developer and the CI/CD pipeline behave the same way.

Git lets you create as many branches as you like and merge them in any direction. Without an agreement, each person picks their own habits, and the pipeline has to guess what each branch means. The previous topic, Git Workflow, covered the daily loop of commit, push and review. A branching strategy sits one level above it and decides the *shape* of the repository.

> A good branching strategy fits on one page, and a new joiner can follow it on day one.

---

## 2. The Questions Every Strategy Answers

Every named model is just a different set of answers to the same six questions. If your team can answer all six in writing, you have a strategy, even without a famous name.

| Question | Why the pipeline cares | Example answer |
|---|---|---|
| Which branches live forever? | Each one needs its own pipeline rules | Only `main` |
| Where does new work start? | Decides the base CI tests against | A short branch from `main` |
| How long may a branch live? | Old branches mean big, risky merges | Two working days at most |
| What gets deployed, and from where? | The deploy job needs a clear trigger | Merge to `main` goes to staging, tags go to production |
| How does a hotfix flow? | A fix must never skip the main line | Fix on `main` first, then release |
| How is a release marked? | Rollback needs a fixed point | An annotated tag like `v2.4.0` |

Kartik's company had different answers for every squad, and the `prod` branch fix failed the fifth question.

---

## 3. The Common Strategies Compared

The next topics cover feature branches, Git Flow and trunk-based development in depth. Here the goal is to see the options side by side.

| Strategy | Long lived branches | Typical branch life | Best fit |
|---|---|---|---|
| Trunk-based development | `main` only | Hours to a day | Teams that deploy many times a day |
| GitHub Flow | `main` only | One to a few days | Web apps and APIs with continuous deployment |
| GitLab Flow (environment branches) | `main` plus `staging`, `production` | Days | Teams that must deploy at fixed times |
| Git Flow | `main` and `develop` | Days to weeks | Versioned releases such as mobile apps |
| Release branches | `main` plus `release/x.y` | Months for each release line | Products that support several versions |

- **Trunk-based development:** everyone integrates into `main` at least once a day. DORA research links it with better delivery performance.
- **GitHub Flow:** described by Scott Chacon in 2011. Branch from `main`, open a pull request, merge after review and green checks, deploy `main`.
- **GitLab Flow:** adds branches that represent environments, and changes flow one way, from `main` to `staging` to `production`.
- **Git Flow:** published by Vincent Driessen in 2010. In 2020 Driessen added a note that teams doing continuous delivery of web apps may be better served by a simpler flow such as GitHub Flow.

---

## 4. Choosing One for Your Team

Popularity is a poor reason to pick a model. Two questions about how you ship decide most of it.

![Decision flow from top to bottom. A black start node asks how do you ship. A yellow question asks whether you deploy daily or more, as a web app or API does. If yes, choose trunk-based development or GitHub Flow, with short branches into main. If no, a second yellow question asks whether many versions are live at once, as with mobile apps, on premise installs or SDKs. If yes, choose release branches or Git Flow, with a branch per supported version. If no, choose GitHub Flow plus tags and release a tagged build.](../images/ci-cd-branching-strategy/1796034174249-707315221.png)

*How you ship decides the strategy far more than team size or fashion.*

Then check the answer against the team itself.

| Signal | Points towards | Why |
|---|---|---|
| Good automated tests, fast CI under 10 minutes | Trunk-based or GitHub Flow | Small merges are only safe when checks are quick and trusted |
| Weekly or fortnightly app store releases | Release branches or Git Flow | You need a frozen branch while the store reviews a build |
| Customers on versions 3.x and 4.x at once | Release branches | Each supported line needs its own fixes |
| Strict change windows, for example banks | GitLab Flow environment branches | The branch shows exactly what each environment runs |

Kartik's company deployed the web app and APIs several times a week and had one Android app for courier riders. The choice was GitHub Flow for everything, plus short lived `release/` branches only for the Android app.

---

## 5. How the Strategy Shapes Your Pipeline

Once the branches mean something, each event maps to one action, and nobody edits the CI file when a new branch appears.

![Flow of a change through the pipeline in two rows. Top row: a pull request into main runs tests and required checks, then merge to main builds and deploys to staging, then a tag such as v2.4.0 marks the release. Bottom row: an approval on the environment acts as a gate, then the production deploy ships the tagged commit, shown in black.](../images/ci-cd-branching-strategy/1796034175320-889583245.png)

*One permanent branch and one tag pattern replace Kartik's 14 branch rules.*

This is the GitHub Actions workflow Kartik wrote for the dispatch API. It lives at `.github/workflows/ci.yml`.

```yaml
name: ci

on:
  pull_request:
    branches:
      - main
  push:
    branches:
      - main
    tags:
      - "v*"

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test

  deploy-staging:
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    needs: test
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v5
      - run: ./scripts/deploy.sh staging "${{ github.sha }}"

  deploy-production:
    if: startsWith(github.ref, 'refs/tags/v')
    needs: test
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - run: ./scripts/deploy.sh production "${{ github.ref_name }}"
```

*Pull requests run tests only. A push to main also deploys to staging. A tag starting with v deploys to production.*

- **`pull_request` with `branches: [main]`:** runs tests for every pull request that targets `main`, whatever the source branch is called.
- **`push` to `main`:** fires after a merge, and the `if` condition makes sure only that event deploys to staging.
- **`tags: ["v*"]`:** a release is a tag, and `github.ref_name` holds its name, such as `v2.4.0`.
- **`environment: production`:** lets you add required reviewers in the repository settings, so a person approves before the job runs.

---

## 6. Auditing and Protecting the Branches

#### See what you really have

Before writing rules, Kartik counted the branches on the remote by their prefix. Run this inside any clone after `git fetch --prune`.

```bash
git fetch --prune origin
git for-each-ref --format='%(refname:lstrip=3)' refs/remotes/origin | grep -v '^HEAD$' | cut -d/ -f1 | sort | uniq -c | sort -rn
```

*`lstrip=3` removes `refs/remotes/origin/`, and `cut` keeps only the prefix before the first slash.*

On the logistics repository it printed this; your counts will differ.

```plaintext
     47 feature
     12 fix
      5 release
      2 hotfix
      1 qa
      1 prod
      1 main
      1 develop
      1 dev
```

Five permanent branches (`main`, `develop`, `dev`, `qa` and `prod`), five release branches and 47 feature branches, many of them months old.

#### Lock down main

A strategy that relies on memory will break at 11 PM. Kartik saved these rules as `protection.json`.

```json
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["test"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
```

*The `test` job must pass, the branch must be up to date with `main`, one approval is needed and nobody can force push.*

```bash
gh api -X PUT repos/shipnest/dispatch-api/branches/main/protection --input protection.json
gh api repos/shipnest/dispatch-api/branches/main/protection --jq '.required_status_checks.contexts[], .required_pull_request_reviews.required_approving_review_count'
```

*Apply the rules with the GitHub REST API through the GitHub CLI, then read them back.*

```plaintext
test
1
```

GitHub also offers **rulesets** under Settings, Rules, which can target patterns such as `release/*` and apply across many repositories in an organisation. GitLab has the same idea as **protected branches**, where you choose who may merge and who may push.

---

## 7. Kartik's Rollout, Step by Step

This is the order Kartik followed over two weeks.

1. **Write the one page:** the six answers from section 2, saved as `BRANCHING.md` in the repository root and linked from the README.
2. **Merge the old long lived branches:** `dev`, `qa` and `prod` were compared with `main`, missing fixes such as the delivery charge fix were merged in, and the branches were deleted.
3. **Simplify the pipeline:** the 14 branch rules became the workflow in section 5.
4. **Protect `main`:** apply the protection rules and turn on automatic deletion of head branches after merge.
5. **Tag every release:** production deploys only from tags like `v2.4.0`, so rollback means deploying the previous tag.
6. **Review after a month:** check branch age and failed deploys, and adjust the page if something does not fit.

> 💡 **What changed**
> 
> The team still used the same Git, the same GitHub and the same people. What changed was that every branch now had one meaning, and the pipeline and branch protection enforced that meaning instead of relying on memory. A late night fix now had to go through main, so it could never be lost again.

Six weeks later the CI config was down from 380 lines to 60, hotfixes took about 25 minutes from commit to production, and no fix has gone missing in a release since.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: the best strategy is the simplest one that matches how you ship.
- Reality: many teams combine models, such as GitHub Flow for services and release branches for a mobile app.
- Reality: a strategy only works when it is written down and enforced by branch protection.
- Reality: environments can be promoted from one tagged build without a branch per environment.

**❌ Cons**

- Myth: Git Flow is the professional choice, so every serious team should use it.
- Myth: one repository must follow exactly one named model with no exceptions.
- Myth: everyone already knows the rules, so documenting them is a waste of time.
- Myth: you need a dev, qa and prod branch to have dev, qa and prod environments.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing production on a branch other than main | The fix vanishes in the next release | Fix on main first, then release or cherry pick to a release branch |
| Choosing Git Flow for a web app that deploys daily | Extra merges and a slow path to production | Use GitHub Flow or trunk-based development |
| One branch per environment with manual cherry picks | Environments drift and nobody knows what runs where | Build once, then promote the same artifact with tags |
| Writing pipeline rules for every branch name | CI breaks whenever someone invents a prefix | Trigger on pull requests to main and on tags |
| Leaving main unprotected | Direct pushes skip tests and review | Require checks and reviews with branch protection or rulesets |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you connect Git habits to delivery speed and risk.

| Question | What a strong answer includes |
|---|---|
| What is a branching strategy? | Agreement on permanent branches, branch life, deploy source, hotfix flow and release marking |
| Git Flow or trunk-based, which is better? | Depends on release style; continuous deployment favours trunk, versioned releases favour release branches |
| How does branching affect CI/CD? | Fewer permanent branches means simpler triggers and smaller, safer merges |
| How do you handle a hotfix? | Fix lands on main first, tagged release, cherry pick to supported release branches |
| How do you enforce the strategy? | Branch protection or rulesets, required checks, required reviews, no force pushes |

#### A weak answer and a strong one

> We use Git Flow because it is the standard branching strategy that most companies follow.

> It depends on how we ship. Our services deploy several times a day, so we use GitHub Flow: short branches, pull requests into a protected main, staging on merge and production on a version tag. Our Android app uses short release branches because the store review takes a day or two. When I joined, a hotfix made on a prod branch was lost in the next release, so we made main the only path for every fix.

The strong answer explains why, names the triggers and ends with a real problem the candidate solved.

---

## 11. Try This Today

Write a branching strategy for a small project in about 30 minutes, using a free GitHub account.

- **Create a repository:** make a public repository with a simple Node.js or Python app and a test.
- **Write BRANCHING.md:** answer the six questions from section 2 in one or two lines each.
- **Add the workflow:** copy the workflow from section 5 and adjust the test commands. Replace the deploy step with an `echo`.
- **Protect main:** add a branch protection rule or ruleset for `main` that requires the `test` check and one pull request.
- **Test it:** try to push directly to `main` and watch it get rejected, then open a pull request, merge it and push a tag like `v0.1.0`.

---

## 12. Key Takeaways

- A branching strategy answers six questions: permanent branches, where work starts, branch life, deploy source, hotfix flow and release marking.
- Pick the strategy from how you ship: frequent deploys favour trunk-based or GitHub Flow, versioned releases favour release branches or Git Flow.
- Fewer permanent branches mean simpler pipeline triggers and smaller merges.
- Every fix must reach main, or it will disappear in the next release.
- Branch protection or rulesets turn the written strategy into rules nobody can skip.
- Next up is **Feature Branches**, which covers the short lived branches where daily work actually happens and how to keep them small.
