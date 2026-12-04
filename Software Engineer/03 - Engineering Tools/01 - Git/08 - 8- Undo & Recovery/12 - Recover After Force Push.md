# Recover After Force Push

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-after-force-push

A force push replaces the remote branch. The old commits are still somewhere, and finding them is usually a matter of asking the right person.

---

## 1. Someone Still Has Them

![The overwritten commits found in someone else's local clone](../images/recover-after-force-push/1785585471826-648552133.png)

```bash
# on the machine that had the branch before the force push
git reflog show origin/feature/login
git log origin/feature/login
```

Anyone who fetched before the force push has the old commits in their object database and their remote tracking reflog.

---

## 2. On the Machine That Pushed

```bash
git reflog
git reset --hard HEAD@{1}
git push --force-with-lease
```

If you were the one who force pushed, your own reflog has the pre rewrite tip. This is the quickest fix.

---

## 3. A Real-Life Analogy

A noticeboard replaced overnight.

The old notices are gone from the board. Several people photographed them, so the information exists as long as you ask before those photos are deleted.

---

## 4. From the Host

```bash
gh api repos/:owner/:repo/events --jq '.[] | select(.type=="PushEvent") | .payload.before'
```

GitHub records the before hash of every push in the events API. Fetching that hash directly usually still works, because the object has not been garbage collected.

```bash
git fetch origin abc1234
git branch recovered FETCH_HEAD
```

---

## 5. From a Pull Request

A pull request keeps every commit that was ever pushed to it, including force pushed ones. The timeline shows a force-pushed entry with both hashes, and both are still fetchable.

```bash
git fetch origin pull/142/head:pr-142
```

---

## 6. From CI

```bash
# CI logs almost always print the commit hash they built
```

A build that ran on the old commit recorded its hash. That is often the fastest way to find it when nobody has a local copy.

---

## 7. Preventing It

```bash
git config --global alias.pushf 'push --force-with-lease'

# branch protection: block force pushes on main and release branches
```

`--force-with-lease` refuses when the remote has moved since your last fetch, which is exactly the case where a plain force push destroys someone's work.

---

