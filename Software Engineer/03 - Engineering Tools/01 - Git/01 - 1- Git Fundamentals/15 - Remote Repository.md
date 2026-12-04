# Remote Repository

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/remote-repository

A remote is another copy of the repository, usually on a server, that your clone knows how to exchange commits with.

---

## 1. What a Remote Is

![Two clones exchanging commits through a remote](../images/remote-repository/1785572667961-631986807.png)

```bash
git remote -v
origin  https://github.com/user/project.git (fetch)
origin  https://github.com/user/project.git (push)
```

`origin` is just a name. It is the default name given to wherever you cloned from and there is nothing special about it.

---

## 2. It Is Not the Master Copy

Technically, the remote is a peer. It has no more authority than your clone and Git treats them the same.

Teams treat one remote as authoritative by agreement. That convention is what makes collaboration manageable and it is not enforced by Git.

---

## 3. A Real-Life Analogy

A shared noticeboard in a building where everyone has their own notebook.

The board is not more correct than any notebook. It is simply the place everyone agreed to check, which is what makes it useful.

---

## 4. Managing Remotes

```bash
git remote add upstream https://github.com/original/project.git
git remote rename origin github
git remote set-url origin git@github.com:user/project.git
git remote remove old-server
```

A fork workflow usually has two. `origin` is your fork and `upstream` is the project you forked from.

---

## 5. Fetch Pull and Push

```bash
git fetch origin        # download, change nothing locally
git pull origin main    # fetch and merge in one step
git push origin main    # send your commits
```

`fetch` is always safe. It updates your record of the remote and touches nothing you are working on.

`pull` is `fetch` plus `merge`. When a pull surprises you, doing the two steps separately shows you what was about to happen.

---

## 6. Push Is Rejected When You Are Behind

```bash
git push
! [rejected]  main -> main (fetch first)
```

Someone else pushed commits you do not have. Git refuses rather than overwriting their work.

```bash
git pull --rebase
git push
```

`--rebase` replays your commits on top of theirs rather than creating a merge commit, which keeps a linear history.

---

## 7. Several Remotes

```bash
git remote add backup git@backup-server:project.git
git push backup --all
git push backup --tags
```

Pushing to more than one remote is a reasonable backup strategy. Nothing about Git limits you to one.

---

