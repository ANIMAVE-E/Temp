# Tracking Branch

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/tracking-branch

`origin/main` is not the branch on the server. It is your local record of where that branch was the last time you fetched.

---

## 1. Two Different Things

![A remote tracking ref beside the local branch](../images/tracking-branch/1785575213117-812948394.png)

```bash
git branch -a
#   main                      <- your local branch
#   remotes/origin/main       <- your record of theirs

cat .git/refs/heads/main
cat .git/refs/remotes/origin/main
```

Both are just files containing a hash. One you move by committing and the other Git moves when you fetch.

---

## 2. It Can Be Stale

```bash
git log origin/main        # what you last saw
git fetch                   # update the record
git log origin/main        # what is actually there now
```

`origin/main` only changes when you fetch. Someone can push twenty commits and your view of it stays exactly the same until you ask.

---

## 3. A Real-Life Analogy

A photograph of a noticeboard.

It was accurate when you took it. Whether it is accurate now depends entirely on how long ago that was, and the photograph gives no hint.

---

## 4. You Cannot Commit to It

```bash
git checkout origin/main
# You are in 'detached HEAD' state

git checkout -b my-branch origin/main        # branch from it instead
```

Checking out a remote tracking branch detaches `HEAD`, because these refs are read only. Any commit you make there is not on a branch.

---

## 5. Comparing

```bash
git log origin/main..HEAD          # your commits not on the remote
git log HEAD..origin/main          # remote commits you do not have
git diff origin/main               # the full difference
```

Run `git fetch` first or you are comparing against an old snapshot. That is the single most common source of a surprising diff.

---

## 6. FETCH_HEAD and ORIG_HEAD

```bash
git fetch origin main
git log FETCH_HEAD              # what the last fetch brought

git merge origin/main
git log ORIG_HEAD               # where you were before the merge
```

`ORIG_HEAD` is set by any operation that moves `HEAD` significantly. It is a quick way back after a merge or reset you did not want.

---

## 7. Cleaning Up

```bash
git fetch --prune
git remote prune origin
git config --global fetch.prune true
```

Refs for branches deleted on the server hang around forever otherwise. Setting `fetch.prune` once makes every fetch tidy up after itself.

---

