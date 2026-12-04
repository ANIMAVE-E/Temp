# Protected Branches

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/protected-branches

A protected branch has rules the host enforces on every push. It is the only part of a process that cannot be skipped.

---

## 1. The Server Checks

![The host checking a push against the branch rules](../images/protected-branches/1785585819401-523445797.png)

```bash
git push origin main
# remote: error: GH006: Protected branch update failed
# remote: error: At least 1 approving review is required.
```

Git has no idea what a protected branch is. The host implements this in the hook that receives your push.

---

## 2. What to Turn On

| Rule | Stops |
|---|---|
| Require a pull request | Direct pushes to main |
| Require approvals | Merging without review |
| Require status checks | Merging a red build |
| Require up to date branch | Merging against a stale base |
| Block force push | Rewriting shared history |
| Block deletion | Removing the branch |

---

## 3. A Real-Life Analogy

A safe with a time lock.

Nobody has to remember the policy or be trusted to follow it under pressure. The mechanism simply will not open early.

---

## 4. Include Administrators

```bash
# GitHub: "Do not allow bypassing the above settings"
```

By default admins push straight through. Rules the most senior people skip are rules the rest of the team learns to ask for exceptions to.

---

## 5. Status Checks

```bash
# require: ci/tests, ci/lint, security/scan
```

Only mark a check as required if it is reliable. A flaky required check trains everyone to look for the bypass, which undermines all the others.

---

## 6. Rulesets

```bash
# GitHub rulesets: apply to a pattern such as release/*
# GitLab: protected branches with allowed push and merge roles
```

Newer ruleset systems apply to patterns rather than one branch at a time, which is what you want for a repository with many release branches.

---

## 7. Leave a Path for Automation

```bash
# allow a named app or team to bypass, for release bots
```

A release bot that cannot push a version bump blocks every release. Grant a narrow, named exception rather than weakening the rule for everyone.

---

