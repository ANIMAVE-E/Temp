# Backport Fixes

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/backport-fixes

A backport takes a fix from main and applies it to an older release branch. It is routine wherever more than one version is supported.

---

## 1. Fix Forward Then Back

![A fix on main cherry-picked to older release branches](../images/backport-fixes/1785586812192-552387683.png)

```bash
# fix on main first
git checkout main && git commit -m "Fix crash on empty cart"

git checkout release/2.1
git cherry-pick -x abc1234

git checkout release/2.0
git cherry-pick -x abc1234
```

Always land it on main first. A fix that exists only on an old branch is reintroduced by the next release.

---

## 2. Record Where It Came From

```bash
git cherry-pick -x abc1234
# adds: (cherry picked from commit abc1234...)
```

Six months later, that line is how someone works out whether a fix on 2.0 is also on main. Always use `-x` for backports.

---

## 3. A Real-Life Analogy

Issuing a correction for an earlier edition.

The current edition is already right. Readers of the older one need the same correction applied to their version of the text.

---

## 4. Conflicts Are Normal

```bash
git cherry-pick -x abc1234
# CONFLICT

# adapt the fix to the older code
git add .
git cherry-pick --continue
```

A fix written against current main often does not apply to a branch from six months ago. Adapting it is the real work and needs the same review.

---

## 5. Test on the Older Branch

```bash
git checkout release/2.0
npm ci && npm test
```

A backport that compiles is not a backport that works. The older branch has different dependencies and different surrounding code.

---

## 6. Decide What Gets Backported

| Change | Backport? |
|---|---|
| Security fix | Yes always |
| Crash or data loss | Yes |
| Minor bug fix | Usually |
| New feature | No |
| Refactor | No |

The rule is fix what is broken and change nothing else. A supported branch should get quieter over time, not busier.

---

## 7. Automating It

```bash
# label a pull request: backport release/2.1
# a bot opens the cherry-pick as a new pull request
```

Backport bots handle the clean cases and open a pull request for a human when it conflicts. On a project with several supported versions this saves a lot of manual work.

---

