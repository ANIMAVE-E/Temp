# Compare Changes

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/compare-changes

`git diff` compares two things. Which two depends entirely on the arguments, and that is the part worth learning properly.

---

## 1. The Three Common Forms

![What each form of git diff actually compares](../images/compare-changes/1785573351793-686842181.png)

```bash
git diff              # working directory against the index
git diff --staged     # index against HEAD
git diff HEAD         # working directory against HEAD
```

Plain `git diff` showing nothing after `git add` confuses people. The change moved to the index, so there is nothing between the working directory and the index anymore.

---

## 2. A Real-Life Analogy

Comparing the desk, the outgoing pile and the filing cabinet.

Three places and three possible comparisons. Saying show me the differences is ambiguous until you say between which two.

---

## 3. Reading the Output

```bash
diff --git a/src/login.js b/src/login.js
index 3b18e51..a1c9f42 100644
--- a/src/login.js
+++ b/src/login.js
@@ -12,7 +12,7 @@ function login(user) {
-    timeout = 5000
+    timeout = 30000
```

`a/` is the old version and `b/` is the new one. The `@@` line gives the line numbers and a hint about the enclosing function.

---

## 4. Making It Readable

```bash
git diff --stat            # a summary
git diff --word-diff       # word level
git diff --color-words     # word level with colour only
git diff -w                # ignore whitespace
git diff -U10              # more context lines
```

`--color-words` is excellent for prose and configuration, where a line diff makes a one word change look like a rewrite.

---

## 5. Limiting Scope

```bash
git diff -- src/                    # one directory
git diff -- '*.js'                  # by pattern
git diff --stat -- src/ | tail -1   # just the summary line
```

The `--` separates paths from revisions. It matters when a branch and a file have the same name, which Git otherwise cannot disambiguate.

---

## 6. Diff Tools

```bash
git difftool
git config --global diff.tool vimdiff
git config --global difftool.prompt false
```

For a large change a side by side view is much easier. `difftool` opens whatever you configure, including graphical tools.

---

## 7. Checking Before Committing

```bash
git diff --staged --stat
git diff --staged --check       # find whitespace errors
```

`--check` flags trailing whitespace and mixed indentation. It is worth running before committing, since those changes create noise in every future diff.

---

