# Git vs SVN

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-vs-svn

Subversion was the standard before Git and plenty of projects still run on it. Comparing them directly makes Git's design choices clearer.

---

## 1. The Core Difference

![An SVN branch as a directory copy against a Git branch as one file](../images/git-vs-svn/1785572947298-841372892.png)

|  | SVN | Git |
|---|---|---|
| History | On the server | In every clone |
| Commit | Goes straight to the server | Local until pushed |
| Branch | A server side directory copy | A pointer to a commit |
| Offline work | Very limited | Everything except sharing |
| Revision numbers | Sequential 1 2 3 | SHA hashes |

---

## 2. Revision Numbers Against Hashes

SVN gives every commit a number that increases. Revision 482 is obviously after revision 481, which is genuinely convenient.

Git uses a hash of the content. There is no ordering you can read off, because with distributed history there is no single sequence to number.

```bash
git log --oneline
a3f9c2d Add login page
7b1e4a8 Fix header spacing
```

You lose readable ordering and gain the guarantee that a hash identifies exactly one state of the project everywhere.

---

## 3. A Real-Life Analogy

A shared filing cabinet against everyone having the full archive.

The cabinet is simpler to explain and it is a queue when several people need it. Full copies are more to carry and nobody waits.

---

## 4. Partial Checkouts

```bash
svn checkout https://server/repo/trunk/subdir   # just one folder
```

SVN can check out a subdirectory. Git clones everything by default, which is a real problem for very large repositories.

```bash
git clone --filter=blob:none --sparse url
git sparse-checkout set subdir
```

Modern Git has sparse checkout and partial clone, which get most of the way there. They are newer and less familiar than the SVN equivalent.

---

## 5. File Locking

SVN can lock a file so only one person edits it. That matters enormously for binary files that cannot be merged, such as images or design documents.

Git has no real equivalent. Two people editing the same PSD produce a conflict that nothing can resolve automatically.

---

## 6. Migrating

```bash
git svn clone https://server/repo --stdlayout
git svn rebase        # pull new SVN commits
git svn dcommit       # push back to SVN
```

`git svn` lets you use Git locally against an SVN server. It is a reasonable way to work while a team migrates, and a poor permanent arrangement.

---

## 7. Why Git Won

Cheap branching changed how teams work, and code review built on pull requests only makes sense when branches are free.

GitHub then made Git the default for open source, and everything else followed the tooling.

---

