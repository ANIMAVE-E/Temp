# Subtrees

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/subtrees

A subtree copies another repository's files into yours and keeps a link so you can pull updates. Unlike a submodule, everything is really there.

---

## 1. Files Not Pointers

![Subtree files living directly in the parent repository](../images/subtrees/1785586170959-134989704.png)

```bash
git subtree add --prefix=libs/shared-ui \
  https://github.com/company/shared-ui.git main --squash

ls libs/shared-ui        # the actual files
```

A fresh clone gets everything with no extra command. That alone is why some teams prefer this.

---

## 2. Pulling Updates

```bash
git subtree pull --prefix=libs/shared-ui \
  https://github.com/company/shared-ui.git main --squash
```

`--squash` brings the changes in as one commit rather than importing the whole upstream history. Be consistent about using it, since mixing modes causes confusing merges.

---

## 3. A Real-Life Analogy

Photocopying a chapter into your binder.

It is physically in your binder, so anyone reading has it. Getting the updated chapter means going back and copying it again.

---

## 4. Pushing Changes Back

```bash
git subtree push --prefix=libs/shared-ui \
  https://github.com/company/shared-ui.git feature/from-app
```

Git extracts the commits touching that prefix and pushes them to the other repository. It is slow on a large history and it works.

---

## 5. Against Submodules

|  | Subtree | Submodule |
|---|---|---|
| Clone | Nothing extra | Needs --recurse-submodules |
| Files in the repository | Yes | No just a pointer |
| Repository size | Larger | Small |
| Version pinned | By your commit | Explicitly |
| Commands to learn | A few awkward | More awkward |

---

## 6. Use a Remote

```bash
git remote add shared-ui https://github.com/company/shared-ui.git
git subtree pull --prefix=libs/shared-ui shared-ui main --squash
```

Saves retyping the URL every time, which is where most subtree mistakes come from.

---

## 7. When to Use It

Subtrees suit a vendored library you occasionally patch and rarely update. For anything under active development in both places, a package manager is far less painful.

---

