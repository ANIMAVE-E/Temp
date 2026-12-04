# Release Branches

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-branches

A release branch freezes a version so it can be stabilised while normal work carries on elsewhere.

---

## 1. Cutting One

![A release branch taking only fixes before being tagged](../images/release-branches/1785575213116-753617834.png)

```bash
git checkout main
git pull
git checkout -b release/2.1
git push -u origin release/2.1
```

From that moment, only bug fixes go into the branch. New features continue on main and will be part of 2.2.

---

## 2. Why Freeze at All

Testing a moving target never finishes. Fixing the set of changes means QA can sign off on something specific and it will still be the same thing when it ships.

Teams that deploy continuously do not need this. Teams shipping to customers who install a version usually do.

---

## 3. A Real-Life Analogy

Sending a magazine to print.

At some point the issue is closed. New articles go into next month, and only corrections to what is already laid out are still accepted.

---

## 4. Fixes Must Go Both Ways

```bash
git checkout release/2.1
git commit -m "Fix null pointer in the export"

git checkout main
git cherry-pick abc1234        # or merge the release branch
```

A fix made only on the release branch disappears in the next version. This is the most common release branch mistake and it produces bugs that come back.

---

## 5. Tag the Release

```bash
git checkout release/2.1
git tag -a v2.1.0 -m "Release 2.1.0"
git push origin v2.1.0
```

The tag is what you build and ship from. The branch continues to exist for patch releases, and each patch gets its own tag.

---

## 6. Patch Releases

```bash
git checkout release/2.1
git cherry-pick abc1234        # a fix already on main
git tag -a v2.1.1 -m "Release 2.1.1"
git push origin release/2.1 v2.1.1
```

The branch stays alive as long as that version is supported. For software with long support windows, several release branches are active at once.

---

## 7. Naming and Retiring

```bash
release/2.1        # a branch, holds every 2.1.x
v2.1.0             # a tag, one specific build
```

Keep branch names to the minor version and let tags carry the patch. When a version reaches end of life, the branch can be deleted since the tags preserve everything shipped.

---

