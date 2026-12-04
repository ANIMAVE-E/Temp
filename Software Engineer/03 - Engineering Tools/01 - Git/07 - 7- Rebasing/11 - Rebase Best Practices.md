# Rebase Best Practices

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/rebase-best-practices

Rebase is safe on your own work and disruptive on shared work. Almost every rule follows from that one line.

---

## 1. The Rules

![Rebasing your own branch is safe rebasing a shared one is not](../images/rebase-best-practices/1785575617543-810614025.png)

- Rebase your own branch as often as you like
- Rebase onto main before opening a pull request
- Never rebase a branch someone else is working on
- Never rebase main

---

## 2. Rebase Early and Often

```bash
git fetch origin
git rebase origin/main
```

Doing this once a day means each conflict is small and in context. Doing it once at the end means every conflict at once, three weeks after you wrote the code.

---

## 3. A Real-Life Analogy

Tidying as you cook against tidying at the end.

The same total work either way, except one of them is a series of thirty second jobs and the other is an hour you have to schedule.

---

## 4. Use force-with-lease

```bash
git push --force-with-lease        # refuses if the remote moved
git push --force                    # overwrites regardless
```

`--force-with-lease` checks that the remote is where you last saw it. If a colleague pushed in the meantime, it refuses instead of destroying their commit.

```bash
git config --global alias.pushf 'push --force-with-lease'
```

---

## 5. Clean Up Before Review

```bash
git rebase -i main        # squash the noise, reword the messages
git push --force-with-lease
```

A reviewer reading eight commits called wip is reading noise. Twenty minutes tidying the branch gets you a better review.

Do it before review starts, not during, or the reviewer loses track of what changed.

---

## 6. Do Not Rebase During Review

```bash
git commit --fixup=abc1234        # while under review
git push

git rebase -i --autosquash main   # once approved
git push --force-with-lease
```

Force pushing mid review resets the reviewer's read markers and their comments lose their anchors. Fixup commits keep everything visible until the end.

---

## 7. Know the Escape Routes

```bash
git rebase --abort               # during
git reflog                        # after
git reset --hard HEAD@{5}
git reset --hard origin/feature   # if the remote still has the old version
```

Nothing is lost until the reflog expires. Knowing that makes rebasing a lot less nerve wracking.

---

