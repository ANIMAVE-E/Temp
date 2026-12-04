# Cherry-pick

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/cherry-pick

Cherry-pick copies one commit's changes onto the branch you are on. The original stays where it is.

---

## 1. Copying a Commit

![A commit copied onto another branch with a new hash](../images/cherry-pick/1785586170196-361372486.png)

```bash
git checkout release/2.1
git cherry-pick abc1234

git cherry-pick abc1234 def5678        # several
git cherry-pick abc1234..9012abc        # a range, exclusive of the first
```

The result is a new commit with the same changes and a different hash, because its parent is different.

---

## 2. Where It Is the Right Tool

- Backporting a fix from main to a release branch
- Moving a commit that landed on the wrong branch
- Taking one commit out of a branch you do not want to merge yet

---

## 3. A Real-Life Analogy

Photocopying one page from a report into another report.

The page appears in both. They are separate copies, so editing one does not change the other.

---

## 4. Duplicate Commits

```bash
git cherry-pick abc1234        # onto release/2.1
# later
git merge release/2.1 main      # the same change is now in main twice
```

The same change with two hashes can conflict when the branches meet. Git usually notices and skips it, and it is worth knowing why an empty commit appeared.

---

## 5. Recording Where It Came From

```bash
git cherry-pick -x abc1234
# adds: (cherry picked from commit abc1234...)
```

`-x` writes the original hash into the message. On a release branch this is genuinely useful six months later.

---

## 6. Conflicts

```bash
git cherry-pick abc1234
# CONFLICT

git add .
git cherry-pick --continue
git cherry-pick --abort
git cherry-pick --skip
```

A fix written against current main often does not apply cleanly to a release branch from three months ago. That conflict is the real work of a backport.

---

## 7. Not a Substitute for Merging

```bash
git cherry-pick abc1234 def5678 9012abc 7f3e9d1        # do not do this
```

Cherry-picking a whole branch commit by commit gives you duplicated history and no record that the branches are related. Merge or rebase instead.

---

