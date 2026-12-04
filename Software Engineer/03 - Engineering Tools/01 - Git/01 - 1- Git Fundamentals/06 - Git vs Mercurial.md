# Git vs Mercurial

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-vs-mercurial

Mercurial appeared at almost the same time as Git, solving the same problem in a similar way. Comparing them shows what Git chose to prioritise.

---

## 1. Same Idea Different Feel

![Git offering more power and Mercurial offering more simplicity](../images/git-vs-mercurial/1785572667421-732458061.png)

Both are distributed. Both give every clone the full history. Both branch cheaply.

Mercurial aimed for a consistent, safe command set. Git aimed for flexibility and speed, and accepted a sharper learning curve.

---

## 2. History Is Immutable by Default

```bash
git rebase -i HEAD~5        # rewrite five commits
git commit --amend           # change the last one
```

Git makes rewriting history easy. Mercurial made it deliberately hard, on the view that published history should not change.

That is the philosophical split. Git treats history as something you curate before sharing. Mercurial treats it as a record.

---

## 3. A Real-Life Analogy

A workshop with power tools against one with hand tools.

The power tools do more and faster. They also remove fingers. Neither choice is wrong and they suit different people.

---

## 4. Branching

|  | Git | Mercurial |
|---|---|---|
| Lightweight branches | The normal way | Bookmarks added later |
| Named branches | Not a separate concept | Recorded permanently in commits |
| Deleting a branch | Trivial | Named branches are permanent |

Mercurial's named branches are part of the commit itself, so a branch name is history. Git's branches are just movable labels, which is why deleting one changes nothing.

---

## 5. Why Git Won Anyway

The technical differences are small. The outcome was decided by GitHub.

GitHub launched in 2008 with a good interface, free hosting for open source and pull requests. Bitbucket supported Mercurial and eventually dropped it. Network effects did the rest.

---

## 6. What Mercurial Did Better

- A more consistent command set with fewer ways to do the same thing.
- Better default protection against losing work.
- Clearer error messages.
- Extensions rather than a hundred built in commands.

Anyone who has explained the difference between `reset`, `revert`, `restore` and `checkout` will recognise the appeal.

---

## 7. Where You Might Meet It

Some large organisations still use Mercurial internally, often with their own extensions for very large repositories.

The concepts transfer almost completely. Commits, branches, merges and remotes mean the same things, and only the commands differ.

---

