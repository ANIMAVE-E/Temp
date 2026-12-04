# Protected Tags

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/protected-tags

A tag can be deleted and recreated pointing at different code. On a release tag, that silently changes what a version means.

---

## 1. Locking a Pattern

![A tag operation checked against a protected pattern](../images/protected-tags/1785586505946-502727348.png)

```bash
# GitHub: Settings > Tags > New rule > v*
# GitLab: Settings > Repository > Protected tags
```

```bash
git push origin :refs/tags/v2.1.0
# remote: error: GH006: Protected tag update failed
```

---

## 2. Why It Matters

```bash
git tag -f v2.1.0 different-commit
git push --force origin v2.1.0
```

Anyone who builds from `v2.1.0` now gets different code than someone who built last week. Every guarantee a version number offers depends on tags being immutable.

---

## 3. A Real-Life Analogy

A sealed and numbered evidence bag.

The number is only useful because nobody can swap the contents. An unsealed bag with a number on it proves nothing.

---

## 4. Local Tags Move Freely

```bash
git tag -f v2.1.0 abc1234        # allowed locally
git push origin v2.1.0            # rejected by the host
```

Git has no concept of protection. The rule lives entirely on the server, which is why it cannot be worked around.

---

## 5. Fetching Moved Tags

```bash
git fetch --tags                   # will not update an existing tag
git fetch --tags --force            # overwrites local tags
```

Git deliberately refuses to move a tag you already have. That is a safety feature and it means a moved upstream tag can go unnoticed.

---

## 6. Who Should Be Allowed

```bash
# allow: maintainers and the release automation
# deny: everyone else
```

Creating a release tag is a deliberate act. Restricting it to a small group and the release bot is appropriate for anything people install.

---

## 7. Sign Them Too

```bash
git tag -s v2.1.0 -m "Release 2.1.0"
git verify-tag v2.1.0
```

Protection stops the tag being changed on your host. A signature lets anyone verify it independently, including from a mirror you do not control.

---

