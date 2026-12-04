# Conflict Types

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/conflict-types

Not every conflict is two edits to the same line. Recognising the type tells you what the resolution should look like.

---

## 1. The Main Kinds

![Content modify delete and add add conflicts](../images/conflict-types/1785575616895-194426985.png)

| Type | Happened |
|---|---|
| Content | Both sides edited the same lines |
| Modify delete | One side edited the other deleted the file |
| Add add | Both sides created the same filename |
| Rename rename | Both renamed the same file differently |
| Rename delete | One renamed the other deleted |
| Directory file | One made a file where the other made a directory |

---

## 2. Content Conflicts

```bash
<<<<<<< HEAD
const timeout = 30;
=======
const timeout = 60;
>>>>>>> feature
```

The everyday case. Read both sides, decide what the code should say, write that.

---

## 3. Modify Delete

```bash
git status
# deleted by them: src/legacy.js

git add src/legacy.js         # accept the deletion
git rm src/legacy.js          # the same thing
git checkout --ours src/legacy.js && git add src/legacy.js   # keep the file
```

Git cannot merge an edit into a file that no longer exists. You decide whether the deletion or the edit was right, which usually needs a conversation.

---

## 4. A Real-Life Analogy

Two people reorganising the same filing cabinet.

One relabelled a folder and the other threw it out. Neither action is wrong on its own and no rule can settle it without knowing why.

---

## 5. Add Add

```bash
git status
# both added: src/utils/format.js

git checkout --ours src/utils/format.js
git checkout --theirs src/utils/format.js
```

Two people solved the same problem independently. Often the right answer is neither file as it stands, but one combining both.

---

## 6. Rename Conflicts

```bash
git status
# CONFLICT (rename/rename): src/util.js renamed to src/helper.js in HEAD
# and to src/format.js in feature

git mv src/helper.js src/format.js        # pick one name
git add .
```

Git detects renames by content similarity, so heavily edited renames are sometimes reported as a delete plus an add instead.

---

## 7. Semantic Conflicts

```bash
# main:    renamed getUser to fetchUser
# feature: added a new call to getUser
git merge feature        # clean merge, broken build
```

The worst kind, because Git reports nothing. Only running the build and the tests after a merge catches it, which is the argument for CI on every merge result.

---

