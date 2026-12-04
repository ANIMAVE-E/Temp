# Submodules

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/submodules

A submodule embeds another repository at a path, pinned to a specific commit. It is powerful and it is the Git feature people complain about most.

---

## 1. A Pointer to a Commit

![The parent recording a path and a commit in the child repository](../images/submodules/1785586170958-647609979.png)

```bash
git submodule add https://github.com/company/shared-ui.git libs/shared-ui
cat .gitmodules
git commit -m "Add shared-ui submodule"
```

The parent stores the URL and one commit hash. The submodule's own history stays in the submodule.

---

## 2. Cloning Needs an Extra Step

```bash
git clone <url>
ls libs/shared-ui        # empty

git submodule update --init --recursive

# or in one go
git clone --recurse-submodules <url>
```

An empty submodule directory after a fresh clone is the single most common submodule problem.

---

## 3. A Real-Life Analogy

A citation rather than a copy of the paper.

Your document records exactly which edition to look at. Anyone reading it has to go and fetch that edition themselves.

---

## 4. Updating

```bash
cd libs/shared-ui
git checkout main && git pull
cd ../..
git add libs/shared-ui
git commit -m "Bump shared-ui to the latest main"

git submodule update --remote        # does the same automatically
```

Updating means committing a new hash in the parent. Forgetting that step is why one person's build works and another's does not.

---

## 5. Detached HEAD by Default

```bash
cd libs/shared-ui
git status
# HEAD detached at abc1234

git checkout main        # before making any changes
```

A submodule is checked out at a commit, not a branch. Committing without checking out a branch first creates work that nothing points at.

---

## 6. Making It Bearable

```bash
git config --global submodule.recurse true
git config --global diff.submodule log
git config --global status.submoduleSummary true
```

These make pull, checkout and status handle submodules automatically and show what changed in them. They remove most of the day to day friction.

---

## 7. Consider the Alternatives

A package manager is usually a better answer for a shared library. Submodules are worth it when you genuinely need the source in the tree, such as vendored dependencies or firmware.

```bash
git submodule deinit libs/shared-ui
git rm libs/shared-ui
```

---

