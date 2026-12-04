# Compare Commits

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/compare-commits

Any two commits can be compared. The commands are the same as for branches, because a branch name is just a way of naming a commit.

---

## 1. Between Two Commits

![Comparing two commits directly](../images/compare-commits/1785573352333-932860946.png)

```bash
git diff a3f9c2d 7b1e4a8
git diff HEAD~3 HEAD
git diff v1.0.0 v1.1.0
```

Tags, branches, hashes and relative references all work. They all resolve to a commit.

---

## 2. What One Commit Changed

```bash
git show a3f9c2d              # the commit and its diff
git show --stat a3f9c2d       # just the file summary
git diff a3f9c2d^ a3f9c2d     # the same diff, spelled out
```

`git show` is `git diff` against the commit's parent, plus the message and metadata.

---

## 3. A Real-Life Analogy

Holding two editions side by side.

Any two can be compared, not only consecutive ones. Comparing the first edition with the fifth skips everything in between and shows the net difference.

---

## 4. Relative References

```bash
git diff HEAD~1 HEAD          # the last commit
git diff HEAD~5 HEAD          # the last five, combined
git diff @{yesterday} HEAD    # since yesterday, via the reflog
```

`HEAD~5 HEAD` shows the combined effect of five commits rather than each one. That is often what you want when reviewing a day's work.

---

## 5. One File Across Commits

```bash
git diff HEAD~10 HEAD -- src/login.js
git log -p -- src/login.js          # every change to it
git log --follow -p -- src/login.js # including before a rename
```

`--follow` is the one people miss. Without it, history stops at the point the file was renamed.

---

## 6. Merge Commits

```bash
git show a3f9c2d              # often shows nothing for a merge
git show -m a3f9c2d           # against each parent
git diff a3f9c2d^1 a3f9c2d    # against the first parent
```

A merge commit's diff is empty when it resolved cleanly, because it introduced no changes of its own. That is correct and it surprises people.

---

## 7. Finding When Something Changed

```bash
git log -S"functionName" --oneline        # commits adding or removing the string
git log -G"regex" --oneline               # commits whose diff matches a pattern
git bisect start                          # binary search for a behaviour change
```

`-S` is the pickaxe. It finds the commit where a piece of code appeared or disappeared, which is far faster than reading history by hand.

---

