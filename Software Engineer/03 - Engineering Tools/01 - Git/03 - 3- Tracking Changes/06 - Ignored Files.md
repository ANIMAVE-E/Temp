# Ignored Files

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/ignored-files

`.gitignore` tells Git which files to leave out of `git status` and never suggest adding. It has one rule that catches everyone.

---

## 1. Writing Rules

```bash
# .gitignore
node_modules/
*.log
.env
build/
!important.log       # an exception
/only-at-root.txt    # anchored to the repository root
```

Blank lines and lines starting with `#` are ignored. A trailing slash means directory only, and a leading slash anchors the pattern to the root.

---

## 2. It Only Applies to Untracked Files

![Ignore rules having no effect on an already tracked file](../images/ignored-files/1785573351793-493635953.png)

```bash
git add secrets.env
git commit -m "oops"
echo "secrets.env" >> .gitignore
git status        # still tracked, still reported
```

This is the rule people trip over. Once a file is tracked, ignore rules do nothing.

```bash
git rm --cached secrets.env
git commit -m "Stop tracking secrets.env"
```

Untrack it first, then the ignore rule takes effect.

---

## 3. A Real-Life Analogy

A do not file this note on a cabinet.

It stops new documents going in. It does nothing about the ones already filed, which have to be taken out deliberately.

---

## 4. Three Levels

| File | Applies to |
|---|---|
| .gitignore in the repository | Everyone and it is committed |
| .git/info/exclude | Only your clone not committed |
| Global ignore file | All your repositories |

```bash
git config --global core.excludesfile ~/.gitignore_global
echo ".DS_Store" >> ~/.gitignore_global
```

Editor and operating system files belong in the global one. Putting `.DS_Store` in a project's `.gitignore` pushes your platform onto everyone else.

---

## 5. Debugging a Rule

```bash
git check-ignore -v build/output.js
.gitignore:4:build/    build/output.js

git check-ignore -v --no-index path/to/file
```

This tells you exactly which line of which file caused something to be ignored. It answers the question far faster than reading the patterns yourself.

---

## 6. Ignoring a Directory but Keeping One File

```bash
build/
!build/keep.txt      # does not work

build/*
!build/keep.txt      # works
```

Git does not descend into an excluded directory, so an exception inside it is never evaluated. Excluding the contents instead of the directory fixes it.

---

## 7. Force Adding

```bash
git add -f build/needed.bin
git status --ignored          # see what is being ignored
```

`-f` overrides the ignore rules for one file. Reasonable occasionally, and a sign the rules could be more precise if you need it often.

---

