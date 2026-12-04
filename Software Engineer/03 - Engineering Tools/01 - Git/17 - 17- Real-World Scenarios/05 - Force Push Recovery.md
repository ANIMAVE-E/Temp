# Force Push Recovery

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/force-push-recovery

Someone force pushed and work disappeared. The commits almost certainly still exist and the job is finding a hash.

---

## 1. Where to Look

![Finding the overwritten commits from a reflog a pull request or CI](../images/force-push-recovery/1785586812192-211606727.png)

- The reflog on the machine that force pushed
- The reflog of `origin/branch` on anyone who had fetched
- The pull request timeline, which records force pushes
- CI logs, which print the commit hash they built
- The host's events API

---

## 2. On the Machine That Did It

```bash
git reflog
# abc1234 HEAD@{1}: rebase finished
# def5678 HEAD@{2}: commit: the work that vanished

git reset --hard def5678
git push --force-with-lease
```

---

## 3. A Real-Life Analogy

A whiteboard wiped before everyone had copied it.

Somebody photographed it. Finding that person quickly is the whole task, because photos get deleted.

---

## 4. On Someone Else's Machine

```bash
git reflog show origin/feature/login
# def5678 refs/remotes/origin/feature/login@{1}: fetch

git push origin def5678:feature/login
```

Anyone who fetched before the force push has the commits and a reflog entry for the remote tracking ref.

---

## 5. From the Host

```bash
gh api repos/:owner/:repo/events \
  --jq '.[] | select(.type=="PushEvent") | .payload.before'

git fetch origin abc1234
git branch recovered FETCH_HEAD
```

GitHub records the previous hash of every push. Fetching an unreferenced hash directly usually still works until garbage collection runs.

---

## 6. Act Quickly

```bash
# do NOT run this while recovering
git gc --prune=now
```

Unreachable objects survive around 30 days locally. On the host, maintenance can run sooner, so treat this as urgent rather than as something for next week.

---

## 7. Prevent the Next One

```bash
git config --global alias.pushf 'push --force-with-lease'
# branch protection: block force pushes on shared branches
```

`--force-with-lease` would have refused the push that caused this. Making it the alias your fingers type is the practical fix.

---

