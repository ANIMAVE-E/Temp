# Reordering Commits

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reordering-commits

Interactive rebase lets you change the order of commits. Moving lines in a text file is all it takes.

---

## 1. Moving the Lines

![Commits reordered by rearranging the rebase todo list](../images/reordering-commits/1785575212682-233019146.png)

```bash
git rebase -i HEAD~3

# pick abc1234 Add feature A
# pick def5678 Fix a typo in the README
# pick 9012abc Add feature B

# reorder to
# pick def5678 Fix a typo in the README
# pick abc1234 Add feature A
# pick 9012abc Add feature B
```

The list is oldest at the top, which is the opposite of `git log`. Cutting and pasting a line moves that commit.

---

## 2. Why You Would

- Grouping related commits so they can be squashed
- Moving an unrelated fix to the front so it can be merged separately
- Putting a refactor before the feature that depends on it

---

## 3. A Real-Life Analogy

Rearranging slides before a presentation.

The content is the same. The order is what decides whether the argument makes sense to the audience.

---

## 4. Conflicts Are Likely

```bash
git status                 # see what conflicted
# fix the files
git add resolved-file.js
git rebase --continue
```

Commits touching the same lines will conflict when reordered, because each one was written expecting the other to have happened.

Independent commits reorder cleanly. That is another argument for keeping them atomic.

---

## 5. Every Hash Changes

```bash
git log --oneline        # all new hashes from the reorder point down
```

A commit's hash includes its parent, so moving one changes every commit after it. That is why reordering is only safe on unpushed or personal branches.

---

## 6. Pulling One Commit Out

```bash
git rebase -i HEAD~5        # delete the line to drop it
git cherry-pick abc1234      # then apply it somewhere else
```

Deleting a line from the todo list removes that commit. Cherry-picking it onto another branch first is how you move a fix that belongs elsewhere.

---

## 7. Abort If It Gets Messy

```bash
git rebase --abort

# or after finishing
git reflog
git reset --hard HEAD@{5}
```

A reorder with conflicts in every step is usually a sign that the commits are too entangled to separate. Aborting and squashing them instead is often the better answer.

---

