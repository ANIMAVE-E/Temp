# Branch Naming Convention

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/branch-naming-convention

A branch name is read in pull request lists, CI logs and `git branch` output. A convention costs nothing and makes all three scannable.

---

## 1. A Common Shape

![A branch name split into type ticket and description](../images/branch-naming-convention/1785575213418-409574209.png)

```bash
feature/PROJ-142-password-reset
fix/PROJ-198-session-timeout
chore/bump-express
docs/deployment-guide
hotfix/INC-4821-cart-crash
```

Type, ticket, short description. Any part can be dropped as long as the team agrees which.

---

## 2. Why the Type Prefix

```bash
git branch --list "feature/*"
git branch --list "hotfix/*"
```

The prefix makes branches groupable and sortable. Most Git clients also display the slash as a folder, which turns a flat list of eighty branches into something navigable.

---

## 3. A Real-Life Analogy

File names in a shared drive.

Everyone has worked somewhere with final_v2_ACTUAL_final.doc. The convention exists because the alternative is a directory nobody can search.

---

## 4. Include the Ticket

```bash
feature/PROJ-142-password-reset
```

Most issue trackers link the branch, the pull request and the ticket automatically from that identifier. It also answers why does this branch exist without asking anyone.

---

## 5. What to Avoid

```bash
asha-working              # who, not what
fix                        # which fix
temp                       # it is never temporary
Feature/Login              # case, some hosts are case insensitive
feature/add spaces         # spaces need quoting everywhere
```

Stick to lower case, hyphens and slashes. Anything else creates a quoting problem in some script eventually.

---

## 6. Keep It Short

```bash
feature/PROJ-142-add-password-reset-flow-with-email-verification
feature/PROJ-142-password-reset
```

The ticket holds the full description. The branch name only needs to be recognisable in a list, and it appears in a lot of places where width is limited.

---

## 7. Enforcing It

```bash
#!/bin/sh
# .git/hooks/pre-push
branch=$(git rev-parse --abbrev-ref HEAD)
valid='^(feature|fix|hotfix|chore|docs)/[a-z0-9._-]+$'

if ! echo "$branch" | grep -qE "$valid"; then
    echo "Branch name does not match $valid" >&2
    exit 1
fi
```

A hook catches it before the push. Some hosts also support a branch name pattern in their rules, which is better because it cannot be skipped.

---

