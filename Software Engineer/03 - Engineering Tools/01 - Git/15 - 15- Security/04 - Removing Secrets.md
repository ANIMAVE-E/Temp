# Removing Secrets

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/removing-secrets

A secret in Git history stays there until history is rewritten. Rotating the credential comes first, because rewriting takes time and the key is exposed now.

---

## 1. Rotate First

![Rotating the credential then rewriting then re-cloning](../images/removing-secrets/1785586505946-357581797.png)

```bash
# 1. revoke and reissue the credential, immediately
# 2. then worry about the history
```

Assume it is compromised. It has been in a repository, possibly cloned, possibly cached by a scanner, possibly in a CI log.

> **Rewriting is not enough on its own**
> 
> Forks mirrors and anyone's local clone still have it. Only rotation actually closes the exposure.

---

## 2. Removing It From History

```bash
pip install git-filter-repo

git filter-repo --path .env --invert-paths
git filter-repo --replace-text expressions.txt
```

```bash
# expressions.txt
AKIAIOSFODNN7EXAMPLE==>REMOVED
regex:sk_live_[a-zA-Z0-9]+==>REMOVED
```

`--replace-text` is what you want when the secret is one line inside a file you need to keep.

---

## 3. A Real-Life Analogy

A password written on a whiteboard in a photographed room.

Wiping the board is worth doing. Changing the password is the part that actually protects anything.

---

## 4. Only If It Was Just Committed

```bash
git rm --cached .env
git commit --amend
git push --force-with-lease        # only if it was never pushed
```

If the commit has not left your machine, amending is the whole job. Once it is pushed, treat it as exposed.

---

## 5. The Coordinated Rewrite

```bash
# 1. tell the team, agree a time
# 2. everyone pushes their work
# 3. run filter-repo
git push --force --all && git push --force --tags
# 4. everyone:
git fetch origin && git reset --hard origin/main
```

A plain `git pull` after a rewrite reintroduces the old commits. Send the exact commands people should run.

---

## 6. Clean Up Afterwards

```bash
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

On the host, the old objects survive until they run maintenance. Ask support to garbage collect, and close or delete any pull request that still references the old commits.

---

## 7. Prevent the Next One

```bash
echo ".env" >> .gitignore
git config core.hooksPath .githooks        # with a gitleaks pre-commit
# turn on push protection on the host
```

Every team that goes through this once puts a scanner in place. Doing it before the incident is considerably cheaper.

---

