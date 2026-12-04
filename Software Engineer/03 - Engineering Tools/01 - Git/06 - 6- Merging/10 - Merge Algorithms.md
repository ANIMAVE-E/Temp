# Merge Algorithms

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-algorithms

Git has several merge strategies. You will use the default for years without thinking about it, and knowing the others exist helps in the odd case.

---

## 1. The Strategies

![The merge strategies Git can use](../images/merge-algorithms/1785575616895-538767125.png)

| Strategy | Does |
|---|---|
| ort | The default since 2.34 a rewritten recursive |
| recursive | The previous default |
| resolve | Simple three-way picks one merge base |
| octopus | Automatic for more than two branches |
| ours | Keeps our tree entirely records the merge |
| subtree | Adjusts paths when merging a subproject |

---

## 2. Choosing One

```bash
git merge -s resolve feature
git merge -s ours old-branch
git merge -s subtree vendor-branch
```

You would have to be solving a specific problem to override the default. `ort` handles renames and large trees better than anything before it.

---

## 3. A Real-Life Analogy

Different procedures for combining two documents.

Most of the time the standard procedure is correct. The alternatives exist for shapes of document the standard one handles badly.

---

## 4. The ours Strategy

```bash
git merge -s ours old-branch        # discards their changes completely
git merge -X ours feature           # only prefers ours in conflicts
```

These two look similar and do very different things. `-s ours` is how you mark a branch as merged without taking any of its code.

---

## 5. Diff Algorithms

```bash
git merge -X diff-algorithm=patience feature
git config --global diff.algorithm histogram
```

The diff algorithm decides how the changes are lined up before merging. `patience` and `histogram` often produce cleaner results on code that was heavily reindented.

---

## 6. Ignoring Whitespace

```bash
git merge -X ignore-all-space feature
git merge -X ignore-space-change feature
```

When a branch reformatted a file, almost every line conflicts. Ignoring whitespace makes the real changes visible again.

Be careful in a language where indentation is meaningful.

---

## 7. Per-File Merge Drivers

```bash
# .gitattributes
package-lock.json merge=ours
CHANGELOG.md merge=union
```

```bash
git config merge.ours.driver true
```

`union` keeps both sides' lines, which is right for a changelog. A lockfile is better regenerated than merged, which is what the `ours` driver plus a rebuild achieves.

---

