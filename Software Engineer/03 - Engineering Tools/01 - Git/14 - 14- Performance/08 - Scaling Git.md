# Scaling Git

*Git › 14: Performance*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/scaling-git

Git was built for the Linux kernel, which is large by most standards. Beyond that, there are established techniques for going further.

---

## 1. The Ladder

![Techniques applied in order as a repository grows](../images/scaling-git/1785586505945-444056393.png)

- Commit graph, for history operations
- Partial clone, for download size
- Sparse checkout, for working tree size
- Scalar or a virtual filesystem, for very large monorepos

Apply them in order as they become necessary. Doing all four on a small repository just adds complexity.

---

## 2. Scalar

```bash
scalar clone <url>
scalar register        # on an existing repository
```

Scalar ships with Git and applies the recommended large repository settings in one command: partial clone, sparse checkout, fsmonitor, commit graph and background maintenance.

---

## 3. A Real-Life Analogy

Moving from a filing cabinet to a records room to an archive service.

Each step adds machinery you did not need before. Adopting the archive service for two hundred documents would be absurd.

---

## 4. Splitting the Repository

```bash
git filter-repo --path services/payments --path-rename services/payments:.
```

Extracting a project into its own repository, with its history, is sometimes the right answer. It trades atomic cross project changes for smaller repositories.

---

## 5. Server Side Matters Too

```bash
# on the server
git config uploadpack.allowFilter true
git config protocol.version 2
```

Partial clone only works if the server allows filtering. Hosting a very large repository also means thinking about reference advertisement and pack caching.

---

## 6. Keep the History Sensible

```bash
git log --oneline | wc -l
git rev-list --count --all
```

A million commits is fine with a commit graph. A million commits where half are merge commits from pull is much less fine, which is another argument for rebasing on pull.

---

## 7. Know the Limits

Git handles repositories of tens of gigabytes with the right settings. Beyond that, teams generally either split the repository or adopt a virtual filesystem such as VFS for Git.

Most repositories that feel too big are actually one committed binary away from being fine.

---

