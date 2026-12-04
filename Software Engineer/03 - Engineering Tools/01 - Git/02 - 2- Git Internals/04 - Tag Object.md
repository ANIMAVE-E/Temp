# Tag Object

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/tag-object

A tag marks a specific commit with a name that does not move. There are two kinds and only one of them is an actual object.

---

## 1. Two Kinds

![A lightweight tag as a ref against an annotated tag as an object](../images/tag-object/1785572947300-564557941.png)

```bash
git tag v1.0.0                          # lightweight
git tag -a v1.0.0 -m "First release"    # annotated
```

A lightweight tag is a file in `refs/tags` containing a commit hash. That is the whole thing.

An annotated tag creates a real object with its own hash, holding the target, a tagger, a date and a message.

---

## 2. Inside an Annotated Tag

```bash
git cat-file -p v1.0.0
object a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2
type commit
tag v1.0.0
tagger Asha <asha@example.com> 1785492130 +0530

First public release
```

It is structurally similar to a commit. That is what makes it signable and what makes it carry a message.

---

## 3. A Real-Life Analogy

A sticky note against a signed certificate.

The note says this page. The certificate says this page, marked by this person, on this date, for this reason. Both point at the same page.

---

## 4. Which to Use

Use annotated tags for releases. They record who tagged it and when, they can be signed, and `git describe` prefers them.

Lightweight tags are fine for a private bookmark you will delete later.

```bash
git tag -a v1.0.0 -m "Release 1.0.0"
git tag -s v1.0.0 -m "Release 1.0.0"    # signed
```

---

## 5. Tags Do Not Move

A branch advances as you commit. A tag stays on the commit it was created for, which is the entire point.

```bash
git tag -f v1.0.0 abc1234      # force it to move, rarely a good idea
```

Moving a published tag is worse than moving a branch. Anyone who already fetched it keeps the old target and their build reproduces something different from yours.

---

## 6. They Are Not Pushed by Default

```bash
git push origin v1.0.0        # one tag
git push --tags               # all of them
git push --follow-tags        # annotated tags on commits being pushed
```

This catches people out. You tag a release, push, and the tag is not on the server. `--follow-tags` is the sensible default to configure.

---

## 7. Deleting

```bash
git tag -d v1.0.0                   # locally
git push origin --delete v1.0.0     # on the remote
```

Both are needed. Deleting locally leaves it on the server, and anyone who fetches will get it back.

---

