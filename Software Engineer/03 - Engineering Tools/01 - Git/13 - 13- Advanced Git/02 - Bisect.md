# Bisect

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/bisect

`git bisect` finds the commit that introduced a bug by binary search. A thousand commits takes about ten tests.

---

## 1. The Search

![Binary search narrowing down to the commit that broke it](../images/bisect/1785586170196-132645845.png)

```bash
git bisect start
git bisect bad                  # current commit is broken
git bisect good v2.0.0          # this version was fine

# Git checks out the middle commit
# test it
git bisect good        # or git bisect bad

# repeat until
# abc1234 is the first bad commit
git bisect reset
```

---

## 2. Why It Is So Fast

```bash
# 1000 commits, about 10 tests
# 1,000,000 commits, about 20 tests
```

Each test halves the range. That is what makes it practical on a repository with years of history.

---

## 3. A Real-Life Analogy

Finding a broken bulb in a string of lights.

Test the middle. Whichever half is dark, test the middle of that. Twenty bulbs takes five checks rather than twenty.

---

## 4. Automating It

```bash
git bisect start HEAD v2.0.0
git bisect run npm test

git bisect run ./check.sh
```

The script must exit 0 for good and non-zero for bad. This turns a twenty minute manual process into one command and a coffee.

```bash
#!/bin/sh
grep -q "expected" <(./app --version) || exit 1
```

---

## 5. Exit Code 125

```bash
#!/bin/sh
npm ci || exit 125        # cannot test this commit, skip it
npm test
```

125 tells bisect to skip a commit rather than mark it bad. Use it when the build is broken for an unrelated reason.

---

## 6. Skipping Manually

```bash
git bisect skip                    # this one cannot be tested
git bisect skip v2.1.0..v2.1.5      # a whole range
git bisect log > bisect.log          # save the session
git bisect replay bisect.log
```

Too many skips and bisect cannot narrow to one commit. It will tell you the range it got down to, which is still useful.

---

## 7. It Needs Small Commits

Bisect lands on a commit. If that commit changes four hundred lines across twelve files, you have narrowed the search and not finished it.

This is the most concrete argument for atomic commits. A bisect landing on a twenty line commit tells you the answer immediately.

---

