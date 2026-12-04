# Production Hotfix Workflow

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/production-hotfix-workflow

Something is broken in production. The steps are the same every time and having them written down is what keeps them from being skipped.

---

## 1. The Sequence

![Deciding between rollback and a hotfix then merging back](../images/production-hotfix-workflow/1785586812192-925963385.png)

```bash
# 1. can you roll back?
# 2. if not, branch from the production tag
git checkout -b hotfix/2.1.1 v2.1.0
# 3. smallest possible fix
# 4. review, test, tag, deploy
# 5. merge back to main
# 6. postmortem
```

---

## 2. Consider Rolling Back First

```bash
kubectl rollout undo deployment/app
# or redeploy the previous image
```

If the previous version worked, going back is faster and lower risk than writing code under pressure. Migrations are usually what makes it impossible.

---

## 3. A Real-Life Analogy

A burst pipe.

You turn the water off before deciding how to repair it. Stopping the damage and fixing the cause are separate steps in that order.

---

## 4. Branch From the Tag

```bash
git checkout -b hotfix/2.1.1 v2.1.0        # what is running
# not
git checkout -b hotfix/2.1.1 main           # everything merged since
```

Branching from main ships every untested change made since the release. During an incident that is exactly what you do not want.

---

## 5. Keep It Small

```bash
git diff v2.1.0 hotfix/2.1.1
```

A handful of lines. This is not the moment to tidy up the surrounding code or add the test you have been meaning to write.

---

## 6. Merge It Back

```bash
git checkout main && git merge hotfix/2.1.1 && git push
git checkout release/2.2 && git cherry-pick <the fix>
```

> **The incident is not over until this is done**
> 
> A fix that lives only on the hotfix branch comes undone at the next release usually a fortnight later when nobody remembers.

---

## 7. Write It Up

```markdown
## Incident 2026-08-01
Symptom, impact, timeline, cause, fix, what would have caught it.
```

The postmortem is what stops the class of bug rather than the instance. Write it while the details are fresh, and keep it blameless so people report things next time.

---

