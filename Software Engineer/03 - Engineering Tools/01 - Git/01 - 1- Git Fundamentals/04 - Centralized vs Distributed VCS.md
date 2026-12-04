# Centralized vs Distributed VCS

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/centralized-vs-distributed-vcs

This is the difference that shapes everything else about Git. It is worth being precise about.

---

## 1. Where the History Lives

![One server holding history against every clone holding it](../images/centralized-vs-distributed-vcs/1785572667420-337293255.png)

In a centralised system the server has the history and you have a working copy of one version. In a distributed system every clone has the complete history.

```bash
du -sh .git        # the entire project history, on your disk
```

---

## 2. What That Means Day to Day

![An unreachable server stopping work in SVN and not in Git](../images/centralized-vs-distributed-vcs/1785572667420-382131952.png)

On a train with no connection, a centralised system lets you edit files and nothing else. No commits, no history, no branching.

Git lets you do everything except exchange work with other people. You commit twenty times and push all of them when you reconnect.

---

## 3. A Real-Life Analogy

A single master ledger against everyone keeping a full copy.

With one ledger, the office has to be open to record anything. With copies, everyone records their own entries and reconciles later.

---

## 4. Branching Costs Nothing

```bash
git checkout -b experiment    # instant
git checkout main             # instant
git branch -d experiment      # gone
```

In Subversion a branch was a server side copy of a directory. It was slow enough that teams avoided branching, which meant everyone worked on trunk and stepped on each other.

In Git a branch is a forty byte file containing a commit id. That single fact is why modern workflows are built around branches.

---

## 5. Every Clone Is a Backup

A centralised server holds the only copy of history. Losing it without a backup loses everything.

With Git, any developer's clone can become the new origin. The project survives as long as one person has a recent copy.

```bash
git remote set-url origin git@newserver:project.git
git push --all
git push --tags
```

---

## 6. There Is Still a Central Repository

This confuses people. Git is distributed and almost every team still has one repository they treat as authoritative.

That is a convention rather than a technical requirement. GitHub is not special to Git, it is just the clone everyone agreed to sync through.

---

## 7. Where Centralised Still Wins

- Very large binary assets, where cloning full history is impractical.
- Locking a file so only one person can edit it, which Git does not do well.
- Fine grained permissions on individual directories.

Game studios and CAD teams still use Perforce for exactly these reasons. Git LFS narrows the gap and does not close it entirely.

---

