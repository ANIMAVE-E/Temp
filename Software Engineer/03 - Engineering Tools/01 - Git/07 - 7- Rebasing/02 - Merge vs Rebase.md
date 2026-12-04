# Merge vs Rebase

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-vs-rebase

Both combine work from two branches. They differ in what the history looks like afterwards and in whether hashes change.

---

## 1. The Difference

![Merge preserving history against rebase producing a straight line](../images/merge-vs-rebase/1785575617315-573613406.png)

|  | Merge | Rebase |
|---|---|---|
| History | Branch structure preserved | Linear |
| Hashes | Unchanged | All rewritten |
| Extra commit | Yes the merge commit | No |
| Safe when shared | Yes | No |
| Conflicts | All at once | One commit at a time |

---

## 2. A Real-Life Analogy

Keeping every draft against publishing a clean final version.

The drafts record how the thinking developed. The clean version is what anyone actually wants to read six months later.

---

## 3. The Practical Rule

- Rebase your own branch onto main while you work
- Merge the branch into main when it is done
- Never rebase anything someone else has pulled

This gives a tidy branch and a main whose structure is preserved. Most teams that argue about this end up here.

---

## 4. Rebase to Update

```bash
git checkout feature/login
git fetch origin
git rebase origin/main
```

This is the common case and the one worth building a habit around. Your branch stays on top of the latest main and the diff in review is only your changes.

Merging main into your branch instead works and leaves merge commits scattered through the branch's history.

---

## 5. Merge to Integrate

```bash
git checkout main
git merge --no-ff feature/login
```

`--no-ff` keeps a record that this group of commits was one feature. Reverting the whole feature later is then one command.

---

## 6. What Hosts Offer

| Button | Does |
|---|---|
| Create a merge commit | Standard merge full history |
| Squash and merge | One commit branch history discarded |
| Rebase and merge | Commits replayed no merge commit |

Squash and merge is the most popular default because it makes main read as one line per pull request.

---

## 7. Pull Does Both

```bash
git pull                       # merges by default
git pull --rebase              # rebases instead
git config --global pull.rebase true
```

A plain `git pull` on a diverged branch creates a merge commit with a message nobody wrote. Setting `pull.rebase` avoids that entirely.

---

