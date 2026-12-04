# Accidentally Committed Secrets

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/accidentally-committed-secrets

This happens to everyone eventually. The order of the response matters more than the speed of any single step.

---

## 1. Rotate First Always

![Rotate rewrite re-clone then add a scanner](../images/accidentally-committed-secrets/1785586812191-826113869.png)

```bash
# 1. revoke the credential and issue a new one, now
# 2. only then think about the history
```

Assume it is compromised the moment it was pushed. Bots scan public repositories within seconds, and a private repository has been cloned by colleagues and CI.

---

## 2. If It Never Left Your Machine

```bash
git rm --cached .env
echo ".env" >> .gitignore
git commit --amend
```

An unpushed commit is the easy case. Amend it away and carry on.

---

## 3. A Real-Life Analogy

Leaving your keys in a shared office.

You change the locks first. Retracing where the keys went is worth doing and it is not what stops someone walking in.

---

## 4. Removing It From History

```bash
pip install git-filter-repo
git filter-repo --path .env --invert-paths

# or just the string
git filter-repo --replace-text expressions.txt
```

Every commit after the secret gets a new hash. This is a coordinated operation for the whole team, not something to do quietly.

---

## 5. Tell Everyone What to Run

```bash
git fetch origin
git reset --hard origin/main
```

A plain `git pull` after the rewrite merges the old history back in and undoes the whole thing. Send the exact commands.

---

## 6. Clean Up the Traces

```bash
# close or delete pull requests referencing the old commits
# ask the host to garbage collect
# check CI logs, which often print environment variables
```

Forks and mirrors keep their own copies. That is another reason rotation is the step that actually matters.

---

## 7. Make It Not Happen Again

```bash
echo ".env" >> .gitignore
git config core.hooksPath .githooks        # with gitleaks in pre-commit
# turn on push protection on the host
```

Every team that goes through this puts a scanner in place afterwards. Doing it beforehand costs an hour.

---

