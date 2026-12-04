# Version History

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/version-history

Tags turn a stream of commits into a series of versions. From there, most release documentation writes itself.

---

## 1. What Changed Between Versions

![Tags used to generate a changelog](../images/version-history/1785585819935-417270226.png)

```bash
git log v2.0.0..v2.1.0 --oneline --no-merges
git diff v2.0.0..v2.1.0 --stat
git shortlog v2.0.0..v2.1.0
```

`git shortlog` groups commits by author, which is the usual shape for a contributors section.

---

## 2. Listing Versions

```bash
git tag -l "v*" --sort=-version:refname
git for-each-ref --sort=-creatordate --format '%(refname:short) %(creatordate:short)' refs/tags
```

Sorting by `version:refname` orders 2.10.0 after 2.9.0, which a plain alphabetical sort gets wrong.

---

## 3. A Real-Life Analogy

The edition list at the front of a book.

First published, second edition, revised. Each entry has a date and a summary of what changed, and that is all most readers need.

---

## 4. Which Version Has a Fix

```bash
git tag --contains abc1234                    # tags containing this commit
git describe --contains abc1234                # the first one
git branch --contains abc1234
```

This is the answer to has this fix shipped, which support asks constantly. It takes one command and no guessing.

---

## 5. When a Line Was Introduced

```bash
git blame src/config.js
git log -S "timeout = 30" --oneline
git describe --tags $(git log -S "timeout = 30" --format=%H | tail -1)
```

That last chain finds the commit that introduced a string and then names the release it went out in.

---

## 6. Generating Release Notes

```bash
git log v2.0.0..v2.1.0 --pretty=format:"- %s" --no-merges > notes.md
gh release create v2.1.0 --generate-notes
```

`--generate-notes` builds them from the pull requests merged since the last tag. It works well when pull request titles are written for humans.

---

## 7. Keep a CHANGELOG

```markdown
## [2.1.0] - 2026-08-01
### Added
- Password reset flow
### Fixed
- Crash on empty cart (#2291)
```

Git history is for developers. A changelog is for whoever has to decide whether to upgrade, and it is written in their terms rather than in commits.

---

