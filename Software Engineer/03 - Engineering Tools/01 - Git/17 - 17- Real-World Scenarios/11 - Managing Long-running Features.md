# Managing Long-running Features

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/managing-long-running-features

Some features take weeks. Keeping them on a branch for weeks is what causes the pain, and it is avoidable.

---

## 1. Split the Work Not the Branch

![A big feature split into small merges behind a flag](../images/managing-long-running-features/1785586812984-463109396.png)

```bash
git checkout -b feature/checkout-schema        # merge
git checkout -b feature/checkout-api            # merge, behind a flag
git checkout -b feature/checkout-ui             # merge, behind a flag
git checkout -b feature/checkout-enable         # turn the flag on
```

Four short branches over three weeks instead of one branch for three weeks. Each merges cleanly and gets a real review.

---

## 2. Feature Flags Do the Work

```javascript
if (flags.isEnabled('new-checkout')) {
  return newCheckout(cart);
}
return legacyCheckout(cart);
```

Incomplete code is merged and unreachable. That is the mechanism that lets branches stay short when features do not.

---

## 3. A Real-Life Analogy

Building an extension while the house is occupied.

You work behind a partition and connect it at the end. Building a separate house and trying to attach it later is a different, harder job.

---

## 4. If You Must Keep the Branch

```bash
git fetch origin
git rebase origin/main        # every day
```

Daily rebasing turns one enormous conflict into a series of small ones. Skipping a week undoes most of the benefit.

```bash
git config --global rerere.enabled true
```

---

## 5. Land the Refactors First

```bash
git checkout -b refactor/extract-payment-interface
# small, mergeable on its own
```

Most long branches contain a refactor plus a feature. Landing the refactor separately makes the feature branch far smaller and reviewable.

---

## 6. Keep It Visible

```bash
gh pr create --draft --title "WIP: new checkout"
git push        # regularly, so others can see it
```

A branch nobody has seen for three weeks will surprise someone. A draft pull request lets people follow it and raise concerns early.

---

## 7. Know When to Restart

```bash
git rev-list --left-right --count origin/main...HEAD
# 412  38
```

Once main is hundreds of commits ahead, reapplying your ideas onto a fresh branch is often faster than merging. It feels wasteful and it usually is not.

---

