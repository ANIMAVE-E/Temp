# Rollback Strategy

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/rollback-strategy

A rollback plan is something you decide before deploying. During an incident there is no time to work out whether going back is even possible.

---

## 1. The Decision

![Choosing between rolling back and fixing forward](../images/rollback-strategy/1785585819935-619954702.png)

```bash
# roll back
git checkout v2.0.0 && deploy

# fix forward
git checkout -b hotfix/2.1.1 v2.1.0
```

Rolling back is faster and safer when it works. It stops working the moment a migration has changed the database in a way the old code cannot read.

---

## 2. Migrations Decide It

```sql
-- reversible
ALTER TABLE users ADD COLUMN reset_token TEXT;

-- not reversible
ALTER TABLE users DROP COLUMN legacy_id;
```

An additive migration lets you roll back the code freely. A destructive one means the old version can no longer run, and you have committed to fixing forward.

> **Expand then contract**
> 
> Deploy the migration that adds then the code that uses it and only remove the old column a release later. Every step stays reversible.

---

## 3. A Real-Life Analogy

Knowing where the fire exits are.

You check on the way in, not when the alarm goes off. The five seconds it takes beforehand is the whole reason it works.

---

## 4. Tags Make It Possible

```bash
git tag -l "v*" --sort=-version:refname | head -5
git checkout v2.0.0
```

Rolling back means redeploying a specific previous build. Without tags you are guessing which commit was live last week.

---

## 5. Reverting in Git

```bash
git revert -m 1 <merge-commit>
git push
```

This puts main back to working code so the next deploy is safe. It is separate from the operational rollback, which is redeploying an old artifact.

---

## 6. Keep Old Artifacts

```bash
docker pull registry/app:v2.0.0
kubectl rollout undo deployment/app
```

The fastest rollback redeploys an image that already exists rather than rebuilding from source. That only works if you kept the old images.

---

## 7. Practise It

```bash
# in staging, deploy then immediately roll back
```

A rollback path that has never been exercised usually does not work. Trying it in staging once a quarter is much better than discovering the problem live.

---

