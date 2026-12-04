# Recover Deleted File

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-deleted-file

If the file was ever committed, Git has it. The only question is which commit to take it from.

---

## 1. Was It Committed

![Recovery depending on whether the file was ever committed](../images/recover-deleted-file/1785585467106-453983189.png)

```bash
git log --all --oneline -- path/to/file.js        # any commits touching it
```

If that prints nothing, the file was never committed and Git cannot help. Your editor's local history is the only remaining option.

---

## 2. Deleted But Not Committed

```bash
rm src/config.js
git restore src/config.js
git checkout -- src/config.js        # the older form
```

The file is still in the last commit, so restoring it is instant.

---

## 3. A Real-Life Analogy

A document you filed a copy of before shredding the original.

The copy is in the cabinet under the date you filed it. Finding the right date is the whole job.

---

## 4. Deleted in an Old Commit

```bash
git log --diff-filter=D --oneline -- src/config.js
# abc1234 Remove the old config loader

git checkout abc1234^ -- src/config.js
```

`--diff-filter=D` finds the commit that deleted it. The caret means its parent, which is the last commit where the file still existed.

---

## 5. When You Do Not Know the Path

```bash
git log --all --diff-filter=D --name-only --oneline | grep -i config
git log --all --oneline -S "functionName"
```

`-S` searches for commits that added or removed a string. It is how you find a file when you only remember something that was in it.

---

## 6. Restoring a Whole Directory

```bash
git checkout abc1234^ -- src/legacy/
git restore --source=abc1234^ src/legacy/
```

The same syntax works for a directory. Everything under it comes back as an uncommitted change.

---

## 7. Just Reading It

```bash
git show abc1234^:src/config.js
git show abc1234^:src/config.js > /tmp/old-config.js
```

Often you only want to look at the old version rather than restore it. This prints it without touching your working tree.

---

