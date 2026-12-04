# Clone vs Fork

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/clone-vs-fork

A clone is a copy on your machine. A fork is a copy on the host, under your account. They solve different problems.

---

## 1. The Difference

![A clone on your machine against a fork on the host](../images/clone-vs-fork/1785585818761-358356372.png)

```bash
git clone https://github.com/company/app.git        # local copy

# fork is done on the website, then
git clone https://github.com/you/app.git             # clone of your fork
```

Cloning is a Git operation. Forking is a feature of GitHub and GitLab, not part of Git at all.

---

## 2. Which One You Need

| Situation | Use |
|---|---|
| You can push to the repository | Clone |
| You cannot push it is someone else's project | Fork |
| Open source contribution | Fork |
| Working on your team's repository | Clone |

If you have write access, forking adds a step for no benefit.

---

## 3. A Real-Life Analogy

Borrowing a book against buying your own copy.

Borrowing means you can read it and cannot write in it. Your own copy is yours to annotate, and passing changes back to the author is a separate conversation.

---

## 4. A Fork Is Just a Repository

```bash
git remote -v
# origin  https://github.com/you/app.git
```

The host remembers which repository it came from, which is what makes the pull request button work. To Git it is an ordinary repository.

---

## 5. A Fork Needs Two Remotes

```bash
git remote add upstream https://github.com/company/app.git
git remote -v
# origin    https://github.com/you/app.git      (push here)
# upstream  https://github.com/company/app.git  (fetch from here)
```

Without `upstream`, your fork slowly falls behind and you have no way to pull in the original project's changes.

---

## 6. Clone Options

```bash
git clone --depth 1 <url>                  # only the latest commit
git clone --branch develop <url>            # start on a branch
git clone --filter=blob:none <url>          # skip old file contents
git clone --bare <url>                      # no working tree
```

A shallow clone is much faster on a large repository and is what CI systems usually do.

---

## 7. Forks Do Not Auto Update

```bash
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
```

A fork is a snapshot from the moment you made it. Nothing keeps it current, which is why a fork left alone for a year is almost useless.

---

