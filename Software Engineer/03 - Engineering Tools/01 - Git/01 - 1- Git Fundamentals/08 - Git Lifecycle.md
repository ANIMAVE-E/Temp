# Git Lifecycle

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-lifecycle

A change moves through four places on its way from your editor to the shared repository. Understanding those four is most of understanding Git.

---

## 1. The Four Places

![A change moving from the working directory to a remote](../images/git-lifecycle/1785572667422-643224350.png)

| Place | Holds |
|---|---|
| Working directory | The files you edit |
| Staging area | What will go in the next commit |
| Local repository | Every commit you have made |
| Remote repository | What the team shares |

---

## 2. Moving Between Them

```bash
git add file.txt        # working directory -> staging
git commit -m "..."     # staging -> local repository
git push                # local repository -> remote
```

Three commands, three transitions. Everything else in Git is a variation on moving things between these four places.

---

## 3. A Real-Life Analogy

Writing, then a pile on the desk, then the filing cabinet, then the archive.

You write freely. You gather the pages that belong together into a pile. You file the pile as one document. Someone collects it for the shared archive.

---

## 4. Why the Staging Area Exists

```bash
git status
modified:   src/login.js
modified:   src/styles.css
modified:   notes.txt

git add src/login.js
git commit -m "Fix login timeout"
```

You changed three files for two unrelated reasons. Staging lets you commit the login fix on its own and leave the rest for a separate commit.

Most version control systems commit everything you changed. The staging area is what makes focused commits practical.

---

## 5. Checking Where Things Are

```bash
git status                # a summary of all four
git diff                  # working directory against staging
git diff --staged         # staging against the last commit
git log origin/main..HEAD # local commits not yet pushed
```

Those four commands answer where is my change right now, which is the question behind most Git confusion.

---

## 6. Going Backwards

```bash
git restore --staged file.txt   # staging -> working directory
git restore file.txt            # discard working changes
git reset --soft HEAD~1         # last commit -> staging
```

Each transition has a reverse. `git restore file.txt` is the one to be careful with, because uncommitted changes are the only thing Git cannot recover.

---

## 7. The Remote Is Optional

Everything up to the local repository works with no network and no server. You can use Git entirely on your own machine.

The remote exists to share work with other people and to have a copy somewhere else. It is a convention rather than a requirement.

---

