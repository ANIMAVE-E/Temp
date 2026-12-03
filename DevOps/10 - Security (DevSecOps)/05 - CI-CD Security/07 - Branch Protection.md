# Branch Protection

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-branch-protection

Manav was the only platform engineer at a payroll software startup in Pune. Twenty two developers pushed to one GitHub repository, and a pipeline deployed the `main` branch to production about six minutes after every change. It felt fast, right up to a Thursday evening in March, the busiest week of the financial year.

At 7:40 PM a developer finished a messy rebase, saw the push rejected, and typed `git push --force origin main` to get past it. Nine commits from three teammates vanished, including a fix for the new tax slabs. Six minutes later the pipeline shipped the old code, and payslips for 412 client companies were calculated with last year's rules. Recovery took five hours, a teammate's laptop that still had the commits, and a lot of apologetic emails.

In the post mortem the CTO asked Manav a harder question. If a tired developer could rewrite production history by accident, what could a stolen GitHub token do on purpose? Any of the 22 accounts, plus two contractor accounts, could push straight to `main` and get code into production with nobody looking. The answer to both problems was the same feature, and Manav had never switched it on.

![Map of this topic. A black header node reads Branch Protection and points to six parts. What it is, rules on key branches. Why it matters, main is production. The key rules, reviews and checks. GitHub rulesets, JSON and gh api. CODEOWNERS, the right reviewers. And interview questions, what they really ask.](../images/security-devsecops-branch-protection/1796026196493-810839396.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Branch Protection Is

> 💡 **In one line**
> 
> Branch protection is a set of server side rules on important branches like main that decide who can change them and how, for example only through a reviewed pull request whose checks have passed, with force pushes and deletion blocked.

The key words are **server side**. A Git hook on a laptop can be skipped with one flag. Branch protection lives on GitHub, GitLab, Azure Repos or Bitbucket, so the server refuses the update no matter what the client sends. A developer, an admin or an attacker holding a stolen token all hit the same wall.

Each platform names it a little differently. GitHub has classic **branch protection rules** and the newer **rulesets**. GitLab calls them **protected branches** with merge request approval rules. Azure Repos uses **branch policies**, and Bitbucket uses **branch restrictions** plus merge checks. The ideas are the same everywhere.

---

## 2. Why This Is a CI/CD Security Control

In most teams, the default branch is a promise: whatever is on `main` is safe to deploy. Continuous delivery turns that promise into automation. So anyone who can write to `main` can effectively deploy to production, and a branch with no rules is a production server with no login.

- **Insider mistakes:** force pushes, accidental merges of half done work, deleted branches.
- **Stolen credentials:** a leaked personal access token or SSH key is enough to push malicious code if nothing else is required.
- **Pipeline poisoning:** edits to `.github/workflows/` or a Jenkinsfile can steal secrets.
- **Skipped quality gates:** tests and security scans only help if a failing result actually blocks the merge.

This is also why supply chain frameworks such as SLSA and the OpenSSF Scorecard look at source controls. Scorecard has a Branch-Protection check that scores a repository on exactly the rules in the next section.

---

## 3. The Rules That Matter

You do not need every option on day one. These are the rules that close most real gaps, using GitHub names, with the closest idea on other platforms.

| Rule | What it stops | Typical setting |
|---|---|---|
| Require a pull request | Direct pushes that nobody reviews | On for main and release branches |
| Required approvals | One person shipping alone | 1 for small teams, 2 for payment or auth code |
| Dismiss stale approvals | Approve, then push new code after | On |
| Approval of the most recent push | The PR author approving their own last change | On |
| Require code owner review | Infra or tax logic changed without the experts | On, with a CODEOWNERS file |
| Required status checks | Merging with red tests or failed scans | Build, tests, SAST, secret scan |
| Require branches to be up to date | Green on an old base, broken after merge | On, or use a merge queue |
| Block force pushes | Rewriting history, Manav's incident | Always on |
| Restrict deletions | Deleting main or a release branch | Always on |
| Require signed commits | Commits faked under someone else's name | On where the team can sign |
| Require linear history | Messy merge commits that hide changes | Optional, team preference |
| Do not allow bypassing | Admins quietly skipping every rule | On, with a logged break glass path |

![How the server treats a change aimed at main. A black node, a change aimed at main by push, force push or pull request, goes to a yellow node, the server rules engine that checks every ref update. A direct or force push goes to a grey node, rejected with a GH013 rule violation. A pull request goes to a white node, PR gates for reviews, checks and signatures. If all gates pass, it reaches a black node, merge allowed and main stays trusted. If a gate fails, it goes to a white node, merge button blocked, fix and push again.](../images/security-devsecops-branch-protection/1796026197210-431234388.png)

*Every update to a protected branch passes through the same server side rules.*

---

## 4. Setting It Up on GitHub With Rulesets

Rulesets are the newer GitHub model. They can target many branches with patterns, several rulesets can stack, they can be set for a whole organisation, and read access lets anyone see which rules apply. Clicking through Settings works, but keeping the rules in a JSON file means they can be reviewed and reapplied like any other config.

```json
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": [
        "~DEFAULT_BRANCH"
      ],
      "exclude": []
    }
  },
  "bypass_actors": [],
  "rules": [
    {
      "type": "deletion"
    },
    {
      "type": "non_fast_forward"
    },
    {
      "type": "required_linear_history"
    },
    {
      "type": "required_signatures"
    },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 2,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": true,
        "require_last_push_approval": true,
        "required_review_thread_resolution": true
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [
          {
            "context": "build-and-test"
          },
          {
            "context": "sast"
          }
        ]
      }
    }
  ]
}
```

*`ruleset.json`. `~DEFAULT_BRANCH` targets whatever the default branch is. `non_fast_forward` blocks force pushes and `strict_required_status_checks_policy` means the PR must be tested against the latest main.*

```bash
gh api --method POST repos/paydesk/payroll-api/rulesets --input ruleset.json --jq '.id, .name, .enforcement'
gh api repos/paydesk/payroll-api/rules/branches/main --jq '.[].type'
```

*The first call creates the ruleset through the REST API. The second lists every rule that now applies to main, from all rulesets.*

```plaintext
4182736
protect-main
active
deletion
non_fast_forward
required_linear_history
required_signatures
pull_request
required_status_checks
```

Now try the mistake from the story. On a repository with this ruleset, the push fails before anything reaches main. The output looks like this:

```bash
git push --force origin main
```

```plaintext
remote: error: GH013: Repository rule violations found for refs/heads/main.
remote: Review all repository rules at https://github.com/paydesk/payroll-api/rules?ref=refs%2Fheads%2Fmain
remote:
remote: - Cannot force-push to this branch
remote:
remote: - Changes must be made through a pull request.
remote:
To github.com:paydesk/payroll-api.git
 ! [remote rejected] main -> main (push declined due to repository rule violations)
error: failed to push some refs to 'github.com:paydesk/payroll-api.git'
```

> **Note**
> 
> Start a new ruleset with enforcement set to `evaluate` on GitHub Enterprise Cloud, or roll it out on one repository first. You will discover which bots and release scripts were quietly pushing to main before you break them.

---

## 5. CODEOWNERS and Required Checks

Two approvals from anyone is good. Two approvals that include the people who understand the code is better. A `CODEOWNERS` file in `.github/`, the repository root or `docs/` maps paths to the teams that must review them.

```plaintext
*                        @paydesk/backend
/src/payroll/tax/        @paydesk/tax-team
/.github/workflows/      @paydesk/platform
/terraform/              @paydesk/platform
/.github/CODEOWNERS      @paydesk/platform
```

*`.github/CODEOWNERS`. The last matching line wins, so the broad rule goes first. The file protects itself, so nobody can remove the platform team as owner without the platform team approving.*

Required status checks are matched by name. The names in the ruleset must be the job names your CI reports, otherwise the PR waits forever for a check that never arrives. Here is a GitHub Actions workflow whose job names match the ruleset above.

```yaml
name: ci
on:
  pull_request:
    branches: [main]
  merge_group:
permissions:
  contents: read
jobs:
  build-and-test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test
  sast:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - run: pipx run semgrep scan --config p/default --error
```

*`.github/workflows/ci.yml`. The `merge_group` trigger makes the same checks run inside a merge queue. `--error` makes Semgrep exit non zero on findings, which turns the check red.*

---

## 6. GitLab, Azure Repos and Bitbucket

| Platform | Feature name | How you set the basics |
|---|---|---|
| GitHub | Rulesets and branch protection rules | Settings, Rules, Rulesets, or the REST API |
| GitLab | Protected branches and approval rules | Settings, Repository, Protected branches |
| Azure Repos | Branch policies | Minimum reviewers, build validation, comment resolution |
| Bitbucket Cloud | Branch restrictions and merge checks | Repository settings, Branch restrictions |

On GitLab the access levels are numbers: `0` means no one, `30` developers and `40` maintainers. This call protects main so nobody pushes directly, only maintainers merge, and force pushes are off. Code owner approval needs a paid tier.

```bash
curl --request POST \
  --header "PRIVATE-TOKEN: ${GITLAB_TOKEN}" \
  "https://gitlab.com/api/v4/projects/4821/protected_branches?name=main&push_access_level=0&merge_access_level=40&allow_force_push=false&code_owner_approval_required=true"
```

*GitLab REST API. The token needs the Maintainer role on the project.*

A plan detail catches many people. On GitHub, protected branches and rulesets work on public repositories on the free plan, but private repositories need GitHub Pro, Team or Enterprise. Check this before you promise your manager anything.

---

## 7. Manav's Rollout, Done Properly

Manav did not switch everything on at 9 AM on a Monday. The rollout took one week and broke nothing.

1. **Inventory:** listed who and what pushes to main today, and found a release bot and a version bump script.
2. **CI names:** renamed jobs to `build-and-test` and `sast` so the required checks were stable.
3. **CODEOWNERS:** added the tax team for `/src/payroll/tax/` and the platform team for workflows and Terraform.
4. **Ruleset:** applied `protect-main` from JSON with no bypass actors, including admins.
5. **Bots:** moved the version bump to a pull request opened by a GitHub App instead of a direct push.
6. **Break glass:** wrote down that an emergency fix still goes through a PR, with two on call approvers.
7. **Proof:** tried a force push and a direct push from a test account and saw both rejected with GH013.

![The path a change takes once main is protected, in two rows. First row: feature branch, work is pushed. Pull request opened on main. Required checks, tests and SAST, in yellow. Second row: owner review with two approvals, in yellow. Merge queue, retest on main. Main deploys, ships to production, in black.](../images/security-devsecops-branch-protection/1796026198061-489879830.png)

*Code reaches production only after it has been tested, reviewed by owners and retested on the latest main.*

Three weeks later the same tired developer hit a rebase conflict and tried the same force push. GitHub refused it in under a second, the developer opened a PR instead, and payroll ran on time. A month after that, a contractor's token leaked in a public gist. The attacker could clone the repository but could not get a single line into main.

> 💡 **What changed**
> 
> Nobody became more careful. Manav moved the safety from people's memory into the server. Rules that cannot be skipped protect you on the bad days, when people are tired and attackers are lucky.

---

## 8. Common Myths

**✅ Pros**

- Reality: protection is about stolen tokens and pipelines too, not only trust between teammates.
- Reality: with a merge queue and fast checks, protected teams merge many times a day.
- Reality: admins are the most valuable accounts to steal, so rules should apply to them too.
- Reality: a check only counts when it is required; an advisory red cross gets ignored.

**❌ Cons**

- Myth: we trust our developers, so we do not need branch rules.
- Myth: branch protection slows the team down too much.
- Myth: admins need to bypass rules for speed.
- Myth: running tests in CI is the same as requiring them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Protecting main but not release branches | Hotfix branches get pushed to directly | Use a pattern like release/* in the ruleset |
| Required check name does not match the job | Every PR waits forever for a missing check | Copy the exact name shown on a PR's checks list |
| Leaving admins as bypass actors | One stolen admin token skips everything | Empty bypass list, documented break glass |
| No owner for workflow files | A PR edits CI to leak secrets | Put .github/workflows/ under the platform team |
| Keeping stale approvals | Code changes after approval go unreviewed | Dismiss stale approvals and require latest push approval |
| Protecting branches but not tags | Someone moves a release tag to new code | Add a tag ruleset that blocks updates and deletion |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is branch protection and why is it security? | Server side rules, main equals production, stolen tokens and insider mistakes |
| Which rules would you set on main? | PR required, approvals, code owners, required checks, no force push or deletion |
| Rulesets versus classic branch protection? | Patterns, layering, org level rules, visible to readers, evaluate mode |
| How do you handle emergency hotfixes? | Still a PR, fast reviewers on call, logged bypass only if truly needed |
| How do you stop someone editing the CI pipeline in a PR? | CODEOWNERS on workflow files, required owner review, least privilege tokens |

#### A weak answer and a strong one

> Branch protection means you cannot push to main. You have to make a pull request and get it approved.

> Branch protection is a set of server side rules, so even a stolen token or an admin account cannot skip them. On main I require a pull request with two approvals, code owner review for sensitive paths like workflows and Terraform, approval of the latest push, required build and SAST checks against an up to date branch, and I block force pushes and deletion. In my last team a force push wiped nine commits, and a GitHub ruleset made that impossible.

The strong answer names specific settings, links them to a real incident and mentions workflow files as an attack path.

---

## 11. Try This Today

This takes about 20 minutes and is free on a public GitHub repository.

- **Create:** a new public repository with a README and a tiny workflow that runs `echo ok` in a job called `build-and-test`.
- **Protect:** go to Settings, Rules, Rulesets, create a branch ruleset for the default branch, require a pull request, require the `build-and-test` check and block force pushes.
- **Break it:** from your laptop run `git commit --allow-empty -m test` and `git push origin main`, and read the GH013 message.
- **Do it right:** push to a new branch, open a PR, watch the check run and merge only when it turns green.
- **Inspect:** run `gh api repos/OWNER/REPO/rules/branches/main --jq '.[].type'` to list the active rules.

---

## 12. Key Takeaways

- Branch protection enforces rules on the server, so laptops, admins and stolen tokens cannot skip them.
- In continuous delivery, write access to main is effectively production access.
- The core set is: pull request required, approvals, code owners, required checks, no force push and no deletion.
- Keep rules as code with rulesets and the REST API, and make check names match CI job names.
- Protect workflow files, release branches and tags, not only main.
- Next up is **Code Signing (Concept)**, which shows how signatures prove who built a commit or artifact and that nobody changed it on the way to production.
