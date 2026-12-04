# Working with Multiple Developers

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/working-with-multiple-developers

Git handles many people on one codebase well. Most of the pain comes from habits rather than from Git.

---

## 1. Three Habits

![Small branches frequent pulls and fast review reducing conflicts](../images/working-with-multiple-developers/1785586812189-874084656.png)

- Keep branches short, so main never moves far underneath you
- Fetch and rebase daily, so conflicts arrive one at a time
- Review quickly, because a waiting pull request is a stale branch

---

## 2. Talk Before Touching the Same Thing

```bash
git log --oneline -5 -- src/auth.js
git blame src/auth.js | head
```

Two people rewriting the same module in the same week is a planning problem, not a merge problem. Thirty seconds of checking who touched it recently prevents a day of reconciliation.

---

## 3. A Real-Life Analogy

A shared kitchen.

It works when everyone cleans up as they go and says what they are cooking. It fails when someone leaves a pan on the hob for a fortnight.

---

## 4. Agree the Basics

```markdown
# CONTRIBUTING.md
- Branch from main, name it type/ticket-description
- Squash merge into main
- Rebase, do not merge main into your branch
- Delete the branch after merging
```

An unwritten convention becomes several conventions within a month. One page settles most of the recurring arguments.

---

## 5. Make main Hard to Break

```bash
# branch protection: pull request required, CI must pass, no force push
```

With many people, a broken main blocks everyone at once. The protection rules are what keep that from happening on a Friday afternoon.

---

## 6. Who Is Doing What

```bash
git fetch --all
git branch -r --sort=-committerdate | head -20
gh pr list
```

Remote branches sorted by date show you what is actually in flight. It is a quicker answer than asking in a channel.

---

## 7. Own the Conflicts You Cause

If you land a large refactor, expect to help the people whose branches it broke. Merging a rename across four hundred files and then going quiet is what makes people dread refactors.

```bash
gh pr list --search "is:open"        # see whose branches will be affected
```

---

