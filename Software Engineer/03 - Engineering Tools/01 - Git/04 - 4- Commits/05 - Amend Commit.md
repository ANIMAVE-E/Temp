# Amend Commit

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/amend-commit

`git commit --amend` replaces the last commit. It is the quickest fix for a typo in a message or a file you forgot to add.

---

## 1. It Replaces It Does Not Edit

![The old commit replaced by a new one with a different hash](../images/amend-commit/1785575212681-318168651.png)

```bash
git commit --amend -m "Fix the redirect loop"

git add forgotten.js
git commit --amend --no-edit
```

The old commit is not modified. A new one is created with a new hash and the branch is moved to it, leaving the original unreachable.

---

## 2. The Everyday Uses

```bash
git commit --amend --no-edit           # add staged changes, keep the message
git commit --amend                      # open the editor to fix the message
git commit --amend --author="Asha <asha@example.com>"
```

`--no-edit` is the one you will type most. It quietly folds whatever is staged into the last commit.

---

## 3. A Real-Life Analogy

Retyping a letter rather than crossing a word out.

The result is clean and the original is gone. That is fine until you have already posted a copy to someone.

---

## 4. Only Before Pushing

```bash
git commit --amend                  # local, fine
git push --force-with-lease          # after amending a pushed commit
```

Amending a pushed commit changes the hash, so the remote and your local branch disagree. Anyone who pulled the old one now has a commit that no longer exists upstream.

On a personal branch this is normal. On a shared branch it causes real disruption.

---

## 5. Recovering From a Bad Amend

```bash
git reflog
# abc1234 HEAD@{1}: commit: the original message

git reset --hard HEAD@{1}
```

The original commit is still in the object database and the reflog knows its hash. Nothing is actually lost until garbage collection runs, which is typically 90 days later.

---

## 6. Amend Against Fixup

```bash
git commit --amend                       # only the very last commit

git commit --fixup=abc1234                # for an older commit
git rebase -i --autosquash abc1234~1
```

`--amend` only reaches the tip. For a commit further back, a fixup commit plus an autosquash rebase does the same job.

---

## 7. Watch the Author Date

```bash
git commit --amend --no-edit --date=now
git log --format="%ad %cd %s" -1
```

Amending keeps the original author date and updates the committer date. Most tools show the author date, so an amended commit can appear older than commits made before it.

---

