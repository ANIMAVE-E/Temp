# Fork Workflow

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/fork-workflow

The fork workflow is how almost every open source contribution happens. Six steps, and the first two are done once.

---

## 1. The Sequence

![Fork clone branch commit push and open a pull request](../images/fork-workflow/1785585818762-687357843.png)

```bash
# 1. fork on the website
# 2. clone your fork
git clone https://github.com/you/app.git
cd app

# 3. add the original as upstream
git remote add upstream https://github.com/original/app.git

# 4. branch
git checkout -b fix/typo-in-readme

# 5. commit and push to your fork
git push -u origin fix/typo-in-readme

# 6. open a pull request to the original
```

---

## 2. Why Forks Exist

A public project cannot give push access to everyone who wants to contribute. A fork lets anyone make a full copy, work in it freely and then propose the result.

The maintainer reviews a proposal rather than trusting a stranger with write access.

---

## 3. A Real-Life Analogy

Suggesting changes to a shared document rather than editing it directly.

You work on your own copy and submit it. The owner decides whether it goes in, and nothing happens to the original until they say so.

---

## 4. Always Branch

```bash
git checkout -b fix/the-thing        # do this
# not: commit straight to main on your fork
```

Working on your fork's main makes syncing painful and means you can only have one pull request open at a time. Branch for every change.

---

## 5. Keeping the Fork Current

```bash
git fetch upstream
git checkout main
git merge upstream/main
git push origin main

git checkout fix/the-thing
git rebase main
```

Do this before starting anything new. A pull request based on a three month old main is much harder to merge.

---

## 6. Responding to Review

```bash
# more commits on the same branch
git commit -m "Address review comments"
git push
```

The pull request updates automatically. There is no need to close it and open another.

---

## 7. After It Is Merged

```bash
git checkout main
git fetch upstream && git merge upstream/main
git push origin main

git branch -d fix/the-thing
git push origin --delete fix/the-thing
```

Your change comes back to you through `upstream`, now part of the project's history. The branch has done its job.

---

