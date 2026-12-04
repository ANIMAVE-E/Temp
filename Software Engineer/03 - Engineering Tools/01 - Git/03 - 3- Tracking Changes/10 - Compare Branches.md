# Compare Branches

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/compare-branches

Comparing two branches has two meanings and Git gives you both. Choosing the wrong one gives a confusing answer.

---

## 1. Two Dots and Three

![Two dot and three dot comparison between branches](../images/compare-branches/1785573351794-545667427.png)

```bash
git diff main..feature      # main's tip against feature's tip
git diff main...feature     # from their common ancestor to feature
```

Two dots compares the two tips directly. If `main` moved on since you branched, its new commits appear as removals in your diff, which is almost never what you meant.

Three dots compares against the merge base. That shows only what your branch did, which is usually the question.

---

## 2. A Real-Life Analogy

Comparing two edited copies of a document.

Comparing them directly mixes their changes together. Comparing each against the original shows what each person actually did.

---

## 3. Which Commits Differ

```bash
git log main..feature           # commits in feature, not in main
git log feature..main           # commits in main, not in feature
git log --oneline main...feature --left-right
```

`--left-right` marks each commit with which side it came from. It is the clearest way to see how two branches diverged.

---

## 4. A Quick Summary

```bash
git rev-list --count main..feature      # how many commits ahead
git diff --stat main...feature          # which files and how much
git diff --name-only main...feature     # just the filenames
```

`--name-only` is useful for deciding who should review a change, since it shows which areas were touched.

---

## 5. Against a Remote Branch

```bash
git fetch
git log origin/main..HEAD        # your unpushed commits
git diff origin/main...HEAD      # what your branch changes
```

Fetch first. Without it, `origin/main` is your local record from whenever you last talked to the server and may be days stale.

---

## 6. Before Merging

```bash
git diff --stat main...feature
git log --oneline main..feature
git merge --no-commit --no-ff feature    # try it without committing
git merge --abort                         # and back out
```

The last pair performs the merge in your working directory without creating a commit. It is the safest way to see whether a merge conflicts before committing to it.

---

## 7. Finding the Merge Base

```bash
git merge-base main feature
git merge-base --is-ancestor main feature && echo "already contains main"
```

The merge base is what three dot notation uses. Checking it directly is useful when a diff looks larger than expected, since a branch that has not been updated for months has an old base.

---

