# Resolving Large Merge Conflicts

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/resolving-large-merge-conflicts

A conflict in forty files is not forty small conflicts. Attacking it head on usually produces something that compiles and is wrong.

---

## 1. Stop and Restructure

![Aborting and resolving in smaller tested steps](../images/resolving-large-merge-conflicts/1785586812191-396805358.png)

```bash
git merge --abort
git rebase --abort

git log --oneline main..HEAD | wc -l
git diff main...HEAD --stat
```

Aborting costs nothing. Understanding the size of the problem before starting is worth the few minutes.

---

## 2. Sync in Steps

```bash
git rebase $(git log --format=%H main | sed -n 50p)
# resolve, then go further
git rebase main
```

Rebasing onto an intermediate commit rather than the tip of main means fewer changes to reconcile at once. Repeat until you reach main.

---

## 3. A Real-Life Analogy

Merging two years of edits to a contract.

You do not read both versions side by side and start typing. You work clause by clause and check each one before moving on.

---

## 4. See the Original

```bash
git config --global merge.conflictstyle zdiff3
```

```bash
<<<<<<< HEAD
timeout = 30
||||||| base
timeout = 10
=======
timeout = 60
>>>>>>> feature
```

Knowing the original was 10 tells you both sides raised it, which usually changes what the right answer is. This is off by default and worth turning on permanently.

---

## 5. One File at a Time

```bash
git status --short | grep "^UU"
git checkout --ours package-lock.json && npm install
git mergetool src/auth.js
```

Generated files should be regenerated rather than merged. Doing those first cuts the list down quickly.

---

## 6. Test as You Go

```bash
git add src/auth.js
npm test -- auth
```

Forty resolved files tested once at the end gives you no idea which resolution was wrong. Testing per area keeps the search small.

---

## 7. Let Git Remember

```bash
git config --global rerere.enabled true
git rerere status
git rerere diff
```

On a long rebase you will meet the same conflict several times. `rerere` resolves it automatically after the first time, which on a big merge saves hours.

---

