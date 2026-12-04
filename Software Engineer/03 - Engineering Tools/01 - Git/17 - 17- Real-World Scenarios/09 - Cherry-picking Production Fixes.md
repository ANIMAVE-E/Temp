# Cherry-picking Production Fixes

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/cherry-picking-production-fixes

Getting one fix into production without shipping everything else on main is the most common cherry-pick in real work.

---

## 1. One Commit Not the Branch

![A fix from main cherry-picked to the production branch](../images/cherry-picking-production-fixes/1785586812192-307816043.png)

```bash
git checkout production
git cherry-pick -x abc1234
git tag -a v2.1.1 -m "Hotfix 2.1.1"
git push origin production v2.1.1
```

Merging main would bring in every change since the last release. The cherry-pick brings only the fix.

---

## 2. Main First

```bash
# 1. fix on main, review, merge
# 2. cherry-pick to production
```

Even under pressure, the fix goes to main first. Otherwise the next release quietly reintroduces the bug and nobody understands why.

If the incident is severe enough that main cannot wait, cherry-pick to production and open the main pull request in the same hour.

---

## 3. A Real-Life Analogy

Taking one page from the new draft into the printed edition.

The rest of the draft is not ready. That one page fixes the error that people are complaining about now.

---

## 4. Always Use -x

```bash
git cherry-pick -x abc1234
git log -1
# (cherry picked from commit abc1234)
```

Without it, there is no link between the two commits and no way to tell whether the fix reached main. It costs two characters.

---

## 5. Several Fixes

```bash
git cherry-pick -x abc1234 def5678 9012abc
git cherry-pick -x --no-commit abc1234 def5678
git commit -m "Backport the checkout fixes"
```

Pick them in the order they were made on main, or a later one that builds on an earlier one will conflict.

---

## 6. When They Meet Again

```bash
git merge main production        # Git usually notices the duplicate
```

The same change now exists with two hashes. Git generally detects it and produces an empty commit, and occasionally it conflicts, which is worth expecting.

---

## 7. Test the Result

```bash
git checkout production
npm ci && npm test
git diff v2.1.0 HEAD        # should be only the fix
```

Diffing against the previous tag confirms nothing else came along. On a hotfix that check takes ten seconds and is worth doing every time.

---

