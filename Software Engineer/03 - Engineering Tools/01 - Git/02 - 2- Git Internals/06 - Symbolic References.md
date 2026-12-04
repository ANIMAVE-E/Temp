# Symbolic References

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/symbolic-references

Most refs contain a hash. A symbolic ref contains the name of another ref, which is how HEAD knows which branch you are on.

---

## 1. A Ref Pointing at a Ref

![HEAD naming a branch which names a commit](../images/symbolic-references/1785572947301-294570292.png)

```bash
cat .git/HEAD
ref: refs/heads/main

git symbolic-ref HEAD
refs/heads/main
```

Two levels of indirection. HEAD names a branch and the branch names a commit.

---

## 2. Why It Works That Way

Committing has to advance the branch, not just HEAD. If HEAD held a hash directly, Git would not know which branch to move.

```bash
git commit -m "..."
# HEAD is unchanged, still ref: refs/heads/main
# refs/heads/main now holds the new hash
```

HEAD stays pointing at the branch and the branch moves. That is the normal case.

---

## 3. A Real-Life Analogy

A note saying see the whiteboard rather than a number written down.

The whiteboard changes. The note keeps working, because it names where to look instead of copying the answer.

---

## 4. Detached HEAD

```bash
git checkout a3f9c2d
cat .git/HEAD
a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2
```

Now HEAD holds a hash directly with no `ref:` prefix. It is detached, meaning it names a commit rather than a branch.

Commits made here advance HEAD and no branch. That is why leaving makes them unreachable.

---

## 5. Other Symbolic Refs

```bash
cat .git/refs/remotes/origin/HEAD
ref: refs/remotes/origin/main

git symbolic-ref refs/remotes/origin/HEAD
```

`origin/HEAD` records which branch the remote considers its default. That is what makes `git clone` check out `main` rather than something else.

---

## 6. Changing One

```bash
git symbolic-ref HEAD refs/heads/develop     # switch without touching files
git symbolic-ref --delete refs/remotes/origin/HEAD
git remote set-head origin -a                # ask the remote and set it
```

The first command is unusual and occasionally useful. It changes which branch you are on without updating the working directory, which is exactly what `git checkout` does plus the file updates.

---

## 7. Reading Them Safely

```bash
git rev-parse HEAD              # always gives a hash
git rev-parse --abbrev-ref HEAD # the branch name, or HEAD if detached
git branch --show-current       # empty when detached
```

In a script, `--abbrev-ref` is what you want for a branch name. It returns the literal string `HEAD` when detached, which is a usable signal.

---

