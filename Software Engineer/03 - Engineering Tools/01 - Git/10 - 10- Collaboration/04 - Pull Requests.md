# Pull Requests

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-requests

A pull request is a proposal to merge a branch, with a place to discuss it. It is where most team decisions about code actually happen.

---

## 1. What It Is

![A pull request gathering CI results and human review](../images/pull-requests/1785585818763-455909921.png)

```bash
git push -u origin feature/password-reset
gh pr create --title "Add password reset" --body "Closes #142"

gh pr status
gh pr checks
```

Not a Git feature. Git has `git request-pull`, which emails a summary, and everything else is the host.

---

## 2. Write a Real Description

```markdown
## What
Adds a password reset flow: request, email, token, reset.

## Why
Support is resetting passwords by hand, about 30 a week.

## How to test
1. POST /auth/reset with a known email
2. Check the email for the link
3. The token expires after 30 minutes

Closes #142
```

The reviewer needs to know what you were trying to do before they can judge whether the code does it. A one line description makes review much slower.

---

## 3. A Real-Life Analogy

Submitting a planning application.

You explain what you want to build and why. People with an interest comment, conditions get attached, and eventually it is approved or not.

---

## 4. Keep Them Small

A pull request of 50 lines gets a real review. One of 2,000 lines gets approved with looks good to me, because nobody can hold that much in their head.

```bash
git diff main --stat        # check before opening
```

If it is large, look for a refactor that could land on its own first.

---

## 5. Drafts

```bash
gh pr create --draft --title "WIP: new billing"
```

A draft signals that you want early feedback on the approach, not a line by line review. It also stops CI notifications from looking like failures.

---

## 6. Automating the Boring Parts

```bash
# .github/pull_request_template.md
# CODEOWNERS: automatic reviewer assignment
# required status checks in branch protection
```

A template means nobody forgets the test steps. CODEOWNERS means the right person is asked without anyone having to know who that is.

---

## 7. Merging

```bash
gh pr merge --squash --delete-branch
gh pr merge --rebase
gh pr merge --merge
```

Pick one and use it consistently. A repository where some pull requests are squashed and others merged has a history that is hard to read either way.

---

