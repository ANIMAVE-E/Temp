# Merge Conflict

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-conflict

A conflict means both sides changed the same region and Git will not guess. It is a normal part of working with other people.

---

## 1. What It Looks Like

![Conflict markers written into the file for you to resolve](../images/merge-conflict/1785575616895-733320792.png)

```bash
<<<<<<< HEAD
const timeout = 30;
=======
const timeout = 60;
>>>>>>> feature/login
```

Above the equals signs is your side. Below is theirs. The whole block including the markers has to be replaced with what you actually want.

---

## 2. The State You Are In

```bash
git status
# You have unmerged paths.
#   both modified:   src/config.js

git diff                    # shows the conflicts
git merge --abort           # give up and go back
```

`git merge --abort` is completely safe at any point before you commit. Nothing about the branches has changed yet.

---

## 3. A Real-Life Analogy

Two people booking the same meeting room.

The system will not pick one for you, because either answer could be wrong. Somebody who knows what both meetings are for has to decide.

---

## 4. Resolving

```bash
# edit the file, remove every marker
git add src/config.js
git status                  # check nothing is left unmerged
git commit                  # message is pre-filled
```

`git add` is how you tell Git the conflict is resolved. Forgetting it on one file leaves the merge half finished.

---

## 5. Taking One Side Wholesale

```bash
git checkout --ours src/config.js        # keep our version entirely
git checkout --theirs src/config.js      # keep theirs entirely
git add src/config.js
```

Useful for a generated file like a lockfile, where merging line by line makes no sense. For real code it usually throws away someone's work.

---

## 6. Check for Leftover Markers

```bash
grep -rn "^<<<<<<<\|^>>>>>>>\|^=======" src/
git diff --check
```

A committed conflict marker breaks the build in a way that looks bizarre to anyone who did not do the merge. It is worth a grep before committing.

---

## 7. Reducing How Often They Happen

```bash
git fetch origin && git rebase origin/main        # daily
git config rerere.enabled true
```

`rerere` records how you resolved a conflict and replays it automatically the next time the same one appears. On a long rebase that saves the same work several times over.

---

