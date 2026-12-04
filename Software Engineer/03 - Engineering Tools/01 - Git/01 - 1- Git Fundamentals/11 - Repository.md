# Repository

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/repository

A repository is a project plus its complete history. In Git that is a folder with a `.git` directory inside it.

---

## 1. Two Parts

![A repository as a working directory plus the .git directory](../images/repository/1785572667422-112541684.png)

```bash
git init myproject
cd myproject
ls -a
.  ..  .git
```

The working directory holds files you edit. `.git` holds everything Git knows. Together they are the repository.

---

## 2. Creating One

```bash
git init                          # in an existing folder
git init myproject                # a new folder
git clone https://host/repo.git   # a copy of an existing one
```

`git init` creates `.git` with an empty object database. Nothing is tracked until you add something.

---

## 3. A Real-Life Analogy

A workshop with an archive room attached.

You work on the bench. Finished states are recorded in the archive next door. Remove the archive and you have a workshop with whatever is currently on the bench.

---

## 4. Bare Repositories

```bash
git init --bare project.git
ls project.git
HEAD  config  objects/  refs/
```

A bare repository has no working directory. It is only the `.git` contents, at the top level.

This is what a server holds. Nobody edits files there, so a working directory would only be confusing, and pushing to a non-bare repository is rejected for exactly that reason.

---

## 5. Configuration

```bash
git config --local user.email "asha@work.com"    # this repository
git config --global user.email "asha@home.com"   # all your repositories
git config --list --show-origin                  # what is set and from where
```

Local settings override global ones. Setting a work email per repository is the usual reason to use the local scope.

---

## 6. Checking You Are In One

```bash
git rev-parse --is-inside-work-tree
git rev-parse --show-toplevel        # the repository root
```

Git commands work from any subdirectory by walking up until they find `.git`. That is why `git status` works three folders deep.

It is also why running a Git command in your home directory can unexpectedly find a repository you forgot was there.

---

## 7. Deleting the History

```bash
rm -rf .git
```

That removes all history and leaves the files. The folder becomes ordinary and every commit is gone.

Occasionally deliberate, for example when using an existing project as a starting point for a new one. Never recoverable.

---

