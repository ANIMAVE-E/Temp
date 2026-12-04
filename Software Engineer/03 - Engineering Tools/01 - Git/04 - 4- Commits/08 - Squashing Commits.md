# Squashing Commits

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/squashing-commits

Squashing combines several commits into one. It is how a branch of twelve messy commits becomes one clean entry in main.

---

## 1. Combining Them

![Several small commits combined into one](../images/squashing-commits/1785575212682-193859019.png)

```bash
git rebase -i HEAD~3

# pick   abc1234 Add login form
# squash def5678 Fix typo
# squash 9012abc Fix it properly
```

Keep `pick` on the first line and change the rest to `squash`. Git then opens an editor so you can write one message for the combined commit.

---

## 2. squash Against fixup

```bash
squash        # combine, and let me edit the messages together
fixup         # combine, and throw the message away
```

Use `fixup` for the fix typo commits, which is most of them. It skips the editor entirely.

---

## 3. A Real-Life Analogy

Rewriting a page of crossed out drafts as one clean paragraph.

The final text is what anyone will read. The eleven attempts that got you there are not information the reader needs.

---

## 4. Squash on Merge

```bash
git merge --squash feature/login
git commit -m "Add login flow"
```

This brings all the branch's changes in as one commit without any interactive editing. GitHub's squash and merge button does exactly this.

The branch's individual commits are not recorded in main, which is the point and also the cost.

---

## 5. Squashing Everything on a Branch

```bash
git rebase -i $(git merge-base HEAD main)

# or
git reset --soft $(git merge-base HEAD main)
git commit -m "Add login flow"
```

The `reset --soft` form is quicker and does the same thing. It moves the branch back to where it left main with every change still staged.

---

## 6. When Not To

Squashing a branch that contains genuinely separate changes destroys information. A refactor and a bug fix squashed together cannot be reverted independently.

Squash the noise, keep the structure. If each commit in the branch stands on its own, leave them.

---

## 7. It Rewrites History

```bash
git push --force-with-lease
```

Squashing changes hashes, so a pushed branch needs a force push. Use `--force-with-lease`, which refuses if someone else has pushed since you last fetched.

Never squash commits on a shared branch that others are building on.

---

