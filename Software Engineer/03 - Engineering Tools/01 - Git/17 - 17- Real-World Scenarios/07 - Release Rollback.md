# Release Rollback

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-rollback

Rolling back is an operational action and reverting is a Git action. A real rollback usually needs both.

---

## 1. Two Separate Steps

![Redeploying the old artifact and reverting on main](../images/release-rollback/1785586812192-863380316.png)

```bash
# 1. stop the bleeding: redeploy the previous artifact
kubectl rollout undo deployment/app

# 2. put the code back: revert on main
git revert -m 1 <the merge commit>
git push
```

Skipping the second step means the next deploy ships the broken code again.

---

## 2. Redeploying an Old Tag

```bash
docker pull registry/app:v2.0.0
kubectl set image deployment/app app=registry/app:v2.0.0
```

Deploying an image that already exists is the fastest possible rollback. It only works if you kept the old images, which is worth checking before you need to.

---

## 3. A Real-Life Analogy

Pulling a product from the shelves.

Getting it out of the shops is urgent. Fixing the production line is separate and both have to happen.

---

## 4. Migrations Are the Blocker

```sql
-- reversible: rolling back the code is fine
ALTER TABLE users ADD COLUMN reset_token TEXT;

-- not reversible: the old code cannot run
ALTER TABLE users DROP COLUMN legacy_id;
```

Expand then contract keeps every step reversible. Add the column, ship the code that uses it, and only drop the old one a release later.

---

## 5. Reverting a Squashed Merge

```bash
git revert abc1234                    # squash merge, one commit
git revert -m 1 abc1234                # merge commit, needs the parent
```

Which command you need depends on how the pull request was merged. Squash merges are simpler here, which is one small argument for them.

---

## 6. Re-releasing After the Fix

```bash
git revert <the revert commit>        # bring the feature back
# fix the actual bug
git tag -a v2.1.1
```

Reverting the revert restores the original change, and then you fix what was wrong. Trying to reconstruct it by hand is how work gets lost.

---

## 7. Practise It

```bash
# in staging: deploy, then immediately roll back
```

A rollback path that has never been exercised usually does not work. Ten minutes in staging once a quarter is much better than finding out live.

---

