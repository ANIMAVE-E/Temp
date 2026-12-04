# Named Stash

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/named-stash

The default stash message tells you almost nothing. A message you wrote yourself makes the list actually usable.

---

## 1. Adding a Message

![A labelled stash entry against the default message](../images/named-stash/1785585471828-344817913.png)

```bash
git stash push -m "half-finished login validation"
git stash list
# stash@{0}: On main: half-finished login validation

git stash          # the default
# stash@{0}: WIP on main: abc1234 Fix the export
```

The default message names the commit you were on, which is rarely what you need to know.

---

## 2. push Against save

```bash
git stash push -m "message"        # current
git stash save "message"            # deprecated
```

`git stash save` still works and is deprecated. `push` is the one that also accepts paths and hunks.

---

## 3. A Real-Life Analogy

Labelling a box before putting it in storage.

Three unlabelled boxes means opening all three. One word on the side means walking straight to the right one.

---

## 4. Finding One Later

```bash
git stash list | grep login
git stash list --date=relative
git stash show -p stash@{2}
```

With messages, grep finds the entry. Without them, every line reads WIP on main and you have to diff each one.

---

## 5. References Shift

```bash
git stash list
# stash@{0}: newest
# stash@{1}: older

git stash drop stash@{0}
# what was stash@{1} is now stash@{0}
```

The numbers are positions, not identities. Dropping or popping renumbers everything below, so re-list between operations.

---

## 6. Stashing Specific Files

```bash
git stash push -m "just the config" src/config.js
git stash push -m "the ui work" src/ui/
```

Naming paths stashes only those, leaving the rest of your changes in the tree. Useful when two unrelated pieces of work ended up in the same session.

---

## 7. Keeping the Staging Area

```bash
git stash push --keep-index -m "unstaged only"
```

This stashes everything but leaves the staged changes in place, so you can test exactly what you are about to commit. It is the pre-commit check nobody knows about.

---

