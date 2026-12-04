# Line History

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/line-history

File history tells you which commits touched a file. Line history tells you which commit is responsible for a specific line.

---

## 1. Blame

![blame showing who last changed each line and log -L showing every change](../images/line-history/1785573352334-116539920.png)

```bash
git blame src/login.js
git blame -L 40,60 src/login.js      # only these lines
git blame -L 40,+20 src/login.js     # twenty lines from 40
```

Each line is prefixed with the commit, the author and the date that last changed it.

---

## 2. The Name Is Unfortunate

`git blame` is almost never used to assign fault. It is used to find the commit that introduced a line, so you can read its message and understand why.

Some hosts label the same feature annotate for exactly that reason.

---

## 3. A Real-Life Analogy

Margin notes recording who wrote each sentence and when.

You are not looking for someone to reprimand. You want to find the discussion that led to that sentence.

---

## 4. Seeing Past Formatting Commits

```bash
git blame -w src/login.js               # ignore whitespace changes
git blame -M src/login.js               # detect moved lines within the file
git blame -C src/login.js               # detect lines copied from other files
git blame -w -M -C src/login.js         # all three
```

Without these, a reformatting commit is credited with every line in the file. `-w -M -C` looks past that to the commit that actually wrote the logic.

> **Ignore known formatting commits**
> 
> Create a.git-blame-ignore-revs file listing bulk formatting commits then run git config blame.ignoreRevsFile.git-blame-ignore-revs. GitHub reads the same file.

---

## 5. Following Specific Lines Through History

```bash
git log -L 40,60:src/login.js
git log -L :login:src/login.js       # follow one function
```

`-L` shows every commit that changed those lines, with the diff each time. The function form follows the function even as it moves within the file.

This is more useful than blame for understanding how a piece of logic evolved.

---

## 6. Working Backwards

```bash
git blame src/login.js               # find the commit
git blame <commit>^ -- src/login.js  # blame the version before it
```

A line's last change is often a small tweak. Blaming the parent commit repeatedly walks back through the real history of that line.

---

## 7. From Blame to Context

```bash
git blame -L 45,45 src/login.js
a3f9c2d8 (Asha 2026-03-14) timeout = 30000

git show a3f9c2d8
git log --merges --ancestry-path a3f9c2d8..HEAD | tail -1
```

That last command finds the merge commit that brought the change in, which usually names the pull request. That is where the discussion is.

---

