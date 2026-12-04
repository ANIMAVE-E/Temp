# Patch Mode

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/patch-mode

Patch mode is the `-p` flag that several Git commands accept. It is the most useful Git feature that beginners never discover.

---

## 1. The Prompt

![Patch mode offering each hunk in turn](../images/patch-mode/1785573351793-3585816.png)

```bash
git add -p
Stage this hunk [y,n,q,a,d,j,J,g,/,s,e,?]?
```

| Key | Does |
|---|---|
| y | Stage this hunk |
| n | Skip it |
| s | Split it into smaller hunks |
| e | Edit the hunk manually |
| q | Quit |
| a | Stage this and all remaining hunks in the file |
| ? | Show all the options |

`y`, `n` and `s` cover almost everything. The rest are worth knowing exist.

---

## 2. Where It Works

```bash
git add -p           # stage selectively
git reset -p         # unstage selectively
git restore -p       # discard selectively, unrecoverable
git stash -p         # stash selectively
git checkout -p      # discard selectively, older spelling
```

Same interface each time. Learning it once applies to five commands.

---

## 3. A Real-Life Analogy

Going through a document with a colleague, paragraph by paragraph.

Keep this, cut that, split this one because it covers two things. Deciding once for the whole document would be much cruder.

---

## 4. Splitting

```bash
s        # split the current hunk
```

Git shows a hunk containing two changes that happen to be close together. `s` divides it if there is an unchanged line between them.

If they are adjacent with nothing in between, splitting is not possible and `e` is the only route.

---

## 5. Editing a Hunk

```bash
e        # opens the patch in your editor

# to remove an added line from the patch, delete the + line
# to keep a removed line, change the - to a space
```

The rules are unintuitive and the editor shows them at the bottom. It is worth doing once slowly to understand what the symbols mean.

---

## 6. A Real Workflow

```bash
# after an afternoon of mixed work
git add -p            # stage the bug fix hunks
git commit -m "Fix session timeout"
git add -p            # stage the refactor hunks
git commit -m "Extract auth helper"
git status            # what is left is the debug code
```

This turns one messy working directory into two clean commits and leaves the temporary changes uncommitted, where they belong.

---

## 7. Making It the Default

```bash
git config --global add.interactive.useBuiltin true
git config --global interactive.diffFilter "diff-so-fancy --patch"
```

A diff filter makes the hunks much easier to read, which matters when you are looking at each one individually.

---

