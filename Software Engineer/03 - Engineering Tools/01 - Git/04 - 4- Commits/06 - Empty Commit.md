# Empty Commit

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/empty-commit

Git normally refuses to commit when nothing has changed. `--allow-empty` overrides that, and there are a handful of times you want it.

---

## 1. Creating One

![A commit with no file changes triggering a pipeline](../images/empty-commit/1785575212681-814506657.png)

```bash
git commit --allow-empty -m "Trigger deployment pipeline"
git push
```

The commit has a parent, an author and a message, and its tree is identical to its parent's. It is a real commit in every other respect.

---

## 2. Why You Would

- Re-running a CI pipeline that failed for an unrelated reason
- Marking the start of a branch so it can be pushed before any work
- Recording an event, such as a deployment or an approval
- Testing a hook or a webhook without touching code

---

## 3. A Real-Life Analogy

Signing the visitors book without going anywhere.

Nothing in the building changed. The record that you were there at that time is the entire point.

---

## 4. Re-running a Pipeline

```bash
git commit --allow-empty -m "ci: retrigger after runner outage"
git push
```

This works everywhere, which is why people reach for it. Most CI systems have a re-run button that does the same thing without adding to history, so prefer that when it exists.

---

## 5. Opening a Pull Request Early

```bash
git checkout -b feature/new-billing
git commit --allow-empty -m "Start work on new billing"
git push -u origin feature/new-billing
```

A branch with no commits cannot be pushed. An empty commit lets you open a draft pull request and start a discussion before writing any code.

---

## 6. Empty Messages Too

```bash
git commit --allow-empty-message -m ""
```

A separate flag, and one that is almost never a good idea. A commit with no message is invisible in a log and impossible to reason about later.

---

## 7. Removing Them

```bash
git rebase -i main        # delete the lines, or
git rebase --onto main abc1234^ abc1234
```

Empty commits used to trigger CI accumulate quickly and add nothing to history. Squashing them out before merging keeps the log honest.

Note that `git rebase` drops empty commits by default unless you pass `--keep-empty`.

---

