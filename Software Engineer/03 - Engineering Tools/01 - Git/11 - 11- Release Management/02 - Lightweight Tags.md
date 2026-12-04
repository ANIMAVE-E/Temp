# Lightweight Tags

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/lightweight-tags

A lightweight tag is nothing more than a file containing a commit hash. No author, no date, no message.

---

## 1. Creating One

![A lightweight tag as a bare pointer to a commit](../images/lightweight-tags/1785585819402-792521533.png)

```bash
git tag v2.1.0                     # no -a, no -m
cat .git/refs/tags/v2.1.0
# abc1234def5678...

git cat-file -t v2.1.0
# commit
```

`git cat-file -t` printing commit rather than tag is how you tell the two kinds apart.

---

## 2. What Is Missing

```bash
git show v2.1.0
# shows the commit, with no tag information above it
```

There is no record of who created the tag or when. For a version people rely on, that is information you want.

---

## 3. A Real-Life Analogy

A sticky note with a page number on it.

It tells you where to look and nothing else. Who put it there and why is not recorded anywhere.

---

## 4. Where They Are Fine

- A temporary marker while bisecting or investigating
- A local bookmark you will delete tomorrow
- Anything private that is never pushed

```bash
git tag before-refactor
# experiment
git reset --hard before-refactor
git tag -d before-refactor
```

---

## 5. Not for Releases

```bash
git tag v2.1.0                             # lightweight, avoid
git tag -a v2.1.0 -m "Release 2.1.0"        # annotated, use this
```

A release tag should record who cut it and when, and should be signable. Every project convention says use annotated tags for releases.

---

## 6. describe Ignores Them

```bash
git describe
# fatal: No annotated tags can describe 'abc1234'

git describe --tags        # includes lightweight ones
```

`git describe` looks only at annotated tags by default. Build scripts relying on it will fail silently against lightweight ones.

---

## 7. Converting

```bash
git tag -a v2.1.0 v2.1.0^{} -m "Release 2.1.0" -f
git push origin v2.1.0 --force
```

The `^{}` resolves the tag to the commit it points at. Only do this on a tag nobody has used yet.

---

