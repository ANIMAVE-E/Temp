# Long-lived Branches

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/long-lived-branches

A branch open for weeks drifts away from main a little at a time. By the end, merging it is a bigger job than writing it was.

---

## 1. Divergence Compounds

![A branch and main drifting apart until the merge is painful](../images/long-lived-branches/1785575213116-604090682.png)

```bash
git rev-list --left-right --count main...feature/big-rewrite
# 247   38
# main is 247 ahead, your branch has 38 commits
```

Every commit on main is a chance for a conflict. Two hundred of them means the merge is no longer a merge, it is a rewrite.

---

## 2. A Real-Life Analogy

Two people editing separate copies of the same document for a month.

Each version makes sense on its own. Combining them means reading both from the start and deciding line by line which one wins.

---

## 3. Where They Are Legitimate

- `main` and `develop` in a Git Flow team
- Release branches for versions still under support
- A vendor branch tracking an upstream project

These are long lived by design and receive merges regularly, which keeps them from drifting silently.

---

## 4. Keeping One Current

```bash
git checkout feature/big-rewrite
git fetch origin
git rebase origin/main        # or merge, if it is shared

git merge origin/main         # shared branch, do not rebase
```

Doing this daily turns one enormous conflict into a series of small ones, each in context and each easy to resolve.

---

## 5. Split the Work Instead

```bash
# instead of one branch for six weeks
git checkout -b refactor/extract-payment-interface
# merge
git checkout -b feature/new-payment-provider
# merge
```

Most long branches are several changes that were never separated. Landing the refactor first, on its own, makes the feature branch small enough to review.

---

## 6. Feature Flags

```bash
if (featureFlags.newCheckout) {
  return newCheckout(cart);
}
return legacyCheckout(cart);
```

A flag lets incomplete work merge into main without being visible to users. The branch stays short and the feature stays hidden, which is the trade trunk based development is built on.

---

## 7. Know When to Give Up

```bash
git diff main...feature/six-month-branch --stat | tail -1
# 412 files changed, 18294 insertions(+), 9021 deletions(-)
```

Past a certain size, reapplying the ideas onto a fresh branch is faster than merging. It feels like wasted work and it is usually the shorter path.

---

