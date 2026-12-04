# Short-lived Branches

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/short-lived-branches

A branch that lives a day or two merges without drama. Almost every problem with branching is really a problem with branch age.

---

## 1. The Cycle

![A branch created merged and deleted within a day or two](../images/short-lived-branches/1785575213116-205025089.png)

```bash
git checkout -b fix/session-timeout main
# a few hours of work
git push -u origin fix/session-timeout
# review, merge, delete
```

---

## 2. Why Short Wins

- Few conflicts, because main has barely moved
- Reviewable, since a small diff gets a real review rather than a rubber stamp
- Easy to revert, because one branch is one change
- Fast feedback, since the work reaches production while it is fresh

---

## 3. A Real-Life Analogy

Doing the washing up after each meal.

It takes five minutes and never becomes a job. Leaving it until Sunday turns the same total work into something you have to set aside an afternoon for.

---

## 4. Making Work Fit

```bash
# a feature too big for one branch
git checkout -b feature/checkout-api        # the endpoint, behind a flag
git checkout -b feature/checkout-ui         # the interface
git checkout -b feature/checkout-enable     # turn the flag on
```

Three small branches over three days instead of one branch over a week. Each merges cleanly and each can be reviewed properly.

---

## 5. Merge Even When Incomplete

```bash
export const FLAGS = {
  newCheckout: process.env.NEW_CHECKOUT === 'true',
};
```

Unfinished code behind a flag is safe to merge. That is what lets branches stay short when features do not.

---

## 6. Review Quickly

A branch waiting three days for review is a long lived branch, whatever the author intended. Review speed is what actually decides branch lifetime on most teams.

```bash
gh pr list --search "is:open review-requested:@me"
```

---

## 7. Delete Them

```bash
git branch -d fix/session-timeout
git push origin --delete fix/session-timeout
git fetch --prune
```

Most hosts can delete the branch automatically on merge. Turn that on once and the cleanup stops being something anyone has to remember.

---

