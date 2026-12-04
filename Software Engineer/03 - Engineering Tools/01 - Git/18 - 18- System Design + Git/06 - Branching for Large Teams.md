# Branching for Large Teams

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/branching-for-large-teams

What works for five people breaks at fifty. The changes needed are mostly about reducing how long any branch exists.

---

## 1. Shorter Everything

![Short branches ownership and fast checks keeping trunk green](../images/branching-for-large-teams/1785586812987-747851550.png)

- Branches measured in hours, not days
- Ownership rules so review reaches the right people
- Required checks that are fast and reliable
- Feature flags so incomplete work can still merge

---

## 2. Why Long Branches Get Worse With Scale

```bash
git rev-list --left-right --count origin/main...HEAD
```

With fifty developers, main moves fifty times faster. A branch open for a week has diverged as much as a month's worth would on a small team.

---

## 3. A Real-Life Analogy

A busy junction.

At low traffic, people can judge gaps themselves. At high traffic you need signals, lanes and short waits, or nothing moves.

---

## 4. Merge Queues

```bash
gh pr merge --auto --squash
```

With enough pull requests, two that each pass individually can break main together. A merge queue tests the combined result before merging, one at a time.

GitHub, GitLab and Mergify all offer this and it is essentially required past a certain rate.

---

## 5. Keep Required Checks Fast

```bash
# under 10 minutes, or people work around it
```

A twenty minute required check means branches sit waiting and get stale. Move the slow tests to a nightly run against main.

---

## 6. Ownership

```bash
# CODEOWNERS
/services/payments/   @payments-team
/packages/core/       @platform-team
```

Without it, review requests go everywhere and nothing gets reviewed properly. With it, the right two people are asked and the rest are not.

---

## 7. Automate the Conventions

```bash
# branch name rules in the host
# commitlint on messages
# auto-delete branches on merge
# stale branch cleanup
```

At fifty people, anything that relies on everyone remembering will not happen. Encode the conventions or accept that they are optional.

---

