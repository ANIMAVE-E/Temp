# Git LFS

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-lfs

Git LFS keeps large files outside the repository and stores a small pointer in their place. It is what makes Git usable for design assets and game content.

---

## 1. Pointers in the Repository

![A pointer in Git with the content stored on the LFS server](../images/git-lfs/1785586170959-822188775.png)

```bash
git lfs install
git lfs track "*.psd"
git lfs track "*.mp4"
git add .gitattributes
git commit -m "Track large files with LFS"
```

```bash
cat design.psd
# version https://git-lfs.github.com/spec/v1
# oid sha256:abc123...
# size 104857600
```

---

## 2. Why Binaries Hurt Git

Git stores a complete new copy of a binary file on every change, because it cannot compute a useful delta. A 100 MB file edited fifty times is 5 GB in the repository.

Worse, every clone downloads all of it, forever, because history cannot be changed without rewriting everything.

---

## 3. A Real-Life Analogy

A left luggage ticket.

You carry a small slip of paper. The heavy case is in storage, and you collect it only when you actually need it.

---

## 4. Track Before You Commit

```bash
git lfs track "*.psd"        # first
git add design.psd            # then
```

A file committed before it was tracked is in the history as a real blob. Fixing that means rewriting history, so set up tracking at the start of the project.

```bash
git lfs migrate import --include="*.psd" --everything
```

---

## 5. Checking What Is Tracked

```bash
git lfs track                 # the patterns
git lfs ls-files               # the files
git lfs status
git lfs env
```

---

## 6. Cloning and Fetching

```bash
git lfs clone <url>                              # older, now the default
GIT_LFS_SKIP_SMUDGE=1 git clone <url>            # pointers only, fast
git lfs pull                                      # get the contents
git lfs fetch --recent
```

Skipping the smudge filter gives a very fast clone for CI that only needs source code.

---

## 7. Things to Know

- The host charges for LFS storage and bandwidth on most plans
- Everyone on the team needs `git lfs install` or they get pointer files
- Forks and mirrors do not always carry LFS objects
- LFS files still cannot be merged, so lock them if two people might edit one

```bash
git lfs lock design.psd
git lfs unlock design.psd
```

---

