# Sync Fork

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/sync-fork

A fork does not update itself. Syncing is three commands and it should happen before you start anything new.

---

## 1. The Sequence

![Fetching upstream merging and pushing to the fork](../images/sync-fork/1785585818764-202354758.png)

```bash
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
```

Fetch the original's changes, put them on your local main, push that to your fork.

---

## 2. Why It Matters

A pull request from a fork that is three months behind is much harder to merge and much harder to review, because the diff includes changes that are not yours.

---

## 3. A Real-Life Analogy

Updating your copy of a shared price list.

Working from last year's numbers is not wrong on purpose. It is just quietly out of date, and everything you build on it is wrong too.

---

## 4. Reset Is Cleaner

```bash
git fetch upstream
git checkout main
git reset --hard upstream/main
git push --force origin main
```

If you never commit to your fork's main, resetting is cleaner than merging. It avoids accumulating merge commits that exist only in your fork.

Only do this when you are certain there is nothing on your main worth keeping.

---

## 5. Syncing Your Branch Too

```bash
git checkout fix/the-thing
git rebase main
git push --force-with-lease origin fix/the-thing
```

After syncing main, rebase any open branch onto it. The pull request then shows only your changes.

---

## 6. From the Website

```bash
gh repo sync you/app --source original/app
```

GitHub has a sync fork button and the CLI equivalent above. It updates the fork on the host, and you still have to pull locally afterwards.

---

## 7. Making It a Habit

```bash
git config --global alias.sync '!git fetch upstream && git checkout main && git merge upstream/main && git push origin main'
```

One alias and it becomes something you run without thinking. Do it at the start of every contribution rather than at the end.

---

