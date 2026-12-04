# Stash Pop

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-pop

`git stash pop` applies the most recent entry and removes it from the stack. It is the one you will use most.

---

## 1. Apply and Remove

![An entry applied to the working tree and removed from the stack](../images/stash-pop/1785585471828-118809614.png)

```bash
git stash pop
# Dropped refs/stash@{0} (abc1234...)

git stash pop stash@{2}        # a specific entry
```

The changes come back into your working tree and the entry is gone.

---

## 2. It Does Not Restore Staging

```bash
git add src/ready.js
git stash
git stash pop
git status                     # everything unstaged
```

By default, what was staged comes back unstaged. `--index` preserves the split.

```bash
git stash pop --index
```

---

## 3. A Real-Life Analogy

Taking the papers out of the drawer and putting them on the desk.

The drawer is now empty. If they were sorted into piles when you swept them in, they will not be sorted when they come back out.

---

## 4. Conflicts Keep the Entry

```bash
git stash pop
# CONFLICT in src/config.js
# The stash entry is kept in case you need it again

# resolve, then
git add src/config.js
git stash drop
```

This is a genuinely good design. A failed pop does not lose the stash, and you have to drop it yourself once you are happy.

---

## 5. Popping onto a Different Branch

```bash
git stash
git checkout other-branch
git stash pop
```

A stash is not tied to the branch it was made on. That is convenient and it is also how you accidentally apply work to the wrong branch.

---

## 6. Popping the Wrong One

```bash
git stash list
git stash show -p stash@{1}        # look first
git stash pop stash@{1}
```

Positions shift as entries are removed. Listing immediately before popping avoids taking the wrong entry.

---

## 7. Undoing a Pop

```bash
git stash                                  # re-stash what came back

# if you already lost it
git fsck --unreachable | grep commit
git stash apply <hash>
```

A dropped stash is an unreachable commit and stays in the object database for around 30 days. `fsck` finds it, and the hash is also printed when the entry is dropped.

---

