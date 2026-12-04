# Hotfix Branches

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/hotfix-branches

A hotfix branch fixes something broken in production right now, without dragging in whatever else has landed on main since.

---

## 1. Branch From the Tag Not main

![A hotfix branched from the production tag and merged back](../images/hotfix-branches/1785575213116-717639423.png)

```bash
git checkout -b hotfix/2.1.1 v2.1.0
# fix the one thing
git commit -m "Fix crash on empty cart"
git tag -a v2.1.1 -m "Hotfix 2.1.1"
git push origin hotfix/2.1.1 v2.1.1
```

Branching from main would ship every untested change made since the release. Branching from the tag ships exactly the running code plus one fix.

---

## 2. A Real-Life Analogy

Replacing one broken part on a car.

You do not fit the whole of next year's model to fix a headlight. The smallest change that solves the problem is the one least likely to introduce another.

---

## 3. Keep It Minimal

A hotfix is not the moment to tidy up nearby code or add the test you have been meaning to write. Every extra line is untested risk going straight to production.

```bash
git diff v2.1.0 hotfix/2.1.1        # should be a handful of lines
```

---

## 4. Merge It Back

```bash
git checkout main
git merge hotfix/2.1.1
git push

git checkout release/2.1
git merge hotfix/2.1.1
```

A hotfix that never reaches main is reintroduced by the next release. Merging back into every active branch is the step people forget under pressure.

> **Make it part of the checklist**
> 
> The incident is not closed until the fix is on main. Write it into the runbook because at three in the morning nobody remembers.

---

## 5. The Order Under Pressure

```bash
# 1. stop the bleeding, roll back if you can
# 2. branch from the tag
# 3. smallest possible fix
# 4. deploy
# 5. merge back to main
# 6. write the postmortem
```

Rolling back to the previous tag is often faster and safer than fixing forward. Consider it first, then decide.

---

## 6. Still Review It

```bash
gh pr create --base main --head hotfix/2.1.1 --title "Hotfix: crash on empty cart"
```

Urgent changes are the ones most likely to be wrong, because they are written quickly by someone stressed. A two minute review by anyone is worth the delay.

---

## 7. Naming

```bash
hotfix/2.1.1                       # tied to the version
hotfix/INC-4821-cart-crash          # tied to the incident
```

Either works as long as it is obvious from the name that this is urgent and production related. Consistency matters more than which form you pick.

---

