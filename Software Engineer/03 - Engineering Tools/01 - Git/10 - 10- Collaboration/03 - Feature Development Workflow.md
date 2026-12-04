# Feature Development Workflow

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/feature-development-workflow

The everyday loop on a team with write access. It is short enough to become automatic and that is the point.

---

## 1. The Loop

![Pull branch commit push review and merge](../images/feature-development-workflow/1785585818763-253181661.png)

```bash
git checkout main && git pull
git checkout -b feature/PROJ-142-password-reset

# work, commit in small pieces
git push -u origin feature/PROJ-142-password-reset

# open a pull request, get it reviewed, merge
git checkout main && git pull
git branch -d feature/PROJ-142-password-reset
```

---

## 2. Start From a Current main

```bash
git checkout main
git pull
```

Two seconds that prevent an hour of conflicts. Branching from a week old main means your branch starts a week behind.

---

## 3. A Real-Life Analogy

Checking out a library book, reading it and returning it.

The same short sequence every time. It becomes automatic, and when everyone follows it the library stays usable.

---

## 4. Commit as You Go

```bash
git add -p
git commit -m "Add the token table migration"
git commit -m "Add the reset request endpoint"
```

Small commits give you a safety net while working and something readable to review afterwards. They can always be squashed at the end.

---

## 5. Stay Current While You Work

```bash
git fetch origin
git rebase origin/main
```

Once a day on anything that takes more than a day. Each conflict is small and you fix it in the context you wrote the code in.

---

## 6. Tidy Before Review

```bash
git rebase -i origin/main        # squash the noise, fix the messages
git push --force-with-lease
```

Do this before asking for review, not during. A reviewer looking at eight commits called wip is reading noise instead of your change.

---

## 7. Clean Up After

```bash
git checkout main && git pull
git branch -d feature/PROJ-142-password-reset
git fetch --prune
```

Most hosts delete the remote branch on merge automatically. Turn that on and the only thing left is the local one.

---

