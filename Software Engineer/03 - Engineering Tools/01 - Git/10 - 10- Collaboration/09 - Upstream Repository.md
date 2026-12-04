# Upstream Repository

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/upstream-repository

When you work from a fork, `upstream` is the conventional name for the original repository. It is a plain remote with a meaningful name.

---

## 1. Two Remotes

![Fetching from upstream and pushing to origin](../images/upstream-repository/1785585818763-860367904.png)

```bash
git remote add upstream https://github.com/original/app.git
git remote -v
# origin    https://github.com/you/app.git       (fetch)
# origin    https://github.com/you/app.git       (push)
# upstream  https://github.com/original/app.git  (fetch)
# upstream  https://github.com/original/app.git  (push)
```

---

## 2. The Direction of Traffic

You fetch from `upstream` to get the project's latest work. You push to `origin`, which is your fork. Pull requests carry changes from your fork back to the original.

You almost certainly cannot push to `upstream`, which is the reason the fork exists.

---

## 3. A Real-Life Analogy

A newsletter you receive and a blog you publish.

Information comes in from one place and goes out through another. Confusing them is how you try to publish on someone else's site.

---

## 4. Prevent Accidental Pushes

```bash
git remote set-url --push upstream no_push
git push upstream main
# fatal: 'no_push' does not appear to be a git repository
```

This makes a mistyped push fail immediately rather than producing a permission error you might misread.

---

## 5. Fetching From It

```bash
git fetch upstream
git log upstream/main --oneline -10
git diff main upstream/main --stat
```

Nothing local changes until you merge or rebase. Looking first is worth the extra command.

---

## 6. Branching From Upstream

```bash
git fetch upstream
git checkout -b fix/the-thing upstream/main
```

Branching directly from `upstream/main` rather than your fork's `main` means you never have to sync the fork before starting. It is the simpler habit.

---

## 7. Naming

```bash
git remote rename upstream original
git remote add company git@github.com:company/app.git
```

The name is only a convention. `upstream` is what every guide uses, so sticking with it makes instructions easier to follow.

---

