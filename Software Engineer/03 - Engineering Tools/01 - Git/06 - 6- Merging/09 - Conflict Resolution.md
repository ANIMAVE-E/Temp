# Conflict Resolution

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/conflict-resolution

Resolving a conflict is a decision, not a mechanical step. The tooling helps and the judgement is yours.

---

## 1. The Process

![Reading both sides deciding removing markers testing and staging](../images/conflict-resolution/1785575616895-555305125.png)

```bash
git status                       # which files
# edit each one
git add <file>                   # mark it resolved
npm test                          # verify
git commit
```

---

## 2. Understand Both Sides First

```bash
git log --merge -p src/config.js        # commits touching this file from both sides
git log --oneline HEAD..MERGE_HEAD      # what their side did
```

A conflict resolved without reading why each side made its change is a guess. Two minutes of `git log` usually makes the answer obvious.

---

## 3. A Real-Life Analogy

Two edits to the same sentence in a document.

Picking one at random produces a sentence. Reading what each author was trying to say produces the right sentence, and often it is neither of theirs.

---

## 4. Using a Merge Tool

```bash
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'
git mergetool
```

A three pane view showing ancestor, ours and theirs makes a complex conflict much easier to reason about than raw markers.

---

## 5. Show the Ancestor

```bash
git config --global merge.conflictstyle zdiff3
```

```bash
<<<<<<< HEAD
const timeout = 30;
||||||| base
const timeout = 10;
=======
const timeout = 60;
>>>>>>> feature
```

Now you can see the original was 10, so both sides raised it. That context frequently changes which answer is correct and it is off by default.

---

## 6. Test Before Committing

```bash
git diff --check              # leftover markers
npm run build
npm test
git commit
```

A resolution that compiles is not the same as a resolution that is correct. The tests are what tell you the combined behaviour still works.

---

## 7. Let Git Remember

```bash
git config --global rerere.enabled true
git rerere status
git rerere diff
```

With `rerere` on, Git records each resolution and applies it automatically when the same conflict reappears. On a rebase that replays ten commits through the same conflict, this saves the work nine times.

---

