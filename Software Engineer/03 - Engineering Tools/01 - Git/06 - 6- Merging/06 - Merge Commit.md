# Merge Commit

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-commit

A merge commit is an ordinary commit with more than one parent. That single difference is what records where two lines of work came back together.

---

## 1. What Is Inside

![A merge commit pointing at two parents and one tree](../images/merge-commit/1785575616895-285402891.png)

```bash
git cat-file -p HEAD
# tree 7f3e9d1...
# parent 8b1e4f6...        <- first parent, the branch you were on
# parent abc1234...        <- second parent, the branch merged in
# author ...
#
# Merge branch 'feature/login'
```

---

## 2. First Parent Matters

```bash
git log --first-parent main
```

Following only the first parent gives you main's own history, one entry per merge, ignoring everything inside the branches. On a busy repository this is the readable view.

---

## 3. A Real-Life Analogy

A junction where two roads join.

Standing at the junction you can trace back along either road. The junction itself is what records that they met here.

---

## 4. Reverting One

```bash
git revert -m 1 <merge-commit>        # undo the merged branch
git revert -m 2 <merge-commit>        # undo main's side instead
```

A revert needs to know which side to keep, which is what `-m` selects. Almost always you want `-m 1`, keeping main and undoing what was merged.

> **Reverting a merge is sticky**
> 
> Once reverted merging that branch again brings nothing in because Git thinks those commits are already present. You have to revert the revert first.

---

## 5. Diffing a Merge

```bash
git show <merge-commit>              # often shows nothing
git show <merge-commit> -m           # against each parent separately
git show <merge-commit> --cc         # only the conflicted parts
git diff <merge>^1 <merge>          # against the first parent
```

A plain `git show` on a merge shows only what differs from both parents, which for a clean merge is nothing. That surprises people the first time.

---

## 6. Writing a Good Message

```bash
git merge --no-ff feature/login -m "Merge password reset flow

Adds the request endpoint, the email template and the token table.
Reviewed in #142."
```

The default `Merge branch 'x'` says nothing that the branch name did not. On a repository that keeps merge commits, this is a real chance to summarise.

---

## 7. Merges in the Log

```bash
git log --no-merges              # skip them
git log --merges                  # only them
git log --graph --oneline         # see the structure
```

`--no-merges` is what you want when generating a changelog, since the merge commits carry no changes of their own.

---

