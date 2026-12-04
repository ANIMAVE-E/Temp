# Stash Basics

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-basics

The stash puts your uncommitted changes aside and gives you a clean working tree. It is what you reach for when you have to switch tasks halfway through one.

---

## 1. Put It Away Take It Back

![Changes moved onto the stash stack and restored later](../images/stash-basics/1785585471827-602151434.png)

```bash
git stash                  # save and clean the tree
git stash list             # see what is stored
git stash pop              # bring the most recent back
```

The changes are stored as commits in a hidden ref, so nothing is at risk while they sit there.

---

## 2. The Usual Situation

```bash
# halfway through a feature, an urgent bug arrives
git stash
git checkout -b hotfix/urgent main
# fix, commit, push
git checkout feature/login
git stash pop
```

Committing work in progress and resetting later does the same thing. The stash is quicker when you know you are coming straight back.

---

## 3. A Real-Life Analogy

Sweeping what is on your desk into a drawer.

The desk is clear for the next job. Everything is still there in the order you left it, as long as you remember to open the drawer.

---

## 4. What It Does and Does Not Take

```bash
git stash                  # tracked, modified files
git stash -u               # also untracked files
git stash -a               # also ignored files
```

By default untracked files stay in the working tree. A new file you have not added is left behind, which surprises people the first time.

---

## 5. It Is a Stack

```bash
git stash list
# stash@{0}: WIP on main: abc1234 Add validation
# stash@{1}: WIP on feature: def5678 Update the layout

git stash apply stash@{1}
```

New entries go on top. Naming an entry explicitly is how you get at an older one.

---

## 6. Looking Inside

```bash
git stash show                    # a summary
git stash show -p                  # the full diff
git stash show -p stash@{2}
```

Worth doing before popping, especially if the entry is a few days old and you no longer remember what was in it.

---

## 7. Do Not Leave Things There

```bash
git stash list
```

Stashes are invisible in `git status` and easy to forget. A stash from three weeks ago will not apply cleanly and is usually not worth the effort of trying.

If work needs to survive more than a day, put it on a branch instead.

---

