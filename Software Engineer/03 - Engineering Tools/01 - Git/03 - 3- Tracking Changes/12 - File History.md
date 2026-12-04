# File History

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/file-history

Seeing every change to one file answers most questions about why code looks the way it does.

---

## 1. Commits Touching a File

![Listing commits for one file and then showing their changes](../images/file-history/1785573352333-273502486.png)

```bash
git log -- src/login.js
git log --oneline -- src/login.js
git log -p -- src/login.js          # with the diffs
```

The `--` separates the path from any revision. It is required when a file and a branch share a name and harmless otherwise.

---

## 2. Following Renames

```bash
git log --follow -p -- src/auth/login.js
```

Without `--follow`, history stops where the file was renamed. Git detects the rename by comparing content and continues past it.

This is the single most useful flag here and it is not the default because it costs extra work on every commit.

---

## 3. A Real-Life Analogy

The revision list attached to one document.

You are not reading the whole archive. You want every edition of this one page and who produced each.

---

## 4. Useful Formats

```bash
git log --stat -- file.js               # lines changed per commit
git log --oneline --graph -- file.js    # with branch structure
git log --format='%h %an %ar %s' -- file.js
git log --since="3 months ago" -- file.js
```

---

## 5. Finding a Specific Change

```bash
git log -S"timeout" -- src/login.js        # when the string appeared or went
git log -G"timeout.*3000" -- src/login.js  # by regular expression
git log --grep="login" --oneline           # by commit message
```

`-S` searches the content of the change itself. It is the fastest way to find where a value was introduced.

---

## 6. A Deleted File

```bash
git log --all --full-history -- path/to/deleted.js
git log --diff-filter=D --name-only | grep deleted.js
git show <commit>^:path/to/deleted.js > recovered.js
```

Deleted files remain in history. Finding the commit that removed one and reading the version from its parent recovers the contents exactly.

---

## 7. Who Changed It Most

```bash
git log --format='%an' -- src/login.js | sort | uniq -c | sort -rn
git shortlog -sn -- src/login.js
```

Useful for finding who to ask about a file. It is a starting point rather than an answer, since the person with the most commits may only have run a formatter over it.

---

