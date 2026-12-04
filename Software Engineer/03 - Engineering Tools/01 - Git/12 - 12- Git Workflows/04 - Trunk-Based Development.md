# Trunk-Based Development

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/trunk-based-development

Everyone commits to one branch, at least daily, and incomplete work hides behind feature flags. It is the model behind the highest performing delivery teams.

---

## 1. Short Branches or None

![Small changes merged the same day behind a flag](../images/trunk-based-development/1785586170196-365246530.png)

```bash
git checkout main && git pull
# a few hours of work
git commit -m "Add the reset token table"
git push

# or a branch that lives less than a day
```

The rule is that no branch survives more than a day or two. Merge conflicts essentially stop existing.

---

## 2. Feature Flags Do the Hiding

```javascript
if (flags.newCheckout) {
  return newCheckout(cart);
}
return legacyCheckout(cart);
```

Half finished code is merged and simply not reachable. That is what lets branches stay short even when features do not.

---

## 3. A Real-Life Analogy

Everyone writing in the same shared document rather than separate copies.

It only works if everyone saves often and the document has good version control. When it works, nobody ever has to reconcile anything.

---

## 4. What It Requires

- A fast, reliable test suite, since main must stay green
- Feature flags with a way to turn them off in production
- Small changes, which is a discipline more than a tool
- Everyone pulling frequently

Without good tests this becomes everyone breaking main for everyone else.

---

## 5. Review Still Happens

```bash
git checkout -b small-change
git push -u origin small-change
gh pr create        # reviewed and merged within hours
```

Trunk based does not mean no review. It means the branch exists for hours rather than weeks, which usually improves review quality because the diff is small.

---

## 6. Release Branches Are Short Lived

```bash
git checkout -b release/2.1 main
git tag -a v2.1.0
# fixes are cherry-picked from main, never committed here first
```

If you need a release branch, cut it late and keep it open for days rather than weeks. Everything still lands on main first.

---

## 7. Clean Up the Flags

```bash
grep -rn "flags.newCheckout" src/
```

A flag that has been on for everyone for three months is dead code with two paths. Removing flags has to be part of the work or the codebase fills up with them.

---

