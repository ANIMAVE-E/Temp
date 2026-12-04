# Commit Best Practices

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-best-practices

Good commits cost a few extra seconds each and save hours the first time something goes wrong.

---

## 1. The Three Rules

![Small scope a working build and a message explaining why](../images/commit-best-practices/1785575212681-785728875.png)

- One logical change per commit
- The project builds and tests pass at every commit
- The message explains why, since the diff already shows what

---

## 2. Commit Often Push Deliberately

```bash
git commit -m "wip"        # locally, fine
git rebase -i main          # tidy up before pushing
```

Local commits are free and cost nothing to rewrite. Cleaning them into a coherent set before pushing gives you both a safety net while working and a readable history afterwards.

---

## 3. A Real-Life Analogy

Notes during a meeting against the minutes afterwards.

Both are useful. Nobody wants the raw notes circulated, and the minutes would be much harder to write without them.

---

## 4. Never Commit Secrets

```bash
git status                        # look before every commit
cat .gitignore

git diff --staged | grep -i -E "password|secret|api_key|token"
```

A committed secret is in history forever, even if the next commit removes it. Rotating the credential is always required, and removing it from history is a separate and painful job.

> **Catch it before it happens**
> 
> A pre-commit hook running gitleaks or git-secrets stops this at the point where it is still cheap to fix.

---

## 5. Do Not Commit Generated Files

```bash
# .gitignore
node_modules/
dist/
*.log
.env
.DS_Store
```

Anything a build produces should be rebuilt, not stored. Committed build output creates conflicts on every merge and inflates the repository permanently.

---

## 6. Review Your Own Diff First

```bash
git diff --staged
```

Reading your own change before committing catches debug statements, commented out code and the file you did not mean to include. It takes ten seconds.

---

## 7. Set Your Identity Properly

```bash
git config --global user.name "Asha Kumar"
git config --global user.email "asha@example.com"

# per repository, for work against personal
git config user.email "asha@company.com"
```

Commits made with the wrong email do not link to your account on GitHub and cannot be fixed without rewriting history. Set this before the first commit in any new clone.

---

