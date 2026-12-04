# Hotfix Release

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/hotfix-release

A hotfix release ships one fix to production without waiting for the next planned release and without dragging in anything else.

---

## 1. From the Tag

![A hotfix branched from the production tag and tagged as a patch](../images/hotfix-release/1785585819403-685909914.png)

```bash
git checkout -b hotfix/2.1.1 v2.1.0
# fix the one thing
git commit -m "Fix crash on empty cart"
git tag -a v2.1.1 -m "Hotfix 2.1.1"
git push origin hotfix/2.1.1 v2.1.1
```

Branching from the tag means the release is exactly what is running plus one change. Branching from main would ship everything merged since.

---

## 2. Patch Version

```bash
v2.1.0 -> v2.1.1
```

A hotfix is a bug fix, so the patch number increases. If the fix required a breaking change, something has gone wrong with the plan.

---

## 3. A Real-Life Analogy

An erratum slip in a printed book.

One correction, distributed to everyone who has the current edition. You do not reprint the whole book and you do not wait for the next edition.

---

## 4. Merge It Back

```bash
git checkout main
git merge hotfix/2.1.1
git push

git checkout release/2.2
git cherry-pick <the fix>
```

A hotfix that never reaches main comes back in the next release. This is the step people skip when the incident is over and everyone is tired.

---

## 5. Consider Rolling Back First

```bash
# redeploy v2.0.0
```

If the previous version was fine, redeploying it is faster and lower risk than writing a fix under pressure. Fix forward when rolling back is impossible, usually because of a migration.

---

## 6. Still Review and Test

```bash
gh pr create --base main --head hotfix/2.1.1
npm test
```

Urgent changes are the most likely to be wrong. A two minute review and a test run is a small price against shipping a second incident.

---

## 7. Write It Down Afterwards

```markdown
## Incident 2026-08-01
Symptom, cause, fix, timeline, what would have caught it earlier.
```

The hotfix is the treatment. The postmortem is what stops the same class of bug reaching production again, and it needs writing while the details are fresh.

---

