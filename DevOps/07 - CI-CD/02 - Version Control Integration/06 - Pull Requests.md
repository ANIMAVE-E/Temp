# Pull Requests

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pull-requests

Ishita was a backend engineer at a travel booking startup in Gurugram with about 25 developers. Code review happened in a Slack channel: someone pasted a branch name, someone else said "looks fine", and whoever wrote the code merged it. The repository had no rules on `main`, so anyone could merge anything, even with tests failing.

One Friday a change to the refund calculator was merged while its test job was still red. The author thought the failure was a flaky test. It was not. Over the weekend, cancelled bookings were refunded the full fare plus the convenience fee twice, and by Monday about 410 customers had received ₹3.2 lakh more than they should have. The finance team spent two weeks recovering what it could.

At the same time, honest pull requests were waiting three days for a review because nobody knew who should look at them. Ishita was asked to fix both problems. This lesson is the process that came out of it.

![Map of this topic. A black header node, Pull Requests, points to six parts. What a PR is: a reviewed merge proposal. The PR lifecycle: draft, review, merge. Template and CODEOWNERS: the right reviewers. CI on every PR: checks before humans. Rules on main: Ishita's refund bug. And interview questions, what they really ask.](../images/ci-cd-pull-requests/1796024319666-383150247.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pull Request Actually Is

> 💡 **In one line**
> 
> A pull request is a proposal to merge one branch into another, where automated CI checks and human reviewers examine the change before it is allowed to reach the target branch.

GitHub, Bitbucket and Azure Repos call it a **pull request**. GitLab calls the same thing a **merge request**. The name comes from asking the maintainers to *pull* your changes into their branch.

A pull request is three things at once: a diff showing exactly what changes, a conversation about that diff, and a gate where your CI pipeline and your team's rules decide whether the merge can happen. In every branching model from the last two topics, Git Flow and trunk-based development, the pull request is how code actually moves.

---

## 2. What a Good Pull Request Looks Like

| Part | Weak version | Good version |
|---|---|---|
| Size | 2,000 lines across 40 files | Under about 400 lines, one purpose |
| Title | "changes" | "fix: stop double fee in refund calculator" |
| Description | Empty | What changed, why, how it was tested, risks |
| Tests | "tested locally" | New or updated tests that run in CI |
| Evidence | None | Screenshot, log line or API response for behaviour changes |
| Links | None | Ticket ID and any related pull requests |

Size matters most. Studies of code review, including a widely cited one at Cisco, found reviewers catch far fewer problems once a review goes past a few hundred lines. A small pull request gets a real review; a huge one gets a quick approval.

---

## 3. The Pull Request Lifecycle

![Pull request lifecycle in two rows. Top row: push a branch with a small, focused change, then open a PR, as a draft first if unsure, then CI runs lint, tests and scans, highlighted in yellow. Bottom row: review with comments, fixes and approval, in yellow, then merge to main and delete the branch, in black.](../images/ci-cd-pull-requests/1796024320502-49925875.png)

*Machines check first, then people review, then the merge happens.*

The GitHub CLI, `gh`, handles the whole lifecycle from a terminal. Here is Ishita's fix for the refund bug.

```bash
git switch -c fix/refund-double-fee
git commit -am "fix: stop double convenience fee in refunds"
git push -u origin fix/refund-double-fee
gh pr create --draft --base main --title "fix: stop double convenience fee in refunds" --body-file pr-body.md
gh pr checks
gh pr ready
gh pr view --web
```

*Open as a draft, check CI, mark ready for review, then open it in the browser.*

A **draft** pull request runs CI but cannot be merged and does not ask code owners for review. It is the right way to share work early. `gh pr checks` shows the status of every check. On the first push it looked roughly like this; your check names and times will differ.

```plaintext
Some checks were not successful
0 cancelled, 1 failing, 1 successful, 0 skipped, and 0 pending checks

   NAME                       DESCRIPTION  ELAPSED  URL
X  pr-checks/test (pull_request)            2m14s    https://github.com/example-org/booking-api/actions/runs/1187/job/1
✓  pr-checks/lint (pull_request)            38s      https://github.com/example-org/booking-api/actions/runs/1187/job/2
```

After fixing the test and pushing again, a reviewer approves and the author merges.

```bash
gh pr review 482 --approve --body "Checked the fee rule and the new test cases"
gh pr merge 482 --squash --delete-branch
```

*The first command is run by the reviewer. `--squash` turns the branch into one commit on main; the next topic compares merge methods.*

---

## 4. Templates and CODEOWNERS

Two small files fixed most of Ishita's "who reviews this?" problem.

#### A pull request template

GitHub fills every new pull request description from `.github/pull_request_template.md`. GitLab uses files in `.gitlab/merge_request_templates/`.

```plaintext
## What changed

## Why

## How it was tested
- [ ] Unit tests added or updated
- [ ] Tested on staging

## Risk and rollback

Ticket:
```

*.github/pull_request_template.md*

#### CODEOWNERS

A `CODEOWNERS` file maps paths to people or teams. When a pull request touches those paths, the owners are asked to review automatically. The last matching line wins.

```plaintext
*                      @example-org/backend
/src/refunds/          @example-org/payments
/src/pricing/          @example-org/payments
/infra/                @example-org/platform
/.github/workflows/    @example-org/platform
```

*.github/CODEOWNERS. A change to `src/refunds/` now always reaches the payments team.*

> **Note**
> 
> CODEOWNERS only suggests reviewers until a rule on main says code owner approval is required. Section 6 turns that on.

---

## 5. CI on Every Pull Request

Machines should check the boring things before any human spends time. This workflow runs on pull requests into `main`, skips drafts until they are ready, and uses a read only token.

```yaml
name: pr-checks

on:
  pull_request:
    branches: [main]
    types: [opened, synchronize, reopened, ready_for_review]

permissions:
  contents: read

concurrency:
  group: pr-${{ github.event.pull_request.number }}
  cancel-in-progress: true

jobs:
  lint:
    if: github.event.pull_request.draft == false
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint

  test:
    if: github.event.pull_request.draft == false
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test
```

*.github/workflows/pr-checks.yml*

- **types:** `synchronize` reruns CI on every new push to the branch, and `ready_for_review` starts it when a draft is marked ready.
- **permissions:** the job token can only read the repository, so a compromised dependency cannot push code.
- **concurrency:** cancels the older run when a new commit arrives, saving runner minutes.

> 💡 **pull_request vs pull_request_target**
> 
> `pull_request` runs the PR's code with a limited token and no secrets for forks. `pull_request_target` runs in the context of the base branch with secrets and a write token. Never check out and run untrusted PR code inside `pull_request_target`; that is a well known way repositories get compromised.

---

## 6. Rules That Protect Main

CI alone did not stop the refund bug, because nothing forced anyone to wait for it. On GitHub, **rulesets** (or the older branch protection rules) make the checks and reviews mandatory.

![Merge gate, top to bottom. A black node, merge button pressed on a PR into main, leads to the yellow question: required checks green, test and lint? If no, merge blocked, fix and push again, in grey. If yes, the next yellow question: code owner approved after the last push? If no, merge blocked. If yes, the white question: threads resolved, no open comments? If no, merge blocked. If yes, the final black node: merge allowed and main stays safe.](../images/ci-cd-pull-requests/1796024321165-918349566.png)

*Every rule must pass. Any no blocks the merge.*

```json
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] }
  },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 1,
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
        "required_status_checks": [{ "context": "test" }, { "context": "lint" }]
      }
    }
  ]
}
```

*ruleset.json, applied with `gh api --method POST repos/example-org/booking-api/rulesets --input ruleset.json` by a repository admin.*

- **deletion and non_fast_forward:** nobody can delete `main` or force push over it.
- **dismiss_stale_reviews_on_push:** an approval is cleared when new commits arrive, so the approved code is the merged code.
- **require_last_push_approval:** the person who pushed last cannot be the one who approves it.
- **required_status_checks:** `test` and `lint` must pass, and strict mode requires the branch to be up to date with main first.

GitLab has the same ideas as protected branches, merge request approval rules and the "pipelines must succeed" setting. Azure Repos calls them branch policies.

---

## 7. Reviewing Well, on Any Platform

|  | GitHub | GitLab | Azure Repos | Bitbucket Cloud |
|---|---|---|---|---|
| Name | Pull request | Merge request | Pull request | Pull request |
| CLI | `gh pr` | `glab mr` | `az repos pr` | Web UI or REST API |
| Required reviews and checks | Rulesets, branch protection | Protected branches, approval rules | Branch policies | Merge checks, branch restrictions |
| Auto reviewer assignment | CODEOWNERS | CODEOWNERS | Automatically included reviewers policy | Default reviewers |

Whatever the platform, a useful review checks correctness, tests, security (secrets, input validation, permissions), readability and whether the change fits the design. Style and formatting should be left to linters. Comments should be specific and kind: "this rounds before applying the fee, so ₹99.50 becomes ₹100 twice" helps; "this is wrong" does not.

**✅ Pros**

- Reality: CI handles style and known checks, so humans can focus on logic and design.
- Reality: small pull requests get faster and more careful reviews.
- Reality: rules on main are about safety for everyone, not distrust of one person.
- Reality: a review is a conversation; authors can push back with reasons.

**❌ Cons**

- Myth: a human review makes automated checks unnecessary.
- Myth: one big pull request is quicker than several small ones.
- Myth: senior engineers should be allowed to skip review.
- Myth: the reviewer is always right and the author must accept every comment.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Merging with a red check because it "looks flaky" | Real bugs ship, like the double refund | Required checks; fix or quarantine flaky tests properly |
| Huge pull requests | Rubber stamp approvals, slow reviews | Split into small pull requests of one purpose each |
| Empty descriptions | Reviewers guess what and why | Use a template: what, why, testing, risk |
| Pushing new commits after approval without re review | Unreviewed code reaches main | Dismiss stale reviews and require last push approval |
| Running fork PR code in `pull_request_target` | Secrets leak, repository can be taken over | Use `pull_request` for untrusted code |
| Arguing about formatting in comments | Slow, tiring reviews | Let Prettier, Black or a linter decide in CI |

---

## 9. Interview Questions on This Topic

Interviewers use pull requests to test both CI knowledge and how you work with a team.

| Question | What a strong answer includes |
|---|---|
| What is a pull request and why use one? | Merge proposal with diff, discussion and a gate of CI plus review |
| How do you stop failing code from reaching main? | Required status checks and approvals through rulesets or branch protection |
| What is CODEOWNERS? | Path to owner mapping that auto requests reviews and can be required |
| What makes a good pull request? | Small, one purpose, clear description, tests, evidence |
| pull_request vs pull_request_target? | Base context with secrets vs PR context; never run fork code with secrets |

#### A weak answer and a strong one

> A pull request is how you ask someone to merge your code, and they approve it.

> A pull request proposes merging a branch into main. CI runs lint and tests on every push, CODEOWNERS requests the right reviewers, and a ruleset on main requires green checks, a code owner approval after the last push and resolved threads. I keep them small with a template covering what, why and how it was tested. In my last team this cut review wait from three days to a few hours and stopped red builds being merged.

The strong answer connects the pull request to CI, ownership and enforced rules, and gives a result.

---

## 10. Ishita's Pull Request Process

Ishita rolled out the change in one week, in this order.

1. **Add CI on pull requests:** the `pr-checks.yml` workflow with `lint` and `test` jobs.
2. **Add a template:** every pull request now explains what, why, testing and rollback.
3. **Add CODEOWNERS:** refunds and pricing go to the payments team, workflows go to platform.
4. **Turn on the ruleset:** required checks, one code owner approval after the last push, resolved threads, no force push.
5. **Agree on size:** pull requests over 400 changed lines need a reason in the description.
6. **Set a review target:** first response within four working hours.

A month later the median time to first review was 3 hours instead of 3 days, and the merge button had blocked two more red builds, including one that would have charged GST twice on hotel bookings. Nobody had to remember the rules, because the repository enforced them.

---

## 11. Try This Today

Set up the full gate on a free public GitHub repository in about 30 minutes.

- **Workflow:** add `pr-checks.yml` to a small Node project with a lint and a test script.
- **Files:** add a pull request template and a CODEOWNERS file that names your own username.
- **Rules:** in Settings, Rules, Rulesets, protect the default branch with required checks `lint` and `test` and one approval.
- **Break it:** open a pull request with a failing test and confirm the merge button is blocked.
- **Fix it:** push a fix, run `gh pr checks` until all checks pass, then merge with `gh pr merge --squash --delete-branch`.

---

## 12. Key Takeaways

- A pull request is a merge proposal with a diff, a conversation and a gate.
- Keep pull requests small, with one purpose, a clear description and tests.
- Run CI on every push to a pull request, with a read only token and drafts skipped.
- CODEOWNERS routes reviews to the right people, and rulesets make checks and approvals mandatory.
- Never run untrusted fork code in `pull_request_target`.
- Next up is **Merge Strategies**, which compares merge commits, squash and rebase so you can choose how an approved pull request lands on main.
