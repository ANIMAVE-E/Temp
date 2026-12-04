# Types of Version Control

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/types-of-version-control

Version control did not arrive fully formed. It went through three designs, and knowing them explains why Git works the way it does.

---

## 1. Three Generations

![Local centralised and distributed version control](../images/types-of-version-control/1785572667417-73421734.png)

- **Local** kept history in a database on your own machine. Nothing was shared.
- **Centralised** put history on one server that everyone connected to.
- **Distributed** gives every person a complete copy of the whole history.

Each one solved the previous one's biggest problem, and introduced a new trade.

---

## 2. Local Version Control

The first systems, such as RCS, tracked changes to files on one computer. They worked and they had one obvious limit.

Two people could not collaborate at all. The history lived on one machine and there was no mechanism for sharing it.

---

## 3. Centralised Version Control

CVS and later Subversion put the history on a server. Everyone checked out a working copy, made changes and committed back.

That solved collaboration. It also created a single point of failure and made every operation depend on the network.

---

## 4. A Real-Life Analogy

Three ways to run a library.

Local is a private bookshelf. Centralised is one library everyone borrows from. Distributed is everyone owning a complete copy and comparing notes about what changed.

---

## 5. Distributed Version Control

Git and Mercurial gave every developer the entire history. A clone is not a working copy, it is a full repository.

```bash
git clone https://github.com/user/project.git
cd project
git log        # the whole history, offline
```

Almost every operation is local and therefore instant. Committing, branching, viewing history and comparing versions need no network at all.

---

## 6. What Distributed Actually Changed

| Operation | Centralised | Distributed |
|---|---|---|
| Commit | Needs the server | Local and instant |
| View history | Needs the server | Local |
| Create a branch | Server side often slow | Milliseconds |
| Work offline | Barely | Fully |
| Server dies | History may be lost | Every clone is a backup |

Cheap branching is the one that changed how people work. When a branch costs nothing, you make one per feature instead of per release.

---

## 7. The Cost

Distributed systems are harder to learn. There is no single authoritative history handed to you, so you have to understand fetching, merging and what your copy knows that others do not.

The next topic looks at that difference directly.

---

