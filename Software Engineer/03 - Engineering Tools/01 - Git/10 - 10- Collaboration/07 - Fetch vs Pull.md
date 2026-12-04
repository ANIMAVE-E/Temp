# Fetch vs Pull

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/fetch-vs-pull

`fetch` downloads. `pull` downloads and then merges. The difference is whether your working tree changes.

---

## 1. The Difference

![Fetch downloading only against pull also merging](../images/fetch-vs-pull/1785585818763-599797737.png)

```bash
git fetch origin              # updates origin/main, nothing else
git pull origin main          # fetch, then merge into your branch

git pull = git fetch + git merge
```

---

## 2. Fetch Is Always Safe

```bash
git fetch
git log HEAD..origin/main --oneline        # what arrived
git diff origin/main                         # how it differs
git merge origin/main                        # decide to take it
```

Fetching cannot conflict and cannot change a single file in your working tree. Looking before merging is a habit worth building.

---

## 3. A Real-Life Analogy

Collecting the post against opening it and acting on everything.

Fetching brings it to your desk. Pulling opens each letter and does what it says, which is fine right up until one of them is a bill you were disputing.

---

## 4. Pull Can Surprise You

```bash
git pull
# Auto-merging src/config.js
# CONFLICT (content): Merge conflict in src/config.js
```

You asked to get up to date and are now halfway through a merge. Fetching first means you see the incoming changes before deciding.

---

## 5. Fetching Everything

```bash
git fetch --all                # every remote
git fetch --prune               # drop refs for deleted branches
git fetch --tags                # tags too
git fetch origin main:main      # update a branch you are not on
```

That last form updates your local `main` without checking it out, which is handy when you are mid feature.

---

## 6. Configuring Pull

```bash
git config --global pull.rebase true        # rebase instead of merge
git config --global pull.ff only             # refuse if diverged
git config --global fetch.prune true
```

`pull.ff only` turns a surprising merge into an error message, which is usually what you wanted.

---

## 7. The Habit Worth Having

```bash
git fetch
git log --oneline HEAD..origin/main
git rebase origin/main
```

Three commands instead of one. You see what is coming, then choose how to integrate it, which is worth the extra few seconds on a shared branch.

---

