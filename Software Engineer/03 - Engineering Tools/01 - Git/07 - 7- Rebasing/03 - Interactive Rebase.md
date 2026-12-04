# Interactive Rebase

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/interactive-rebase

Interactive rebase opens a list of commits and lets you decide what happens to each. It is the main tool for cleaning up a branch.

---

## 1. The Todo List

![The rebase todo list controlling how commits are replayed](../images/interactive-rebase/1785575617315-517299464.png)

```bash
git rebase -i HEAD~3

# pick abc1234 Add login form
# pick def5678 Fix typo
# pick 9012abc Add validation
```

Oldest at the top, which is the reverse of `git log`. Change the word at the start of each line and save.

---

## 2. The Commands

| Command | Does |
|---|---|
| pick | Keep the commit as it is |
| reword | Keep the changes edit the message |
| edit | Stop here so you can change something |
| squash | Combine into the previous commit merge messages |
| fixup | Combine into the previous commit discard the message |
| drop | Remove the commit |
| exec | Run a shell command at this point |

---

## 3. A Real-Life Analogy

Editing a running order before a show.

Cross out an item, merge two into one, move something earlier. Nothing has happened yet, and when you hand the sheet over it all happens at once.

---

## 4. Choosing the Range

```bash
git rebase -i HEAD~5                            # the last five commits
git rebase -i abc1234                            # everything after abc1234
git rebase -i main                                # every commit not on main
git rebase -i $(git merge-base HEAD main)         # the same, explicitly
```

The commit you name is the base and is not included. Naming `main` is the usual way to tidy a whole feature branch.

---

## 5. Running Tests Between Commits

```bash
git rebase -i --exec "npm test" main
```

This inserts an `exec` line after every commit. If one fails, the rebase stops there and you know exactly which commit is broken.

It is the quickest way to check that every commit in a branch stands on its own.

---

## 6. Autosquash

```bash
git commit --fixup=abc1234
git commit --squash=abc1234

git rebase -i --autosquash main
git config --global rebase.autoSquash true
```

A fixup commit is marked with the target's hash. With `--autosquash`, Git puts it in the right place and marks it `fixup` automatically, so you just save and quit.

---

## 7. When It Goes Wrong

```bash
git rebase --abort

git reflog
git reset --hard HEAD@{5}        # after it already finished
```

During the rebase, abort restores everything. Afterwards the reflog has the original branch tip, so nothing is genuinely lost until you force push and time passes.

---

