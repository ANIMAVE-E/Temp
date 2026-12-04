# Partial Staging

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/partial-staging

You changed one file for two unrelated reasons. Partial staging lets you commit one of them and leave the other.

---

## 1. The Situation

![Staging one change from a file and leaving another](../images/partial-staging/1785573351793-493271204.png)

```bash
git diff src/login.js
+  console.log('debugging');          # not for this commit
-  timeout = 5000
+  timeout = 30000                    # the actual fix
```

Committing the whole file puts debug logging into history. Removing it first and putting it back afterwards is tedious and error prone.

---

## 2. Staging by Hunk

```bash
git add -p src/login.js
```

Git shows each block of changes and asks what to do with it. Answer `y` to stage, `n` to skip, `s` to split it smaller.

```bash
git add -p                    # every modified file
git add --patch src/          # everything under a directory
```

---

## 3. A Real-Life Analogy

Choosing which paragraphs of a draft to submit.

The rest of the page stays on your desk. What you hand in is coherent, and the reviewer is not reading your working notes.

---

## 4. Why Bother

- Each commit does one thing, which makes it reviewable.
- A commit that does one thing can be reverted cleanly.
- `git bisect` is far more useful when commits are focused.
- Debug code and temporary changes never reach history.

The reviewability point is the practical one. A commit touching four unrelated things is a commit nobody reads properly.

---

## 5. Checking Before Committing

```bash
git diff --staged        # exactly what will be committed
git diff                 # what is being left behind
```

Running both after a partial staging session confirms the split is what you intended. It takes a moment and catches a hunk staged by mistake.

---

## 6. Editing a Hunk

```bash
git add -p
Stage this hunk [y,n,q,a,d,s,e,?]? e
```

`e` opens the hunk in your editor. You can stage part of a single line by removing the lines you do not want from the patch.

Awkward and occasionally the only way, for example when a fix and a formatting change land on the same line.

---

## 7. Doing It Interactively

```bash
git add -i               # a menu driven interface
git reset -p             # unstage by hunk
git checkout -p          # discard by hunk, unrecoverable
```

`git reset -p` is the reverse and it is safe. `git checkout -p` discards, which is not.

---

