# Annotated Tags

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/annotated-tags

An annotated tag is a real object in the database, with its own author, date and message. This is what a release should be.

---

## 1. A Full Object

![An annotated tag carrying author date and message](../images/annotated-tags/1785585819402-670768301.png)

```bash
git tag -a v2.1.0 -m "Release 2.1.0"

git cat-file -t v2.1.0
# tag

git show v2.1.0
# tag v2.1.0
# Tagger: Asha Kumar <asha@example.com>
# Date:   Fri Aug 1 10:00:00 2026 +0100
#
# Release 2.1.0
```

---

## 2. What It Records

- Who created the tag, which is not necessarily the commit author
- When it was created, which is when the release was cut
- A message, which can be the release notes
- Optionally a signature

---

## 3. A Real-Life Analogy

A dated and signed certificate rather than a pencil mark.

Both point at the same thing. Only one of them tells you who decided it and when, which is what an audit needs.

---

## 4. A Useful Message

```bash
git tag -a v2.1.0 -m "Release 2.1.0

Features:
- Password reset flow
- Bulk export

Fixes:
- Crash on empty cart (#2291)
- Timezone handling in reports (#2304)"

git tag -a v2.1.0 -F CHANGELOG-2.1.0.md
```

`-F` reads the message from a file, which is how release automation generates them.

---

## 5. Signing

```bash
git tag -s v2.1.0 -m "Release 2.1.0"
git verify-tag v2.1.0
git tag -v v2.1.0
```

A signed release tag is what tells someone downloading a tarball that it corresponds to a release the maintainer actually cut. It matters more than signed commits for most projects.

---

## 6. Always Use Them for Releases

```bash
git config --global alias.release '!f() { git tag -a "$1" -m "Release $1"; }; f'
git release v2.1.0
```

An alias means you never accidentally make a lightweight release tag.

---

## 7. Resolving the Commit

```bash
git rev-parse v2.1.0              # the tag object's hash
git rev-parse v2.1.0^{}            # the commit it points at
git rev-list -n 1 v2.1.0           # the same
```

An annotated tag has its own hash, distinct from the commit's. Scripts comparing a tag to a commit hash need the `^{}` form.

---

