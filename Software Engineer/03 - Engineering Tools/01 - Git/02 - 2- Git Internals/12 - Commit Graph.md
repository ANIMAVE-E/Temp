# Commit Graph

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-graph

History in Git is a directed acyclic graph. Commits point at their parents and nothing ever points forward.

---

## 1. Nodes and Edges

![Two branches meeting at a common ancestor](../images/commit-graph/1785572947743-28584123.png)

```bash
git log --graph --oneline --all
```

Each commit is a node. Each parent link is an edge pointing backwards. Branches are labels on particular nodes.

---

## 2. Why It Is Acyclic

A commit's hash includes its parents' hashes. A cycle would require a commit to contain a hash that depends on itself, which is not possible.

That guarantee is what lets Git walk history without worrying about infinite loops.

---

## 3. A Real-Life Analogy

A family tree drawn upward.

Everyone points at their parents. Nobody points at their children, and you can always trace back to a common ancestor between two people.

---

## 4. Merge Bases

```bash
git merge-base main feature
7b1e4a8...

git merge-base --is-ancestor main feature && echo "main is an ancestor"
```

The merge base is the most recent commit reachable from both branches. Every merge and every rebase starts by finding it.

It is also what makes a three way merge possible, since it provides the common starting point to compare both sides against.

---

## 5. Walking the Graph

```bash
git log main..feature        # in feature, not in main
git log feature..main        # the reverse
git log main...feature       # in either, not both
git rev-list --count main..feature
```

Two dots means reachable from the right and not the left. Three dots is the symmetric difference. These are the most useful and least known Git operators.

---

## 6. The Commit Graph File

```bash
git commit-graph write --reachable
git config fetch.writeCommitGraph true
ls .git/objects/info/commit-graph
```

On a large repository, walking history means reading thousands of commit objects. The commit graph file caches the parent relationships and generation numbers.

It makes `git log --graph` and merge base calculations dramatically faster. It is a cache, so deleting it loses nothing.

---

## 7. Shapes You Will See

| Shape | Produced by |
|---|---|
| A straight line | Rebasing or a single branch |
| Two lines rejoining | A merge |
| Many parallel lines | Several branches in flight |
| A commit with no parent | The first commit or an orphan branch |

Reading the graph is the fastest way to understand what a team's workflow actually is, regardless of what the documentation claims.

---

