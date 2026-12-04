# Git Tags

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-tags

A tag is a name for a commit that never moves. Branches advance as you work and tags stay exactly where you put them.

---

## 1. Naming a Commit

![A tag naming a commit permanently](../images/git-tags/1785585819401-205022696.png)

```bash
git tag -a v2.1.0 -m "Release 2.1.0"
git tag                                  # list
git show v2.1.0
git push origin v2.1.0
```

From then on, `v2.1.0` means that exact commit, whatever happens to the branch it was on.

---

## 2. Tags Are Not Pushed by Default

```bash
git push                     # branches only
git push origin v2.1.0       # one tag
git push --tags               # all of them
git push --follow-tags        # annotated tags on the current branch
```

This catches everyone out once. A tag created locally and never pushed exists only on your machine.

---

## 3. A Real-Life Analogy

A bookmark glued to one page.

A branch is a bookmark you keep moving as you read. A tag is stuck down, and its whole value is that it never moves.

---

## 4. Tagging an Old Commit

```bash
git tag -a v2.0.0 abc1234 -m "Release 2.0.0"
git log --oneline --decorate
```

You can tag any commit at any time. Useful when a release was cut and nobody remembered to tag it.

---

## 5. Finding and Using Them

```bash
git tag -l "v2.*"
git checkout v2.1.0
git log v2.0.0..v2.1.0 --oneline
git describe --tags                    # nearest tag plus distance
```

`git describe` gives you something like `v2.1.0-14-gabc1234`, which is a useful version string for a development build.

---

## 6. Deleting and Moving

```bash
git tag -d v2.1.0                          # local
git push origin --delete v2.1.0             # remote
git tag -f v2.1.0 def5678                    # move it
```

> **Do not move a released tag**
> 
> Someone may already have built from it. A tag that points at different code than it did last week makes every version number meaningless.

---

## 7. Protect Release Tags

```bash
# GitHub: Settings > Tags > protected pattern v*
```

Protecting the pattern you release from stops anyone deleting or moving a version tag. It is a one time setting worth doing on any repository people install from.

---

