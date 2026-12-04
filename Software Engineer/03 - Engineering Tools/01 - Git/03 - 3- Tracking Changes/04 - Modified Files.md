# Modified Files

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/modified-files

A modified file is tracked and differs from the last commit. It is where your work in progress lives.

---

## 1. How Git Decides

![A working file compared against what the last commit says](../images/modified-files/1785573351793-231564126.png)

```bash
git status
Changes not staged for commit:
        modified:   src/login.js
```

Git compares the file's content against the blob recorded in the index. Different content means modified.

It uses size and modification time as a fast pre-check, which is why `git status` is quick even on a large repository.

---

## 2. Seeing What Changed

```bash
git diff                     # everything unstaged
git diff src/login.js        # one file
git diff --stat              # a summary of files and line counts
git diff --word-diff         # word level rather than line level
```

`--word-diff` is much easier to read for prose or for a line where only one value changed.

---

## 3. A Real-Life Analogy

A filed document you have written on.

The filed copy is unchanged. Your marked up version differs, and until you file it again the two are out of step.

---

## 4. Modified but Identical

```bash
touch file.txt        # change only the timestamp
git status            # nothing
```

Git compares content, not timestamps. Touching a file or editing and undoing a change leaves nothing for `git status` to report.

---

## 5. Discarding Changes

```bash
git restore src/login.js     # one file, unrecoverable
git restore .                # everything, unrecoverable
git checkout -- file.txt     # the older spelling
```

These are the commands to be careful with. Modified content that was never committed or stashed exists in exactly one place.

```bash
git stash                    # save it instead of discarding
```

---

## 6. Whitespace Only Changes

```bash
git diff -w                  # ignore whitespace changes
git diff --ignore-all-space
git config core.autocrlf input    # normalise line endings
```

A file that appears entirely modified after an editor change is usually line endings or trailing whitespace. `git diff -w` confirms it in one command.

---

## 7. Only Some of the Changes

```bash
git add -p src/login.js
```

A modified file often contains two unrelated changes. Patch mode lets you stage one and leave the other, which is covered properly in a later topic.

---

