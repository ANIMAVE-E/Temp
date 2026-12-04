# Sparse Checkout

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/sparse-checkout

Sparse checkout puts only some directories on disk. The repository is complete and your working tree is not.

---

## 1. Choosing Directories

![Only selected paths written to the working tree](../images/sparse-checkout/1785586170957-971810498.png)

```bash
git sparse-checkout init --cone
git sparse-checkout set app packages/shared-ui
git sparse-checkout list

ls
# app  packages
```

Everything else is still in the repository and simply not written out.

---

## 2. Why It Helps

```bash
git status        # scales with the working tree, not the repository
```

On a monorepo with 200,000 files, a working tree of 5,000 makes every command noticeably faster. Your editor's indexer benefits even more.

---

## 3. A Real-Life Analogy

Taking three folders out of the archive to your desk.

The archive still holds everything. Your desk holds only what you are working on, which is what makes it usable.

---

## 4. Cone Mode

```bash
git sparse-checkout init --cone        # directory patterns, fast
git sparse-checkout init                # full gitignore-style patterns, slow
```

Cone mode restricts you to whole directories and is dramatically faster because Git can skip entire trees. Use it unless you genuinely need file level patterns.

---

## 5. Adding and Removing

```bash
git sparse-checkout add packages/shared-types
git sparse-checkout set app                     # replaces the list
git sparse-checkout disable                      # back to a full checkout
```

`set` replaces and `add` appends. Getting these the wrong way round is how directories disappear unexpectedly.

---

## 6. With Partial Clone

```bash
git clone --filter=blob:none --sparse <url>
cd repo
git sparse-checkout set app
```

Partial clone avoids downloading file contents you do not need, and sparse checkout avoids writing out the ones you did download. Together they make very large repositories workable.

---

## 7. Things to Watch

```bash
git grep pattern              # only searches checked out files
git log -- some/other/path    # still works, history is complete
```

Commits still contain everything. A commit you make will not accidentally delete the files that are not checked out, which is the thing people worry about first.

---

