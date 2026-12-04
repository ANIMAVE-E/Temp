# Repository Cleanup

*Git › 14: Performance*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/repository-cleanup

Removing something from Git history means rewriting every commit that came after it. It works and it is disruptive.

---

## 1. Find What Is Big

![Finding large objects rewriting and re-cloning](../images/repository-cleanup/1785586505945-734718483.png)

```bash
git count-objects -vH

git rev-list --objects --all |
  git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' |
  awk '$1=="blob"' | sort -k2 -nr | head -20
```

Usually one or two files account for most of the size. A committed video, a database dump or a `node_modules` that slipped past `.gitignore`.

---

## 2. Removing It

```bash
pip install git-filter-repo

git filter-repo --path assets/demo.mp4 --invert-paths
git filter-repo --strip-blobs-bigger-than 10M
git filter-repo --path node_modules --invert-paths
```

`git filter-repo` replaced `filter-branch`, which was slow and easy to get subtly wrong. It refuses to run on a repository with uncommitted changes, which is deliberate.

---

## 3. A Real-Life Analogy

Removing a page from every copy of a book that was ever printed.

Possible, and it means recalling every copy. Everyone holding one has to swap it for the new edition.

---

## 4. It Rewrites Everything

```bash
# every commit gets a new hash
# every branch and tag moves
# every clone becomes invalid
```

This is a coordinated operation. Everyone pushes their work first, then re-clones after.

```bash
git fetch origin && git reset --hard origin/main
```

---

## 5. Take a Backup

```bash
git clone --mirror <url> backup.git
tar czf backup.tar.gz backup.git
```

A mirror clone holds every ref and every object. If the rewrite goes wrong, this is how you get back.

---

## 6. Force Push and Clean Up

```bash
git push --force --all
git push --force --tags

# then, locally
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

The old objects stay until garbage collection removes them. On the host, ask support to run it or the size will not actually drop.

---

## 7. Prevent It Instead

```bash
# .gitignore
node_modules/
dist/
*.mp4
*.sql

git lfs track "*.psd"
```

A good `.gitignore` from day one costs nothing. Cleaning up afterwards costs everyone on the team an afternoon.

---

