# Local Repository

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/local-repository

The local repository is everything inside `.git`. It holds the complete history and it works with no network at all.

---

## 1. It Is Complete

![The local repository holding every commit and branch](../images/local-repository/1785572667961-874908994.png)

```bash
git log --all --oneline | wc -l    # every commit you have
git branch -a                      # every branch you know about
du -sh .git                        # the whole history on disk
```

A clone is not a checkout of one version. It is the entire project's past, on your disk.

---

## 2. What Works Offline

- Committing, as often as you like.
- Creating, switching and deleting branches.
- Viewing history and comparing any two commits.
- Merging, rebasing and reverting.
- Searching the entire history.

Only exchanging work with other people needs a network. That is `fetch`, `pull` and `push`, and nothing else.

---

## 3. A Real-Life Analogy

Owning a copy of the whole archive rather than borrowing one file.

You can read anything, compare any two editions and add your own, all without asking anyone. Only sharing your additions needs the post.

---

## 4. Commits Are Local Until Pushed

```bash
git commit -m "work in progress"
git log origin/main..HEAD        # commits not yet on the remote
git status
Your branch is ahead of 'origin/main' by 3 commits.
```

Committing does not share anything. That is what makes it safe to commit often, including work you are not sure about.

---

## 5. It Is a Backup Until It Is Not

Every clone protects the project against the server dying. It does not protect your unpushed commits against your laptop dying.

```bash
git push origin feature/wip      # push work in progress too
```

Pushing a work in progress branch costs nothing and means your machine is no longer the only copy.

---

## 6. Remote Tracking Branches

```bash
git branch -a
* main
  remotes/origin/main
  remotes/origin/develop
```

`origin/main` is your local record of where the remote's `main` was the last time you talked to it. It is not live.

`git fetch` updates it. Until you fetch, that reference can be days out of date, which is why `git log origin/main` sometimes looks wrong.

---

## 7. Recovering From the Local Repository

```bash
git reflog                      # everywhere HEAD has been
git reset --hard HEAD@{5}       # go back to one of them
git fsck --lost-found           # find unreachable objects
```

Because objects are never modified, work that looks lost is usually still in the object database. The reflog is how you find your way back to it.

---

