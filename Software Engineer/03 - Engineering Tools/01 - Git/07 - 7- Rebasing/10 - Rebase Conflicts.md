# Rebase Conflicts

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/rebase-conflicts

A rebase applies commits one at a time, so conflicts arrive one at a time. That is easier per conflict and can mean more of them.

---

## 1. The Loop

![Fixing a conflict staging and continuing for each commit](../images/rebase-conflicts/1785575617543-846958745.png)

```bash
git rebase main
# CONFLICT in src/config.js

# fix the file
git add src/config.js
git rebase --continue
# and it may stop again on the next commit
```

---

## 2. Ours and Theirs Are Swapped

```bash
git checkout --ours src/config.js        # the new base, main
git checkout --theirs src/config.js      # your commit being applied
```

During a rebase, ours is the branch you are rebasing onto and theirs is your own work. It is backwards from a merge and it catches everyone out.

Git is replaying your commits onto main, so from its point of view main is the current branch.

---

## 3. A Real-Life Analogy

Moving into a flat one box at a time.

Each box that does not fit gets sorted out on the spot. A single lorry load would mean sorting everything at once, in the hallway.

---

## 4. The Same Conflict Repeatedly

```bash
git config --global rerere.enabled true
git rerere status
git rerere diff
```

If five of your commits touch the same lines, you resolve the same conflict five times. `rerere` records the first resolution and replays it for the rest.

> **Turn it on before you need it**
> 
> rerere only helps if it was enabled when you resolved the conflict the first time. Set it globally and forget about it.

---

## 5. Skipping a Commit

```bash
git rebase --skip
```

Use this only when the commit's change is genuinely already present on the new base. Skipping to make a conflict go away silently loses work.

---

## 6. Seeing Where You Are

```bash
git status
# interactive rebase in progress; onto 8b1e4f6
# Last commands done (2 commands done)
# Next command to do: pick 9012abc

git log --oneline HEAD -3        # what has been applied so far
```

---

## 7. Reduce Them at the Source

```bash
git fetch origin && git rebase origin/main        # daily
git rebase -i main                                 # squash first, then rebase
```

Rebasing daily keeps each conflict small. Squashing a messy branch before rebasing means one commit to resolve instead of twelve.

---

